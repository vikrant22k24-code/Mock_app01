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

  testWidgets('Vehicle inspection flow saves to Inspection History', (tester) async {
    await tester.pumpWidget(const AutomobileApp());

    // Enter via Login
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'inspector@buyrightauto.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Password'), 'secret123');
    await tester.tap(find.widgetWithText(FilledButton, 'Log In'));
    await tester.pumpAndSettle();

    // Open Vehicle Inspection
    await tester.tap(find.text('Vehicle Inspection'));
    await tester.pumpAndSettle();

    // Step 1: Vehicle Type & Details
    await tester.tap(find.text('SUV'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Brand'), 'Toyota');
    await tester.enterText(find.widgetWithText(TextFormField, 'Model'), 'Fortuner');
    await tester.enterText(find.widgetWithText(TextFormField, 'Year'), '2023');
    await tester.enterText(find.widgetWithText(TextFormField, 'Registration Number'), 'MH12AB1234');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 2: Exterior Inspection
    expect(find.text('Body'), findsOneWidget);
    expect(find.text('Doors'), findsOneWidget);
    expect(find.text('Paint'), findsOneWidget);
    expect(find.text('Windows'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 3: Accident Detection
    expect(find.text('Has the vehicle been in a previous accident?'), findsOneWidget);
    expect(find.text('Have there been any previous body repairs?'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 4: Engine Inspection
    expect(find.text('Engine Condition'), findsOneWidget);
    expect(find.text('Oil Leakage'), findsOneWidget);
    expect(find.text('Unusual Sounds'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 5: Tyres & Brakes
    expect(find.text('Tyre Condition'), findsOneWidget);
    expect(find.text('Tyre Wear'), findsOneWidget);
    expect(find.text('Brake Performance'), findsOneWidget);
    expect(find.text('Brake Condition'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 6: Interior Inspection
    expect(find.text('Seats'), findsOneWidget);
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Seat Belts'), findsOneWidget);
    expect(find.text('Air Conditioning'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 7: Odometer & Documents
    await tester.enterText(find.widgetWithText(TextFormField, 'Odometer Reading (km)'), '32000');
    expect(find.text('Insurance'), findsOneWidget);
    expect(find.text('Registration Certificate (RC)'), findsOneWidget);
    expect(find.text('Pollution Certificate (PUC)'), findsOneWidget);
    expect(find.text('Service Records'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Step 8: Photos, Damage & Review
    expect(find.text('Inspection Score'), findsOneWidget);
    expect(find.text('Low Risk'), findsOneWidget);
    await tester.tap(find.text('Upload Front Photo'));
    await tester.pumpAndSettle();
    expect(find.text('Take Photo (Camera)'), findsOneWidget);
    expect(find.text('Choose from Gallery'), findsOneWidget);
    // Dismiss bottom sheet in widget test environment
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Location / Panel'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Location / Panel'), 'Rear Bumper');
    final addDamageBtn = find.text('Add Damage Report');
    await tester.ensureVisible(addDamageBtn);
    await tester.tap(addDamageBtn);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Scratch — Rear Bumper'));
    expect(find.text('Scratch — Rear Bumper'), findsOneWidget);

    await tester.tap(find.text('Save Inspection'));
    await tester.pumpAndSettle();

    // Verify saved in Inspection History
    await tester.tap(find.text('Inspection History'));
    await tester.pumpAndSettle();
    expect(find.text('2023 Toyota Fortuner'), findsOneWidget);
    expect(find.textContaining('SUV'), findsOneWidget);
    expect(find.textContaining('MH12AB1234'), findsOneWidget);
    expect(find.text('Score: 98/100'), findsOneWidget);
    expect(find.text('Low Risk'), findsOneWidget);
    expect(find.text('32000 km'), findsOneWidget);
    expect(find.text('Docs: 4/4'), findsOneWidget);

    // Open full inspection report and verify recommendations
    await tester.tap(find.text('2023 Toyota Fortuner'));
    await tester.pumpAndSettle();
    expect(find.text('Recommendations'), findsOneWidget);
    expect(find.text('Recommended — Ready for Purchase'), findsOneWidget);
    expect(find.text('Copy Full Report'), findsOneWidget);
  });

  testWidgets('Profile details can be updated', (tester) async {
    await tester.pumpWidget(const AutomobileApp());

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Full Name'), 'Alex Sharma');
    await tester.enterText(find.widgetWithText(TextFormField, 'Phone Number'), '9876543210');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'alex@buyrightauto.com');
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Full Name'), 'Alex Kumar');
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Alex Kumar'), findsWidgets);
  });
}
