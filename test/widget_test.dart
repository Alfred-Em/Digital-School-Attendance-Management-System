// Presentation test: checks that the role login validates input and opens the teacher workspace.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:attendance_management_system/main.dart';

/// Runs the focused login-to-teacher smoke test.
void main() {
  /// Confirms invalid fields are rejected and valid demo credentials can continue.
  testWidgets('login validation opens the teacher workspace', (tester) async {
    await tester.pumpWidget(const AttendanceApp());

    await tester.tap(find.text('Continue as Teacher'));
    await tester.pump();
    expect(find.text('Please enter your name'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Amina Mwakalinga');
    await tester.enterText(fields.at(1), 'demo123');
    await tester.tap(find.text('Continue as Teacher'));
    await tester.pumpAndSettle();

    expect(find.text('Teacher workspace'), findsOneWidget);
    expect(find.text('Take attendance'), findsOneWidget);
    expect(find.text('Amina Mwakalinga'), findsOneWidget);
  });
}
