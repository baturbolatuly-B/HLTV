import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';

void main() {
  runApp(const CsPortalApp());
}

class CsPortalApp extends StatelessWidget {
  const CsPortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CS:GO Portal',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const HomePage(),
      routes: {
        '/login': (_) => const LoginPage(),
      },
    );
  }
}
