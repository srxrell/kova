import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:kova_app/config/api_config.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class KovaApiClient {
  KovaApiClient._();
  static final KovaApiClient instance = KovaApiClient._();

  String? _token;
  String? get token => _token;
  bool get hasToken => _token != null && _token!.isNotEmpty;

  void setToken(String? token) {
    _token = token;
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = ApiConfig.baseUrl;
    final uri = Uri.parse('$base$path');
    if (uri.scheme != 'https' &&
        !(uri.scheme == 'http' && ApiConfig.isAllowedInsecureLocalHost(uri))) {
      throw ApiException(
        0,
        'Небезопасное соединение: для удалённого сервера требуется HTTPS',
      );
    }
    if (query == null || query.isEmpty) return uri;
    return uri.replace(queryParameters: query);
  }

  Map<String, String> _headers({bool jsonBody = false}) {
    final map = <String, String>{};
    if (jsonBody) map['Content-Type'] = 'application/json';
    if (_token != null && _token!.isNotEmpty) {
      map['Authorization'] = 'Bearer $_token';
    }
    return map;
  }

  dynamic _decodeResponse(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) {
      if (res.body.isEmpty) return null;
      return jsonDecode(utf8.decode(res.bodyBytes));
    }
    var text = utf8.decode(res.bodyBytes).trim();
    if (text.length > 180) {
      text = '${text.substring(0, 180)}...';
    }
    throw ApiException(
      res.statusCode,
      text.isNotEmpty ? text : 'Ошибка сервера (${res.statusCode})',
    );
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final res = await http
        .post(
          _uri('/api/auth/register'),
          headers: _headers(jsonBody: true),
          body: jsonEncode({
            'username': username,
            'email': email,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 15));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await http
        .post(
          _uri('/api/auth/login'),
          headers: _headers(jsonBody: true),
          body: jsonEncode({
            'email': email,
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 15));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<Map<String, dynamic>> getMe() async {
    final res = await http
        .get(_uri('/api/me'), headers: _headers())
        .timeout(const Duration(seconds: 15));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<void> updateMe({
    String? firstName,
    String? lastName,
    bool? isPrivate,
  }) async {
    final body = <String, dynamic>{};
    if (firstName != null) body['firstname'] = firstName;
    if (lastName != null) body['lastname'] = lastName;
    if (isPrivate != null) body['isprivate'] = isPrivate;

    final res = await http
        .patch(
          _uri('/api/me'),
          headers: _headers(jsonBody: true),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));
    _decodeResponse(res);
  }

  Future<String> uploadAvatar(Uint8List bytes, {String filename = 'avatar.jpg'}) async {
    final req = http.MultipartRequest('PATCH', _uri('/api/me/avatar'));
    req.headers.addAll(_headers());
    req.files.add(
      http.MultipartFile.fromBytes('image', bytes, filename: filename),
    );
    final streamed = await req.send().timeout(const Duration(seconds: 30));
    final res = await http.Response.fromStream(streamed);
    final data = Map<String, dynamic>.from(_decodeResponse(res) as Map);
    return (data['avatar'] ?? '').toString();
  }

  Future<Map<String, dynamic>> updateBannerColor(String hexColor) async {
    final res = await http
        .patch(
          _uri('/api/me/banner'),
          headers: _headers(jsonBody: true),
          body: jsonEncode({'color': hexColor}),
        )
        .timeout(const Duration(seconds: 15));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<Map<String, dynamic>> uploadBannerImage(
    Uint8List bytes, {
    String filename = 'banner.jpg',
  }) async {
    final req = http.MultipartRequest('PATCH', _uri('/api/me/banner'));
    req.headers.addAll(_headers());
    req.files.add(
      http.MultipartFile.fromBytes('image', bytes, filename: filename),
    );
    final streamed = await req.send().timeout(const Duration(seconds: 30));
    final res = await http.Response.fromStream(streamed);
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<Map<String, dynamic>> getUserProfile(String userId) async {
    final res = await http
        .get(_uri('/api/users/$userId'), headers: _headers())
        .timeout(const Duration(seconds: 15));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<bool> toggleFollow(String userId) async {
    final res = await http
        .post(_uri('/api/users/$userId/follow'), headers: _headers())
        .timeout(const Duration(seconds: 15));
    final data = Map<String, dynamic>.from(_decodeResponse(res) as Map);
    return data['following'] == true;
  }

  Future<List<Map<String, dynamic>>> getArtworks() async {
    final res = await http
        .get(_uri('/api/artworks'), headers: _headers())
        .timeout(const Duration(seconds: 15));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> searchArtworks(String query) async {
    final res = await http
        .get(_uri('/api/artworks/search', {'q': query}), headers: _headers())
        .timeout(const Duration(seconds: 15));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> getUserArtworks(String userId) async {
    final res = await http
        .get(_uri('/api/users/$userId/artworks'), headers: _headers())
        .timeout(const Duration(seconds: 15));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> publishArtwork({
    required String title,
    required Uint8List imageBytes,
    String filename = 'artwork.jpg',
  }) async {
    final req = http.MultipartRequest('POST', _uri('/api/artworks'));
    req.headers.addAll(_headers());
    req.fields['title'] = title;
    req.files.add(
      http.MultipartFile.fromBytes('image', imageBytes, filename: filename),
    );
    final streamed = await req.send().timeout(const Duration(seconds: 45));
    final res = await http.Response.fromStream(streamed);
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<void> deleteArtwork(String artworkId) async {
    final res = await http
        .delete(_uri('/api/artworks/$artworkId'), headers: _headers())
        .timeout(const Duration(seconds: 15));
    _decodeResponse(res);
  }

  Future<List<Map<String, dynamic>>> getBookmarks() async {
    final res = await http
        .get(_uri('/api/bookmarks'), headers: _headers())
        .timeout(const Duration(seconds: 15));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<bool> toggleBookmark(String artworkId) async {
    final res = await http
        .post(_uri('/api/artworks/$artworkId/bookmark'), headers: _headers())
        .timeout(const Duration(seconds: 15));
    final data = Map<String, dynamic>.from(_decodeResponse(res) as Map);
    return data['bookmarked'] == true;
  }
}
