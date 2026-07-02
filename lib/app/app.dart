import 'package:flutter/material.dart';
import 'package:sangam/core/theme/app_theme.dart';
import 'package:sangam/features/auth/presentation/auth_gate.dart';

class SangamApp extends StatelessWidget {
  const SangamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sangam',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const AuthGate(),
    );
  }
}
