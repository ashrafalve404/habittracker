// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:habittracker/main.dart';
import 'package:habittracker/services/habit_service.dart';
import 'package:habittracker/services/notification_service.dart';
import 'package:habittracker/models/habit.dart';

void main() {
  testWidgets('Habit tracker app loads', (WidgetTester tester) async {
    // Initialize Hive for testing
    await Hive.initFlutter();
    
    try {
      Hive.registerAdapter(HabitAdapter());
    } catch (e) {
      // Adapter already registered
    }
    
    await Hive.openBox('settings');
    await Hive.openBox<Habit>('habits');

    final habitService = HabitService();
    await habitService.init();

    final notificationService = NotificationService();
    await notificationService.init();

    // Build our app and trigger a frame.
    await tester.pumpWidget(MyApp(
      habitService: habitService,
      notificationService: notificationService,
    ));

    // Verify that the bottom navigation bar exists
    expect(find.byType(BottomNavigationBar), findsOneWidget);

    // Verify that the FAB exists
    expect(find.byType(FloatingActionButton), findsOneWidget);

    // Verify app title exists
    expect(find.text('Habit Tracker'), findsWidgets);
  });
}
