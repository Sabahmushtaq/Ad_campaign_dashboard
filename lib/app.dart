import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Ad Dashboard",
      theme: AppTheme.lightTheme,
      home: const Scaffold(
        body: Center(
          child: Text("Ad Dashboard"),
        ),
      ),
    );
  }
}
