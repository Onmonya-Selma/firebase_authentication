import 'package:firebase_authh/views/register.dart';
import 'package:firebase_authh/views/reset_password.dart';
import 'package:firebase_authh/views/sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('sign in screen renders the authentication form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SignIn()));

    expect(find.text('SIGN IN'), findsWidgets);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot Password'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('register screen renders the account creation form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Register()));

    expect(find.text('REGISTER'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets('reset password screen renders the email form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ResetPassword()));

    expect(find.text('Reset Password'), findsWidgets);
    expect(find.text('Email'), findsOneWidget);
  });
}
