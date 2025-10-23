import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'login.dart';

void main() async {
  print("✅Main");
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa o banco (recria se tiver sido apagado)
  await DatabaseHelper.instance.database;

  // Inicializar o app
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp();


  @override
  Widget build (BuildContext context) {


    return MaterialApp(
      title: 'Reportit',
      debugShowCheckedModeBanner: false,
      home: Login(),
    );
  }
}