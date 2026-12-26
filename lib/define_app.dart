import 'package:flutter/material.dart';
import 'package:kova_app/providers/theme_provider.dart';

class App extends StatefulWidget {
  const new({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: default_ui_theme,
    );
  }
}