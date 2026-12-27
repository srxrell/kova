import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kova_app/config/api_config.dart';
import 'package:kova_app/services/kova_api_client.dart';
import 'package:kova_app/ui/screens/publish_art.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ProfileAvatarPosition { left, top, right }

class KovaUser {
  final String id;
  String displayName;
  String username;
  String bio;
  String? avatarUrl;
  Uint8List? avatarBytes;
  String bannerType; // 'color' | 'image'
  String bannerBg; // HEX color or URL
  Uint8List? bannerBytes;
  int followersCount;
  int followingCount;
  int artworksCount;
  bool isFollowing;

  KovaUser({
    required this.id,
    required this.displayName,
    required this.username,
    this.bio = '',
    this.avatarUrl,
    this.avatarBytes,
    this.bannerType = 'color',
    this.bannerBg = '#8372F8',
    this.bannerBytes,
    this.followersCount = 0,
    this.followingCount = 0,
    this.artworksCount = 0,
    this.isFollowing = false,
  });
}

class KovaComment {
  final String id;
  final String authorId;
  final String authorName;
  final String authorUsername;
  final String text;
  final String timeAgo;

  KovaComment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorUsername,
    required this.text,
    required this.timeAgo,
  });
}

class KovaArtwork {
  final String id;
  final String title;
  final String description;
  final double aspectRatio;
  final Color placeholderColor;
  final String? imageUrl;
  final Uint8List? imageBytes;
  final String authorId;
  final List<String> tags;
  final String? externalLink;
  int likesCount;
  bool isLiked;
  bool isSaved;
  final bool allowComments;
  final List<KovaComment> comments;

  KovaArtwork({
    required this.id,
    required this.title,
    required this.description,
    required this.aspectRatio,
    required this.placeholderColor,
    this.imageUrl,
    this.imageBytes,
    required this.authorId,
    this.tags = const [],
    this.externalLink,
    this.likesCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.allowComments = true,
    List<KovaComment>? comments,
  }) : comments = comments ?? [];
}

class MockStore extends ChangeNotifier {
  MockStore._();
  static final MockStore instance = MockStore._();

  static const _tokenKey = 'kova_jwt_token';
  static const _userIdKey = 'kova_user_id';
  static const _emailKey = 'kova_user_email';

  final KovaApiClient _api = KovaApiClient.instance;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  String email = '';
  ProfileAvatarPosition avatarPosition = ProfileAvatarPosition.right;
  bool isLoadingFeed = false;
  bool isLoadingBookmarks = false;

  // Настройки приватности
  bool isPrivateAccount = false;
  bool allowCommentsByDefault = true;
  bool showInSearch = true;
  bool allowMessagesFromStrangers = true;

  KovaUser currentUser = KovaUser(
    id: 'me',
    displayName: 'KOVA Artist',
    username: 'artist',
    bannerType: 'color',
    bannerBg: '#8372F8',
  );

  final List<KovaUser> users = [];
  final List<KovaArtwork> artworks = [];
  final Set<String> _savedIds = {};

  final List<String> popularTags = const [
    '3d',
    'neon',
    'minimal',
    'illustration',
    'character',
    'scifi',
    'pixelart',
    'abstract',
    'portrait',
    'sketch',
  ];

  String? _resolveImageUrl(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    if (raw.startsWith('https://')) return raw;
    if (raw.startsWith('http://')) {
      final uri = Uri.tryParse(raw);
      if (uri != null && ApiConfig.isAllowedInsecureLocalHost(uri)) {
        return raw;
      }
      return null;
    }
    if (raw.startsWith('/')) return '${ApiConfig.baseUrl}$raw';
    return '${ApiConfig.baseUrl}/$raw';
  }

  KovaUser _userFromJson(Map<String, dynamic> j) {
    final first = (j['firstname'] ?? '').toString().trim();
    final last = (j['lastname'] ?? '').toString().trim();
    final username = (j['username'] ?? '').toString();
    final full = [first, last].where((s) => s.isNotEmpty).join(' ');
    return KovaUser(
      id: (j['id'] ?? '').toString(),
      displayName: full.isNotEmpty ? full : username,
      username: username,
      avatarUrl: _resolveImageUrl(j['avatar']?.toString()),
      bannerType: (j['banner_type'] ?? 'color').toString(),
      bannerBg: (j['bannerbg'] ?? '#8372F8').toString(),
      followersCount: (j['followers_count'] as num?)?.toInt() ?? 0,
      followingCount: (j['following_count'] as num?)?.toInt() ?? 0,
      artworksCount: (j['artworks_count'] as num?)?.toInt() ?? 0,
    );
  }

