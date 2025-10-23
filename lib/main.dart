import 'package:flutter/material.dart';
import 'cadastro.dart';
import 'login.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Reportit',
      debugShowCheckedModeBanner: false,
      home: Login(),
    );
  }
}