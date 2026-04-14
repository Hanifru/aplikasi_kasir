import 'package:flutter/material.dart';
import 'package:aplikasi_kasir/pages/login_page.dart';
import 'package:aplikasi_kasir/pages/home_page.dart';
import 'package:aplikasi_kasir/utils/session_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool login = await SessionManager.isLoggedIn();
  runApp(MyApp(isLoggedIn: login));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kasir Pro',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: isLoggedIn ? const HomePage() : const LoginPage(),
    );
  }
}
