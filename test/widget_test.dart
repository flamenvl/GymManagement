
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gym_management_system/app.dart';

void main() {
  testWidgets('Gym Management System starts correctly',
          (WidgetTester tester) async {
        await tester.pumpWidget(const GymManagementApp());

        // Check that the application starts.
        expect(find.byType(MaterialApp), findsOneWidget);

        // Check that the application has a visible interface.
        expect(find.byType(Scaffold), findsWidgets);
      });
}
