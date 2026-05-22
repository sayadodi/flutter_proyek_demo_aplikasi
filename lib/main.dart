import 'package:flutter/material.dart';
import 'predict_page.dart'; // Import file yang baru dibuat

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Glucova App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const PredictPage(), // Set ke halaman PredictPage
    );
  }
}
