import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

import 'theme/app_theme.dart';

import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.init();

  runApp(const MemoCareApp());
}

class MemoCareApp extends StatelessWidget {
  const MemoCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'MemoCare',

      theme: AppTheme.lightTheme,

      home: const HomeScreen(),
    );
  }
}
