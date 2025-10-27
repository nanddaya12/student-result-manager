import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:muet_student_companion/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(ProviderScope(child: const MyApp()));

    // Verify that the login page is shown initially
    expect(find.text('MUET Student Companion'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
