import 'package:cisy_mobile/screens/login_screen.dart';
import 'package:cisy_mobile/screens/signup_screen.dart';
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

class CisyApp extends StatelessWidget {
  const CisyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CiSy',
      debugShowCheckedModeBanner: false,
        theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFC71418),
            dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
        ).copyWith(primary: const Color(0xFFC71418)),
        ),
      home: const SignupScreen(),
    );
  }
}