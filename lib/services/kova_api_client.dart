import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:kova_app/config/api_config.dart';
import 'package:kova_app/l10n/kova_l10n.dart';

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
        KovaL10n.t('insecure_conn'),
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
    if (text.contains('ai_generated_image_not_allowed')) {
      throw ApiException(res.statusCode, KovaL10n.t('ai_image_blocked'));
    }
    if (text.contains('account is marked as AI SLOP')) {
      throw ApiException(res.statusCode, KovaL10n.t('ai_slop_account_blocked'));
    }
    if (text.contains('only valid png, jpg, gif')) {
      throw ApiException(res.statusCode, KovaL10n.t('unsupported_image_format'));
    }
    if (text.length > 180) {
      text = '${text.substring(0, 180)}...';
    }
    throw ApiException(
      res.statusCode,
      text.isNotEmpty ? text : '${KovaL10n.t('server_error')} (${res.statusCode})',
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
        .timeout(const Duration(seconds: 30));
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
        .timeout(const Duration(seconds: 30));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<void> forgotPassword(String email) async {
    final res = await http
        .post(
          _uri('/api/auth/forgot-password'),
          headers: _headers(jsonBody: true),
          body: jsonEncode({'email': email}),
        )
        .timeout(const Duration(seconds: 30));
    _decodeResponse(res);
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final res = await http
        .post(
          _uri('/api/auth/reset-password'),
          headers: _headers(jsonBody: true),
          body: jsonEncode({
            'email': email,
            'code': code,
            'new_password': newPassword,
          }),
        )
        .timeout(const Duration(seconds: 30));
    _decodeResponse(res);
  }

  Future<Map<String, dynamic>> getMe() async {
    final res = await http
        .get(_uri('/api/me'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<Map<String, dynamic>> updateMe({
    String? username,
    String? firstName,
    String? lastName,
    String? bio,
    bool? isPrivate,
    String? avatarPosition,
    bool? notifyLikes,
    bool? notifyFollows,
    bool? notifyComments,
    bool? hideNsfw,
    bool? allowCommentsDefault,
    bool? showInSearch,
    bool? allowMentions,
    String? themeMode,
    String? language,
  }) async {
    final body = <String, dynamic>{};
    if (username != null) body['username'] = username;
    if (firstName != null) body['firstname'] = firstName;
    if (lastName != null) body['lastname'] = lastName;
    if (bio != null) body['bio'] = bio;
    if (isPrivate != null) body['isprivate'] = isPrivate;
    if (avatarPosition != null) body['avatar_position'] = avatarPosition;
    if (notifyLikes != null) body['notify_likes'] = notifyLikes;
    if (notifyFollows != null) body['notify_follows'] = notifyFollows;
    if (notifyComments != null) body['notify_comments'] = notifyComments;
    if (hideNsfw != null) body['hide_nsfw'] = hideNsfw;
    if (allowCommentsDefault != null) {
      body['allow_comments_default'] = allowCommentsDefault;
    }
    if (showInSearch != null) body['show_in_search'] = showInSearch;
    if (allowMentions != null) body['allow_mentions'] = allowMentions;
    if (themeMode != null) body['theme_mode'] = themeMode;
    if (language != null) body['language'] = language;

    final res = await http
        .patch(
          _uri('/api/me'),
          headers: _headers(jsonBody: true),
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 30));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<void> deleteMe() async {
    final res = await http
        .delete(_uri('/api/me'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    _decodeResponse(res);
  }

  Future<void> updateEmail({
    required String email,
    required String password,
  }) async {
    final res = await http
        .patch(
          _uri('/api/me/email'),
          headers: _headers(jsonBody: true),
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(const Duration(seconds: 30));
    _decodeResponse(res);
  }

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final res = await http
        .patch(
          _uri('/api/me/password'),
          headers: _headers(jsonBody: true),
          body: jsonEncode({
            'current_password': currentPassword,
            'new_password': newPassword,
          }),
        )
        .timeout(const Duration(seconds: 30));
    _decodeResponse(res);
  }

  Future<String> uploadAvatar(
    Uint8List bytes, {
    String filename = 'avatar.jpg',
  }) async {
    final req = http.MultipartRequest('PATCH', _uri('/api/me/avatar'));
    req.headers.addAll(_headers());
    req.files.add(
      http.MultipartFile.fromBytes('image', bytes, filename: filename),
    );
    final streamed = await req.send().timeout(const Duration(seconds: 40));
    final res = await http.Response.fromStream(streamed);
    final data = Map<String, dynamic>.from(_decodeResponse(res) as Map);
    return (data['avatar'] ?? '').toString();
  }

  Future<void> deleteAvatar() async {
    final res = await http
        .delete(_uri('/api/me/avatar'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    _decodeResponse(res);
  }

  Future<Map<String, dynamic>> updateBannerColor(String hexColor) async {
    final res = await http
        .patch(
          _uri('/api/me/banner'),
          headers: _headers(jsonBody: true),
          body: jsonEncode({'color': hexColor}),
        )
        .timeout(const Duration(seconds: 30));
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
    final streamed = await req.send().timeout(const Duration(seconds: 40));
    final res = await http.Response.fromStream(streamed);
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<Map<String, dynamic>> getUserProfile(String userId) async {
    final res = await http
        .get(_uri('/api/users/$userId'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    final res = await http
        .get(_uri('/api/users/search', {'q': query}), headers: _headers())
        .timeout(const Duration(seconds: 30));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> getFollowers(String userId) async {
    final res = await http
        .get(_uri('/api/users/$userId/followers'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> getFollowing(String userId) async {
    final res = await http
        .get(_uri('/api/users/$userId/following'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<bool> toggleFollow(String userId) async {
    final res = await http
        .post(_uri('/api/users/$userId/follow'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    final data = Map<String, dynamic>.from(_decodeResponse(res) as Map);
    return data['following'] == true;
  }

  Future<List<Map<String, dynamic>>> getArtworks({
    int limit = 14,
    int offset = 0,
  }) async {
    final res = await http
        .get(
          _uri('/api/artworks', {'limit': '$limit', 'offset': '$offset'}),
          headers: _headers(),
        )
        .timeout(const Duration(seconds: 30));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> getArtworkById(String artworkId) async {
    final res = await http
        .get(_uri('/api/artworks/$artworkId'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<List<Map<String, dynamic>>> searchArtworks(String query) async {
    final res = await http
        .get(_uri('/api/artworks/search', {'q': query}), headers: _headers())
        .timeout(const Duration(seconds: 30));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> getUserArtworks(String userId) async {
    final res = await http
        .get(_uri('/api/users/$userId/artworks'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> publishArtwork({
    required String title,
    required Uint8List imageBytes,
    String? description,
    String? externalLink,
    List<String> tags = const [],
    bool allowComments = true,
    String? groupId,
    String filename = 'artwork.jpg',
  }) async {
    final req = http.MultipartRequest('POST', _uri('/api/artworks'));
    req.headers.addAll(_headers());
    req.fields['title'] = title;
    if (description != null && description.isNotEmpty) {
      req.fields['description'] = description;
    }
    if (externalLink != null && externalLink.isNotEmpty) {
      req.fields['external_link'] = externalLink;
    }
    if (tags.isNotEmpty) {
      req.fields['tags'] = jsonEncode(tags);
    }
    if (groupId != null && groupId.isNotEmpty) {
      req.fields['group_id'] = groupId;
    }
    req.fields['allow_comments'] = allowComments ? 'true' : 'false';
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
        .timeout(const Duration(seconds: 30));
    _decodeResponse(res);
  }

  Future<Map<String, dynamic>> toggleLike(String artworkId) async {
    final res = await http
        .post(_uri('/api/artworks/$artworkId/like'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<List<Map<String, dynamic>>> getComments(String artworkId) async {
    final res = await http
        .get(_uri('/api/artworks/$artworkId/comments'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> addComment(String artworkId, String text) async {
    final res = await http
        .post(
          _uri('/api/artworks/$artworkId/comments'),
          headers: _headers(jsonBody: true),
          body: jsonEncode({'text': text}),
        )
        .timeout(const Duration(seconds: 30));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<Map<String, dynamic>> reportArtwork({
    required String artworkId,
    required String reason,
  }) async {
    final res = await http
        .post(
          _uri('/api/artworks/$artworkId/report'),
          headers: _headers(jsonBody: true),
          body: jsonEncode({'reason': reason}),
        )
        .timeout(const Duration(seconds: 30));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }


  Future<List<Map<String, dynamic>>> getBookmarks() async {
    final res = await http
        .get(_uri('/api/bookmarks'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<bool> toggleBookmark(String artworkId) async {
    final res = await http
        .post(_uri('/api/artworks/$artworkId/bookmark'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    final data = Map<String, dynamic>.from(_decodeResponse(res) as Map);
    return data['bookmarked'] == true;
  }

  Future<List<Map<String, dynamic>>> getNotifications() async {
    final res = await http
        .get(_uri('/api/notifications'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> markAllNotificationsRead() async {
    final res = await http
        .post(_uri('/api/notifications/read-all'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    _decodeResponse(res);
  }

  Future<void> markNotificationRead(String id) async {
    final res = await http
        .post(_uri('/api/notifications/$id/read'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    _decodeResponse(res);
  }

  Future<List<Map<String, dynamic>>> getGroups({
    String? styleTag,
    String? skillLevel,
  }) async {
    final query = <String, String>{};
    if (styleTag != null && styleTag.isNotEmpty) query['style_tag'] = styleTag;
    if (skillLevel != null && skillLevel.isNotEmpty) {
      query['skill_level'] = skillLevel;
    }
    final res = await http
        .get(_uri('/api/groups', query), headers: _headers())
        .timeout(const Duration(seconds: 30));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> createGroup({
    required String name,
    required String styleTag,
    required String skillLevel,
    String? description,
    Uint8List? avatarBytes,
  }) async {
    final req = http.MultipartRequest('POST', _uri('/api/groups'));
    req.headers.addAll(_headers());
    req.fields['name'] = name;
    req.fields['style_tag'] = styleTag;
    req.fields['skill_level'] = skillLevel;
    if (description != null && description.isNotEmpty) {
      req.fields['description'] = description;
    }
    if (avatarBytes != null) {
      req.files.add(
        http.MultipartFile.fromBytes(
          'avatar',
          avatarBytes,
          filename: 'group_avatar.jpg',
        ),
      );
    }
    final streamed = await req.send().timeout(const Duration(seconds: 30));
    final res = await http.Response.fromStream(streamed);
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<Map<String, dynamic>> getGroupDetail(String groupId) async {
    final res = await http
        .get(_uri('/api/groups/$groupId'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<Map<String, dynamic>> joinGroup(String groupId) async {
    final res = await http
        .post(_uri('/api/groups/$groupId/join'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<Map<String, dynamic>> leaveGroup(String groupId) async {
    final res = await http
        .delete(_uri('/api/groups/$groupId/leave'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }

  Future<List<Map<String, dynamic>>> getGroupArtworks(String groupId) async {
    final res = await http
        .get(_uri('/api/groups/$groupId/artworks'), headers: _headers())
        .timeout(const Duration(seconds: 30));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> getGroupMessages(
    String groupId, {
    int limit = 60,
  }) async {
    final res = await http
        .get(
          _uri('/api/groups/$groupId/messages', {'limit': '$limit'}),
          headers: _headers(),
        )
        .timeout(const Duration(seconds: 30));
    final list = _decodeResponse(res) as List;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> sendGroupMessage(
    String groupId,
    String content,
  ) async {
    final res = await http
        .post(
          _uri('/api/groups/$groupId/messages'),
          headers: _headers(jsonBody: true),
          body: jsonEncode({'content': content}),
        )
        .timeout(const Duration(seconds: 30));
    return Map<String, dynamic>.from(_decodeResponse(res) as Map);
  }
}