  KovaArtwork _artworkFromJson(
    Map<String, dynamic> j, {
    String? fallbackAuthorId,
  }) {
    final w = (j['width'] as num?)?.toDouble() ?? 0;
    final h = (j['height'] as num?)?.toDouble() ?? 0;
    final ratio = (w > 0 && h > 0) ? (w / h).clamp(0.55, 1.8) : 0.85;
    final id = (j['id'] ?? '').toString();
    final authorId = (j['author_id'] ?? j['user_id'] ?? fallbackAuthorId ?? '')
        .toString();

    final authorUsername = (j['username'] ?? '').toString();
    if (authorId.isNotEmpty && authorUsername.isNotEmpty) {
      _upsertUser(
        KovaUser(
          id: authorId,
          displayName: authorUsername,
          username: authorUsername,
          avatarUrl: _resolveImageUrl(j['avatar']?.toString()),
        ),
      );
    }

    return KovaArtwork(
      id: id,
      title: (j['title'] ?? 'Без названия').toString(),
      description: '',
      aspectRatio: ratio,
      placeholderColor: const Color(0xFFE5DCFF),
      imageUrl: _resolveImageUrl(j['image_url']?.toString()),
      authorId: authorId,
      isSaved: _savedIds.contains(id),
    );
  }

  void _upsertUser(KovaUser user) {
    if (user.id == currentUser.id) return;
    final idx = users.indexWhere((u) => u.id == user.id);
    if (idx >= 0) {
      final existing = users[idx];
      existing.username = user.username.isNotEmpty ? user.username : existing.username;
      if (user.displayName.isNotEmpty) existing.displayName = user.displayName;
      if (user.avatarUrl != null) existing.avatarUrl = user.avatarUrl;
      if (user.followersCount > 0) existing.followersCount = user.followersCount;
      if (user.followingCount > 0) existing.followingCount = user.followingCount;
      if (user.artworksCount > 0) existing.artworksCount = user.artworksCount;
      existing.bannerType = user.bannerType;
      existing.bannerBg = user.bannerBg;
    } else {
      users.add(user);
    }
  }

  Future<bool> tryRestoreSession() async {
    // Удаляем старые незашифрованные ключи из SharedPreferences при миграции
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_emailKey);

