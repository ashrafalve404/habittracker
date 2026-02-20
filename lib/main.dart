import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/habit_service.dart';
import 'services/notification_service.dart';
import 'utils/theme.dart';
import 'screens/splash_screen.dart';
import 'screens/main_navigation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/habit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize Hive
  await Hive.initFlutter();

  // Register adapters
  try {
    Hive.registerAdapter(HabitAdapter());
  } catch (e) {
    // Adapter already registered
  }

  // Open boxes
  await Hive.openBox('settings');
  await Hive.openBox<Habit>('habits');

  // Initialize services
  final habitService = HabitService();
  await habitService.init();

  final notificationService = NotificationService();
  await notificationService.init();

  runApp(MyApp(habitService: habitService, notificationService: notificationService));
}

class MyApp extends StatefulWidget {
  final HabitService habitService;
  final NotificationService notificationService;

  const MyApp({super.key, required this.habitService, required this.notificationService});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _showSplash = true;

  void _onInitializationComplete() {
    setState(() {
      _showSplash = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit Tracker',
      theme: AppTheme.getTheme('Light'),
      debugShowCheckedModeBanner: false,
      home: _showSplash 
          ? SplashScreen(onInitializationComplete: _onInitializationComplete)
          : MainNavigation(
              habitService: widget.habitService, 
              notificationService: widget.notificationService
            ),
    );
  }
}
