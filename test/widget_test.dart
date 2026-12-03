import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:clever_horeca/features/auth/domain/entities/auth_method.dart';
import 'package:clever_horeca/features/auth/domain/entities/auth_user.dart';
import 'package:clever_horeca/main.dart';
import 'auth_test.dart';

void main() {
  testWidgets('Unauthenticated user sees LoginScreen and can switch between Email and Mobile', (
    WidgetTester tester,
  ) async {
    final repo = FakeAuthRepository();

    await tester.pumpWidget(CleverServeApp(authRepository: repo));
    repo.emitInitialUser(null);
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(find.text('Login to continue'), findsOneWidget);
    expect(find.text('Email Address'), findsWidgets);
    expect(find.text('Mobile Number'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.text('Mobile Number'));
    await tester.pumpAndSettle();

    expect(find.text('+91'), findsOneWidget);
    expect(find.text('Enter mobile number'), findsOneWidget);

    repo.dispose();
  });

  testWidgets('Authenticated user lands on Wine List design with 4 bottom tabs', (
    WidgetTester tester,
  ) async {
    final repo = FakeAuthRepository();

    await tester.pumpWidget(CleverServeApp(authRepository: repo));
    repo.emitInitialUser(
      const AuthUser(
        uid: 'uid_test_1',
        email: 'sommelier@cleverserve.com',
        displayName: 'Jade W.',
        isEmailVerified: true,
        authMethod: AuthMethod.email,
      ),
    );
    await tester.pumpAndSettle();

    // Header + Segmented Toggle + Wine List items
    expect(find.text('Wine List'), findsOneWidget);
    expect(find.text('Wines'), findsWidgets);
    expect(find.text('Producers'), findsOneWidget);
    expect(find.text('Baron de Lior Reserva'), findsOneWidget);

    // Bottom Navigation Tabs
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Academy'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);

    // Tap into Wine Detail
    await tester.tap(find.text('Baron de Lior Reserva'));
    await tester.pumpAndSettle();
    expect(find.text('TASTE PROFILE'), findsOneWidget);
    expect(find.text('About this wine'), findsOneWidget);

    repo.dispose();
  });

  testWidgets('Navigates from Login -> OTP -> Wine List after verification', (
    WidgetTester tester,
  ) async {
    final repo = FakeAuthRepository();

    await tester.pumpWidget(CleverServeApp(authRepository: repo));
    repo.emitInitialUser(null);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'staff@cleverserve.com');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Verify Code'), findsOneWidget);
    expect(find.text('staff@cleverserve.com'), findsOneWidget);

    final otpBoxes = find.byType(TextField);
    expect(otpBoxes, findsNWidgets(6));
    const digits = ['1', '2', '3', '4', '5', '6'];
    for (var i = 0; i < 6; i++) {
      await tester.enterText(otpBoxes.at(i), digits[i]);
    }
    await tester.pumpAndSettle();

    expect(find.text('Wine List'), findsOneWidget);
    expect(find.text('Verify Code'), findsNothing);

    repo.dispose();
  });
}
