import 'package:flutter/material.dart';

import '../features/authentication/auth_gate.dart';
import 'theme.dart';

class RebelApp extends StatelessWidget {
  const RebelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rebel Hairstyle',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.dark, // Light/Dark toggle comes with Settings later
      home: const AuthGate(),
    );
  }
}
