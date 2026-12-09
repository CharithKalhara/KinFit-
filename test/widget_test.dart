import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinfit/features/dashboard/dashboard_screen.dart';
import 'package:kinfit/features/authentication/auth_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('dashboard shows available workout entry point', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const TestApp(child: DashboardScreen()));
    expect(find.text('Ready when you are'), findsOneWidget);
    expect(find.text('Squat'), findsOneWidget);
  });

  testWidgets('login validates email and password before a network request', (tester) async {
    await tester.pumpWidget(const TestApp(child: AuthScreen(page: AuthPage.login)));
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Use at least 8 characters'), findsOneWidget);
  });
}

class TestApp extends StatelessWidget {
  const TestApp({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => MaterialApp(home: child);
}
