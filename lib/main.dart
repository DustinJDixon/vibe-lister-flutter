import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const VibeListenerApp());
}

class VibeListenerApp extends StatelessWidget {
  const VibeListenerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vibe Lister',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}