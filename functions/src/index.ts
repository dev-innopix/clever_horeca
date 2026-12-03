import * as crypto from 'crypto';
import * as admin from 'firebase-admin';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { defineSecret } from 'firebase-functions/params';
import * as nodemailer from 'nodemailer';

admin.initializeApp();

const db = admin.firestore();

// Secrets managed safely via Google Cloud Secret Manager (`firebase functions:secrets:set ...`)
const otpHmacSecret = defineSecret('OTP_HMAC_SECRET');
const smtpHost = defineSecret('SMTP_HOST');
const smtpUser = defineSecret('SMTP_USER');
const smtpPass = defineSecret('SMTP_PASS');
const smtpFrom = defineSecret('SMTP_FROM');

const OTP_EXPIRY_MS = 5 * 60 * 1000; // 5 minutes
const RESEND_COOLDOWN_MS = 60 * 1000; // 60 seconds
const RATE_LIMIT_WINDOW_MS = 60 * 60 * 1000; // 1 hour
const MAX_REQUESTS_PER_HOUR = 5;
const MAX_VERIFY_ATTEMPTS = 5;

// Set to false to restrict sign-ins strictly to pre-provisioned staff accounts
const ALLOW_SELF_REGISTRATION = true;

const EMAIL_REGEX =
  /^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$/;

function normalizeEmail(email: string): string {
  return email.trim().toLowerCase();
}

function hashIdentifier(email: string): string {
  return crypto.createHash('sha256').update(email).digest('hex');
}

function computeOtpHmac(
  otp: string,
  email: string,
  salt: string,
  secret: string
): string {
  return crypto
    .createHmac('sha256', secret)
    .update(`${otp}:${email}:${salt}`)
    .digest('hex');
}

function timingSafeHexCompare(aHex: string, bHex: string): boolean {
  const bufA = Buffer.from(aHex, 'hex');
  const bufB = Buffer.from(bHex, 'hex');
  if (bufA.length !== bufB.length) return false;
  return crypto.timingSafeEqual(bufA, bufB);
}

/**
 * Generates and emails a cryptographically secure 6-digit OTP.
 * Enforces 60-second resend cooldown, hourly rate limiting, and App Check.
 */
export const requestEmailOtp = onCall(
  {
    enforceAppCheck: true,
    secrets: [otpHmacSecret, smtpHost, smtpUser, smtpPass, smtpFrom],
  },
  async (request) => {
    const rawEmail = request.data?.email;
    if (typeof rawEmail !== 'string' || !EMAIL_REGEX.test(rawEmail.trim())) {
      throw new HttpsError(
        'invalid-argument',
        'Please provide a valid email address.'
      );
    }

    const email = normalizeEmail(rawEmail);
    const challengeRef = db
      .collection('email_otp_challenges')
      .doc(hashIdentifier(email));

    const nowMs = Date.now();
    const otp = crypto.randomInt(100000, 1000000).toString();
    const salt = crypto.randomBytes(16).toString('hex');
    const otpHash = computeOtpHmac(otp, email, salt, otpHmacSecret.value());

    await db.runTransaction(async (tx) => {
      const snap = await tx.get(challengeRef);
      let requestCount = 1;
      let windowStartMs = nowMs;

      if (snap.exists) {
        const data = snap.data()!;
        const lastSentMs = (data.lastSentAtMs as number) ?? 0;
        const elapsedSinceLast = nowMs - lastSentMs;

        if (elapsedSinceLast < RESEND_COOLDOWN_MS) {
          const retryAfterSeconds = Math.ceil(
            (RESEND_COOLDOWN_MS - elapsedSinceLast) / 1000
          );
          throw new HttpsError(
            'resource-exhausted',
            `Please wait ${retryAfterSeconds} seconds before requesting a new code.`,
            { retryAfterSeconds }
          );
        }

        const prevWindowStart = (data.windowStartMs as number) ?? nowMs;
        const prevCount = (data.requestCount as number) ?? 0;

        if (nowMs - prevWindowStart < RATE_LIMIT_WINDOW_MS) {
          if (prevCount >= MAX_REQUESTS_PER_HOUR) {
            throw new HttpsError(
              'resource-exhausted',
              'Too many OTP requests for this email. Please try again later.'
            );
          }
          requestCount = prevCount + 1;
          windowStartMs = prevWindowStart;
        }
      }

      tx.set(challengeRef, {
        otpHash,
        salt,
        attempts: 0,
        expiresAtMs: nowMs + OTP_EXPIRY_MS,
        lastSentAtMs: nowMs,
        windowStartMs,
        requestCount,
      });
    });

    // Deliver OTP through trusted SMTP / email provider
    const smtpPort = Number(process.env.SMTP_PORT || '587');
    const transporter = nodemailer.createTransport({
      host: smtpHost.value(),
      port: smtpPort,
      secure: smtpPort === 465,
      auth: {
        user: smtpUser.value(),
        pass: smtpPass.value(),
      },
    });

    try {
      await transporter.sendMail({
        from: smtpFrom.value(),
        to: email,
        subject: 'Your Clever Serve Verification Code',
        text: `Your Clever Serve verification code is ${otp}. This code expires in 5 minutes. Do not share this code with anyone.`,
        html: `
          <div style="font-family: Arial, sans-serif; max-width: 480px; margin: 0 auto; padding: 24px;">
            <h2 style="color: #1819FF; margin-bottom: 12px;">Clever Serve Verification</h2>
            <p style="color: #333; font-size: 15px;">Use the 6-digit verification code below to sign in:</p>
            <div style="background: #F4F6FA; border-radius: 12px; padding: 18px; text-align: center; margin: 20px 0;">
              <span style="font-size: 30px; font-weight: 800; letter-spacing: 6px; color: #14161F;">${otp}</span>
            </div>
            <p style="color: #6B7280; font-size: 13px;">This code is valid for 5 minutes. If you did not request this, you can safely ignore this email.</p>
          </div>
        `,
      });
    } catch {
      // Clear cooldown timestamp if delivery failed so the user can retry immediately
      await challengeRef.update({ lastSentAtMs: 0 }).catch(() => {});
      throw new HttpsError(
        'unavailable',
        'Unable to send verification email right now. Please try again.'
      );
    }

    return {
      success: true,
      cooldownSeconds: RESEND_COOLDOWN_MS / 1000,
      expiresInSeconds: OTP_EXPIRY_MS / 1000,
    };
  }
);

