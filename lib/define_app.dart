import 'package:flutter/material.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/auth_screen.dart';
import 'package:kova_app/ui/screens/main_shell.dart';
import 'package:kova_app/ui/screens/welcome_screen.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final Future<bool> _sessionFuture =
      MockStore.instance.tryRestoreSession();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MockStore.instance,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: defaultUiTheme,
          darkTheme: darkUiTheme,
          themeMode: MockStore.instance.themeMode,
          home: FutureBuilder<bool>(
            future: _sessionFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Scaffold(
                  backgroundColor: Colors.white,
                  body: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Color(0xFF7B61FF),
                    ),
                  ),
                );
              }

              if (snapshot.data == true) {
                return const MainShell();
              }

              return Builder(
                builder: (innerContext) => WelcomeScreen(
                  onStart: () {
                    Navigator.of(innerContext).pushReplacement(
                      kovaRoute(const AuthScreen()),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}
