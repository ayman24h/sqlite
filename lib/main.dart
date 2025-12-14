import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  /// INIT DP HERE IF NEEDED
  // final DBHelper dbHelper = DBHelper();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}
