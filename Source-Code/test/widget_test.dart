import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:rainwater_calculator/app.dart';

void main() {
  testWidgets('Welcome screen displays BuyRight Auto and Automobile', (tester) async {
    await tester.pumpWidget(const AutomobileApp());
    expect(find.text('BuyRight Auto'), findsOneWidget);
    expect(find.text('Automobile'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
  });

  testWidgets('Registration navigates to Home with all three options', (tester) async {
    await tester.pumpWidget(const AutomobileApp());

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Full Name'), 'Alex Sharma');
    await tester.enterText(find.widgetWithText(TextFormField, 'Phone Number'), '9876543210');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'alex@buyrightauto.com');

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Alex Sharma'), findsOneWidget);
    expect(find.text('Vehicle Inspection'), findsOneWidget);
    expect(find.text('Inspection History'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('Login navigates to Home screen', (tester) async {
    await tester.pumpWidget(const AutomobileApp());

    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'alex@buyrightauto.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'secret123');

    await tester.tap(find.widgetWithText(FilledButton, 'Log In'));
    await tester.pumpAndSettle();

    expect(find.text('Vehicle Inspection'), findsOneWidget);
    expect(find.text('Inspection History'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
