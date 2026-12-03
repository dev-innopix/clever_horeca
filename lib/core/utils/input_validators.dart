import '../constants/country_codes.dart';

/// Input validation and formatting helpers for Email & Mobile Number login.
abstract final class InputValidators {
  static final RegExp _emailRegExp = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+$",
  );

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address';
    }

    final trimmed = value.trim();
    if (!_emailRegExp.hasMatch(trimmed)) {
      return 'Please enter a valid email address (e.g., name@domain.com)';
    }

    final tld = trimmed.split('@').last.split('.').last;
    if (tld.length < 2) {
      return 'Please enter a valid email domain';
    }

    return null;
  }

  static String sanitizeEmail(String email) => email.trim().toLowerCase();

  static String? validatePhoneNumber(
    String? value, {
    required CountryCode country,
  }) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your mobile number';
    }

    final digits = digitsOnly(value);

    if (digits.length < country.minLength || digits.length > country.maxLength) {
      if (country.minLength == country.maxLength) {
        return 'Please enter a valid ${country.minLength}-digit mobile number for ${country.name}';
      }
      return 'Please enter a valid mobile number (${country.minLength}-${country.maxLength} digits)';
    }

    // Extra validation for Indian (+91) mobile numbers
    if (country.dialCode == '+91' && !RegExp(r'^[6-9]\d{9}$').hasMatch(digits)) {
      return 'Please enter a valid 10-digit Indian mobile number';
    }

    return null;
  }

  static String digitsOnly(String input) => input.replaceAll(RegExp(r'\D'), '');

  /// Formats selected country code + raw input into strict E.164 format (e.g. +919876543210).
  static String formatE164({
    required CountryCode country,
    required String rawPhone,
  }) {
    final digits = digitsOnly(rawPhone);
    return '${country.dialCode}$digits';
  }
}
