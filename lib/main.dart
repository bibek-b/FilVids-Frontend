import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const FocusTubeApp());
}

class FocusTubeApp extends StatelessWidget {
  const FocusTubeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FocusTube',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blueGrey,
        brightness: Brightness.light,
      ),
      home: const HomeScreen(),
    );
  }
}