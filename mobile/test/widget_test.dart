import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mobile/main.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Logged-out user sees the login screen', (tester) async {
    await tester.pumpWidget(const MyApp(loggedIn: false));

    expect(find.text('Login'), findsWidgets);
    expect(find.text("Don't have an account? Sign up"), findsOneWidget);
  });

  testWidgets('Sign up link opens the register screen', (tester) async {
    await tester.pumpWidget(const MyApp(loggedIn: false));

    await tester.tap(find.text("Don't have an account? Sign up"));
    await tester.pumpAndSettle();

    expect(find.text('Sign up'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Confirm password'),
        findsOneWidget);
  });

  testWidgets('Register form validates empty fields', (tester) async {
    await tester.pumpWidget(const MyApp(loggedIn: false));
    await tester.tap(find.text("Don't have an account? Sign up"));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create account'));
    await tester.pump();

    expect(find.text('Enter your name'), findsOneWidget);
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('At least 6 characters'), findsOneWidget);
  });
}