    final token = await _secureStorage.read(key: _tokenKey);
    if (token == null || token.isEmpty) return false;
    _api.setToken(token);
    email = (await _secureStorage.read(key: _emailKey)) ?? '';
    try {
      await refreshAll();
      return true;
    } catch (_) {
      await logout();
      return false;
    }
  }

  Future<void> _saveSession(String token, String userId, String emailInput) async {
    await _secureStorage.write(key: _tokenKey, value: token);
    await _secureStorage.write(key: _userIdKey, value: userId);
    await _secureStorage.write(key: _emailKey, value: emailInput);
  }

  Future<void> login(String emailInput, String password) async {
    final data = await _api.login(email: emailInput, password: password);
    final token = (data['token'] ?? '').toString();
    final userId = (data['id'] ?? '').toString();
    _api.setToken(token);
    email = emailInput;

    await _saveSession(token, userId, emailInput);
    await refreshAll();
  }

  Future<void> register(String username, String emailInput, String password) async {
    final data = await _api.register(
      username: username,
      email: emailInput,
      password: password,
    );
    final token = (data['token'] ?? '').toString();
    final userId = (data['id'] ?? '').toString();
    _api.setToken(token);
    email = emailInput;

    await _saveSession(token, userId, emailInput);
    await refreshAll();
  }

  Future<void> logout() async {
    _api.setToken(null);
    await _secureStorage.delete(key: _tokenKey);
    await _secureStorage.delete(key: _userIdKey);
    await _secureStorage.delete(key: _emailKey);
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    _savedIds.clear();
    artworks.clear();
    users.clear();
    notifyListeners();
  }

  Future<void> refreshAll() async {
    await Future.wait([
      fetchMe(),
      fetchBookmarks(),
      fetchArtworks(),
    ]);
  }

  Future<void> fetchMe() async {
    if (!_api.hasToken) return;
    final data = await _api.getMe();
    currentUser = _userFromJson(data);
    isPrivateAccount = data['isprivate'] == true;
    notifyListeners();
  }

  Future<void> fetchArtworks() async {
    isLoadingFeed = true;
    notifyListeners();
    try {
      final list = await _api.getArtworks();
      artworks
        ..clear()
        ..addAll(list.map((j) => _artworkFromJson(j)));
    } finally {
      isLoadingFeed = false;
      notifyListeners();
    }
  }

  Future<void> fetchBookmarks() async {
    if (!_api.hasToken) return;
    isLoadingBookmarks = true;
    notifyListeners();
    try {
      final list = await _api.getBookmarks();
      _savedIds
        ..clear()
        ..addAll(list.map((j) => (j['id'] ?? '').toString()));
      for (final art in artworks) {
        art.isSaved = _savedIds.contains(art.id);
      }
      for (final j in list) {
        final mapped = _artworkFromJson(j);
        mapped.isSaved = true;
        if (!artworks.any((a) => a.id == mapped.id)) {
          artworks.add(mapped);
        }
      }
    } finally {
      isLoadingBookmarks = false;
      notifyListeners();
    }
  }

  Future<void> fetchUserProfile(String userId) async {
    if (userId == currentUser.id) {
      await fetchMe();
      final list = await _api.getUserArtworks(userId);
      _mergeUserArtworks(userId, list);
      return;
    }
    final data = await _api.getUserProfile(userId);
    final user = _userFromJson(data);
    _upsertUser(user);
    final list = await _api.getUserArtworks(userId);
    _mergeUserArtworks(userId, list);
    notifyListeners();
  }

  void _mergeUserArtworks(String userId, List<Map<String, dynamic>> list) {
    for (final j in list) {
      final art = _artworkFromJson(j, fallbackAuthorId: userId);
      final idx = artworks.indexWhere((a) => a.id == art.id);
      if (idx == -1) {
        artworks.add(art);
      }
    }
  }

  Future<List<KovaArtwork>> searchArtworksRemote(String query) async {
    final q = query.trim();
    if (q.isEmpty) return artworks;
    final list = await _api.searchArtworks(q);
    return list.map((j) => _artworkFromJson(j)).toList();
  }

  KovaUser getUserById(String id) {
    if (id == currentUser.id) return currentUser;
    return users.firstWhere(
      (u) => u.id == id,
      orElse: () => KovaUser(
        id: id,
        displayName: 'Artist',
        username: 'artist',
      ),
    );
  }

  KovaUser getUserByUsername(String username) {
    if (username == currentUser.username) return currentUser;
    return users.firstWhere(
      (u) => u.username == username,
      orElse: () => currentUser,
    );
  }

  List<KovaArtwork> get savedArtworks =>
      artworks.where((a) => a.isSaved).toList();

  List<KovaArtwork> artworksByAuthor(String userId) =>
      artworks.where((a) => a.authorId == userId).toList();

  List<KovaUser> followersOf(String userId) =>
      users.where((u) => u.id != userId).toList();

  List<KovaUser> followingOf(String userId) =>
      users.where((u) => u.isFollowing).toList();

  void toggleLike(String artworkId) {
    final art = artworks.firstWhere((a) => a.id == artworkId);
    art.isLiked = !art.isLiked;
    art.likesCount += art.isLiked ? 1 : -1;
    notifyListeners();
  }

  Future<void> toggleSave(String artworkId) async {
    final art = artworks.firstWhere((a) => a.id == artworkId);
    final prev = art.isSaved;
    art.isSaved = !prev;
    if (art.isSaved) {
      _savedIds.add(artworkId);
    } else {
      _savedIds.remove(artworkId);
    }
    notifyListeners();

    try {
      final bookmarked = await _api.toggleBookmark(artworkId);
      art.isSaved = bookmarked;
      if (bookmarked) {
        _savedIds.add(artworkId);
      } else {
        _savedIds.remove(artworkId);
      }
      notifyListeners();
    } catch (_) {
      art.isSaved = prev;
      if (prev) {
        _savedIds.add(artworkId);
      } else {
        _savedIds.remove(artworkId);
      }
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleFollow(String userId) async {
    if (userId == currentUser.id) return;
    final user = getUserById(userId);
    final prev = user.isFollowing;
    user.isFollowing = !prev;
    user.followersCount += user.isFollowing ? 1 : -1;
    currentUser.followingCount += user.isFollowing ? 1 : -1;
    notifyListeners();

    try {
      final following = await _api.toggleFollow(userId);
      if (following != user.isFollowing) {
        user.isFollowing = following;
        notifyListeners();
      }
    } catch (_) {
      user.isFollowing = prev;
      user.followersCount += prev ? 1 : -1;
      currentUser.followingCount += prev ? 1 : -1;
      notifyListeners();
      rethrow;
    }
  }

  void addComment(String artworkId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final art = artworks.firstWhere((a) => a.id == artworkId);
    if (!art.allowComments) return;
    art.comments.insert(
      0,
      KovaComment(
        id: 'c_${DateTime.now().millisecondsSinceEpoch}',
        authorId: currentUser.id,
        authorName: currentUser.displayName,
        authorUsername: currentUser.username,
        text: trimmed,
        timeAgo: 'Только что',
      ),
    );
    notifyListeners();
  }

  void setAvatarPosition(ProfileAvatarPosition pos) {
    avatarPosition = pos;
    notifyListeners();
  }

  Future<void> updateProfileRemote({
    required String displayName,
    required String username,
    required String bio,
    required String bannerType,
    required String bannerBg,
    Uint8List? avatarBytes,
    bool clearAvatar = false,
    Uint8List? bannerBytes,
    bool clearBannerBytes = false,
  }) async {
    final parts = displayName.trim().split(RegExp(r'\s+'));
    final firstName = parts.isNotEmpty ? parts.first : '';
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    await _api.updateMe(firstName: firstName, lastName: lastName);

    if (avatarBytes != null && !clearAvatar) {
      final avatarUrl = await _api.uploadAvatar(avatarBytes);
      currentUser.avatarUrl = _resolveImageUrl(avatarUrl);
      currentUser.avatarBytes = avatarBytes;
    } else if (clearAvatar) {
      currentUser.avatarBytes = null;
      currentUser.avatarUrl = null;
    }

    if (bannerType == 'image' && bannerBytes != null && !clearBannerBytes) {
      final res = await _api.uploadBannerImage(bannerBytes);
      currentUser.bannerType = 'image';
      currentUser.bannerBg =
          _resolveImageUrl(res['bannerbg']?.toString()) ?? bannerBg;
      currentUser.bannerBytes = bannerBytes;
    } else if (bannerType == 'color') {
      final res = await _api.updateBannerColor(bannerBg);
      currentUser.bannerType = 'color';
      currentUser.bannerBg = (res['bannerbg'] ?? bannerBg).toString();
      currentUser.bannerBytes = null;
    }

    currentUser.displayName = displayName.trim();
    currentUser.username = username.trim().replaceAll('@', '');
    currentUser.bio = bio.trim();
    notifyListeners();
  }

  void updateEmail(String newEmail) {
    email = newEmail.trim();
    notifyListeners();
  }

  Future<void> publishArtworkRemote(PublishArtworkPayload payload) async {
    final title = (payload.title?.trim().isNotEmpty ?? false)
        ? payload.title!.trim()
        : 'Без названия';
    final created = await _api.publishArtwork(
      title: title,
      imageBytes: payload.imageBytes,
    );
    final art = _artworkFromJson(created, fallbackAuthorId: currentUser.id);
    artworks.insert(0, art);
    currentUser.artworksCount += 1;
    notifyListeners();
  }

  Future<void> deleteArtworkRemote(String artworkId) async {
    await _api.deleteArtwork(artworkId);
    artworks.removeWhere((a) => a.id == artworkId);
    _savedIds.remove(artworkId);
    if (currentUser.artworksCount > 0) {
      currentUser.artworksCount -= 1;
    }
    notifyListeners();
  }

  Future<void> updatePrivacyRemote({
    bool? privateAccount,
    bool? commentsDefault,
    bool? inSearch,
    bool? messagesFromStrangers,
  }) async {
    if (privateAccount != null) {
      isPrivateAccount = privateAccount;
      notifyListeners();
      await _api.updateMe(isPrivate: privateAccount);
    }
    if (commentsDefault != null) allowCommentsByDefault = commentsDefault;
    if (inSearch != null) showInSearch = inSearch;
    if (messagesFromStrangers != null) {
      allowMessagesFromStrangers = messagesFromStrangers;
    }
    notifyListeners();
  }
}
