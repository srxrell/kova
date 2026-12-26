import 'package:flutter/material.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/auth_screen.dart';
import 'package:kova_app/ui/screens/homepage.dart';
import 'package:kova_app/ui/screens/profile_view.dart';
import 'package:kova_app/ui/screens/welcome_screen.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: defaultUiTheme,
      home: Builder(
        builder: (innerContext) => WelcomeScreen(
          onStart: () {
            Navigator.of(innerContext).pushReplacement(
              kovaRoute(WelcomeScreen(onStart: () => {
                Navigator.of(context).push(kovaRoute(AuthScreen()))
              },)),
            );
          },
        ),
      ),
    );
  }
}

