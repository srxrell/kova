import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/artwork_detail_screen.dart';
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
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  late final Future<bool> _sessionFuture =
      MockStore.instance.tryRestoreSession();
  bool _handledInitialLink = false;

  String? _extractSharedArtworkId() {
    final uri = Uri.base;
    final fromQuery = uri.queryParameters['artwork']?.trim();
    if (fromQuery != null && fromQuery.isNotEmpty) return fromQuery;

    final segments = uri.pathSegments;
    final idx = segments.indexOf('artwork');
    if (idx >= 0 && idx + 1 < segments.length && segments[idx + 1].isNotEmpty) {
      return segments[idx + 1];
    }

    if (uri.fragment.isNotEmpty) {
      final fragUri = Uri.tryParse(uri.fragment);
      final fragQuery = fragUri?.queryParameters['artwork']?.trim();
      if (fragQuery != null && fragQuery.isNotEmpty) return fragQuery;
      final fragSegs = fragUri?.pathSegments ?? const <String>[];
      final fIdx = fragSegs.indexOf('artwork');
      if (fIdx >= 0 &&
          fIdx + 1 < fragSegs.length &&
          fragSegs[fIdx + 1].isNotEmpty) {
        return fragSegs[fIdx + 1];
      }
    }
    return null;
  }

  void _maybeOpenSharedArtwork() {
    if (_handledInitialLink) return;
    _handledInitialLink = true;
    final artworkId = _extractSharedArtworkId();
    if (artworkId == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navKey.currentState?.push(
        kovaRoute(ArtworkDetailScreen(artworkId: artworkId)),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: MockStore.instance.appPrefsVersion,
      builder: (context, _, _) {
        return MaterialApp(
          navigatorKey: _navKey,
          debugShowCheckedModeBanner: false,
          theme: defaultUiTheme,
          darkTheme: darkUiTheme,
          themeMode: MockStore.instance.themeMode,
          scrollBehavior: const MaterialScrollBehavior().copyWith(
            dragDevices: {
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
              PointerDeviceKind.trackpad,
            },
          ),
          home: FutureBuilder<bool>(
            future: _sessionFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return Scaffold(
                  backgroundColor: context.kova.bg,
                  body: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Color(0xFF7B61FF),
                    ),
                  ),
                );
              }

              _maybeOpenSharedArtwork();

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