/**
 * Verifies the 6-digit OTP server-side and returns a Firebase Custom Token
 * so the Flutter client establishes a real Firebase Authentication session.
 */
export const verifyEmailOtp = onCall(
  {
    enforceAppCheck: true,
    secrets: [otpHmacSecret],
  },
  async (request) => {
    const rawEmail = request.data?.email;
    const rawOtp = request.data?.otp;

    if (typeof rawEmail !== 'string' || !EMAIL_REGEX.test(rawEmail.trim())) {
      throw new HttpsError(
        'invalid-argument',
        'Invalid email address.'
      );
    }

    if (typeof rawOtp !== 'string' || !/^\d{6}$/.test(rawOtp.trim())) {
      throw new HttpsError(
        'invalid-argument',
        'Please enter a valid 6-digit verification code.'
      );
    }

    const email = normalizeEmail(rawEmail);
    const otp = rawOtp.trim();
    const challengeRef = db
      .collection('email_otp_challenges')
      .doc(hashIdentifier(email));

    await db.runTransaction(async (tx) => {
      const snap = await tx.get(challengeRef);
      if (!snap.exists) {
        throw new HttpsError(
          'failed-precondition',
          'No active verification code found. Please request a new code.'
        );
      }

      const data = snap.data()!;
      const attempts = (data.attempts as number) ?? 0;
      const expiresAtMs = (data.expiresAtMs as number) ?? 0;
      const storedHash = data.otpHash as string;
      const salt = data.salt as string;

      if (attempts >= MAX_VERIFY_ATTEMPTS) {
        throw new HttpsError(
          'resource-exhausted',
          'Too many incorrect attempts. Please request a new verification code.'
        );
      }

      if (Date.now() > expiresAtMs) {
        tx.delete(challengeRef);
        throw new HttpsError(
          'deadline-exceeded',
          'This verification code has expired. Please request a new code.'
        );
      }

      const candidateHash = computeOtpHmac(
        otp,
        email,
        salt,
        otpHmacSecret.value()
      );

      if (!timingSafeHexCompare(candidateHash, storedHash)) {
        const nextAttempts = attempts + 1;
        tx.update(challengeRef, { attempts: nextAttempts });
        const remaining = MAX_VERIFY_ATTEMPTS - nextAttempts;
        throw new HttpsError(
          'invalid-argument',
          remaining > 0
            ? `Incorrect verification code. ${remaining} ${remaining === 1 ? 'attempt' : 'attempts'} remaining.`
            : 'Too many incorrect attempts. Please request a new verification code.'
        );
      }

      // Single-use OTP: delete immediately upon verification
      tx.delete(challengeRef);
    });

    // Lookup or create Firebase Auth user
    let userRecord: admin.auth.UserRecord;
    try {
      userRecord = await admin.auth().getUserByEmail(email);
      if (!userRecord.emailVerified) {
        userRecord = await admin.auth().updateUser(userRecord.uid, {
          emailVerified: true,
        });
      }
    } catch (err: unknown) {
      const code = (err as { code?: string })?.code;
      if (code === 'auth/user-not-found') {
        if (!ALLOW_SELF_REGISTRATION) {
          throw new HttpsError(
            'permission-denied',
            'This email is not registered. Please contact your hospitality administrator.'
          );
        }
        const defaultName = email.split('@')[0];
        userRecord = await admin.auth().createUser({
          email,
          emailVerified: true,
          displayName: defaultName.charAt(0).toUpperCase() + defaultName.slice(1),
        });
      } else {
        throw new HttpsError('internal', 'Failed to resolve user account.');
      }
    }

    // Initialize or update user profile in Firestore
    await db
      .collection('users')
      .doc(userRecord.uid)
      .set(
        {
          email: userRecord.email,
          lastLoginAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true }
      );

    const customToken = await admin.auth().createCustomToken(userRecord.uid);
    return { customToken };
  }
);
