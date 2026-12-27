import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  /// Когда задеплоишь бэкенд на Render — впиши сюда URL, например:
  /// static const String customBaseUrl = 'https://kova-backend.onrender.com';
  ///
  /// Для теста на реальном телефоне по Wi-Fi впиши локальный IP ПК:
  /// static const String customBaseUrl = 'http://192.168.100.10:8080';
  static const String customBaseUrl = 'https://kova-backend-3nk8.onrender.com';

  static String get baseUrl {
    if (customBaseUrl.isNotEmpty) {
      return customBaseUrl.endsWith('/')
          ? customBaseUrl.substring(0, customBaseUrl.length - 1)
          : customBaseUrl;
    }
    if (kIsWeb) return 'http://localhost:8080';
    if (Platform.isAndroid) return 'http://10.0.2.2:8080';
    return 'http://localhost:8080';
  }

  static bool isAllowedInsecureLocalHost(Uri uri) {
    final host = uri.host.toLowerCase();
    return host == 'localhost' ||
        host == '127.0.0.1' ||
        host == '10.0.2.2' ||
        host.startsWith('192.168.') ||
        host.startsWith('10.');
  }
}
