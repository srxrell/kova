import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kova_app/config/api_config.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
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
  String bannerType;
  String bannerBg;
  Uint8List? bannerBytes;
  int followersCount;
  int followingCount;
  int artworksCount;
  bool isFollowing;
  bool isAiSlopMarked;
  ProfileAvatarPosition avatarPosition;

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
    this.isAiSlopMarked = false,
    this.avatarPosition = ProfileAvatarPosition.right,
  });
}

class KovaComment {
  final String id;
  final String authorId;
  final String authorName;
  final String authorUsername;
  final String? authorAvatarUrl;
  final String text;
  final String timeAgo;

  KovaComment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorUsername,
    this.authorAvatarUrl,
    required this.text,
    required this.timeAgo,
  });
}

class KovaNotificationItem {
  final String id;
  final String type;
  final String actorId;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String artworkId;
  final String artworkTitle;
  final String? artworkUrl;
  final String text;
  final String timeAgo;
  bool isUnread;

  KovaNotificationItem({
    required this.id,
    required this.type,
    required this.actorId,
    required this.username,
    required this.displayName,
    this.avatarUrl,
    this.artworkId = '',
    this.artworkTitle = '',
    this.artworkUrl,
    required this.text,
    required this.timeAgo,
    required this.isUnread,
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
  int commentsCount;
  bool isLiked;
  bool isSaved;
  final bool allowComments;
  final List<KovaComment> comments;
  final bool isAiSlopMarked;
  bool authorIsAiSlopMarked;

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
    this.commentsCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.allowComments = true,
    List<KovaComment>? comments,
    this.isAiSlopMarked = false,
    this.authorIsAiSlopMarked = false,
  }) : comments = comments ?? [];
}

class KovaGroup {
  final String id;
  final String name;
  final String? avatarUrl;
  final String? description;
  final String styleTag;
  final String skillLevel;
  final String creatorId;
  int memberCount;
  bool isMember;

  KovaGroup({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.description,
    required this.styleTag,
    required this.skillLevel,
    required this.creatorId,
    this.memberCount = 1,
    this.isMember = false,
  });
}

class KovaGroupMessage {
  final String id;
  final String groupId;
  final String userId;
  final String authorName;
  final String authorUsername;
  final String? authorAvatarUrl;
  final String text;
  final String timeAgo;

  KovaGroupMessage({
    required this.id,
    required this.groupId,
    required this.userId,
    required this.authorName,
    required this.authorUsername,
    this.authorAvatarUrl,
    required this.text,
    required this.timeAgo,
  });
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
  bool isLoadingMoreFeed = false;
  bool hasMoreFeed = true;
  bool isLoadingBookmarks = false;
  bool isLoadingNotifications = false;
  bool isLoadingGroups = false;
  final List<KovaGroup> groups = [];

  bool isPrivateAccount = false;
  bool allowCommentsByDefault = true;
  bool showInSearch = true;
  bool allowMessagesFromStrangers = true;
  bool notifyLikes = true;
  bool notifyFollows = true;
  bool notifyComments = true;
  bool hideNsfw = true;
  int themeModeIndex = 0;
  String language = 'en';
  final ValueNotifier<int> appPrefsVersion = ValueNotifier<int>(0);

  ThemeMode get themeMode {
    switch (themeModeIndex) {
      case 1:
        return ThemeMode.dark;
      case 2:
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }

  KovaUser currentUser = KovaUser(
    id: 'me',
    displayName: 'KOVA Artist',
    username: 'artist',
    bannerType: 'color',
    bannerBg: '#8372F8',
  );

  final List<KovaUser> users = [];
  final List<KovaArtwork> artworks = [];
  final List<KovaNotificationItem> notifications = [];
  final Map<String, List<KovaUser>> _followersCache = {};
  final Map<String, List<KovaUser>> _followingCache = {};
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

  ProfileAvatarPosition _parseAvatarPosition(String? raw) {
    switch ((raw ?? '').toLowerCase()) {
      case 'left':
        return ProfileAvatarPosition.left;
      case 'top':
        return ProfileAvatarPosition.top;
      default:
        return ProfileAvatarPosition.right;
    }
  }

  String _avatarPositionToString(ProfileAvatarPosition pos) {
    switch (pos) {
      case ProfileAvatarPosition.left:
        return 'left';
      case ProfileAvatarPosition.top:
        return 'top';
      case ProfileAvatarPosition.right:
        return 'right';
    }
  }

  String _formatTimeAgo(String? iso) {
    if (iso == null || iso.isEmpty) return KovaL10n.t('time_recently');
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return KovaL10n.t('time_recently');
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return KovaL10n.t('time_just_now');
    if (diff.inMinutes < 60) return '${diff.inMinutes} ${KovaL10n.t('time_min_ago')}';
    if (diff.inHours < 24) return '${diff.inHours} ${KovaL10n.t('time_hr_ago')}';
    if (diff.inDays < 7) return '${diff.inDays} ${KovaL10n.t('time_day_ago')}';
    return '${dt.day.toString().padLeft(2, '0')}.${dt.month.toString().padLeft(2, '0')}';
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
      bio: (j['bio'] ?? '').toString(),
      avatarUrl: _resolveImageUrl(j['avatar']?.toString()),
      bannerType: (j['banner_type'] ?? 'color').toString(),
      bannerBg: (j['bannerbg'] ?? '#8372F8').toString(),
      followersCount: (j['followers_count'] as num?)?.toInt() ?? 0,
      followingCount: (j['following_count'] as num?)?.toInt() ?? 0,
      artworksCount: (j['artworks_count'] as num?)?.toInt() ?? 0,
      isFollowing: j['is_following'] == true,
      isAiSlopMarked: j['is_ai_slop_marked'] == true,
      avatarPosition: _parseAvatarPosition(j['avatar_position']?.toString()),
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
    final authorFirst = (j['firstname'] ?? '').toString().trim();
    final authorLast = (j['lastname'] ?? '').toString().trim();
    final authorFull =
        [authorFirst, authorLast].where((s) => s.isNotEmpty).join(' ');

    if (authorId.isNotEmpty && authorUsername.isNotEmpty) {
      _upsertUser(
        KovaUser(
          id: authorId,
          displayName: authorFull.isNotEmpty ? authorFull : authorUsername,
          username: authorUsername,
          avatarUrl: _resolveImageUrl(j['avatar']?.toString()),
          isAiSlopMarked: j['author_is_ai_slop_marked'] == true,
        ),
        overwriteBanner: false,
      );
    }

    final rawTags = j['tags'];
    final tags = rawTags is List
        ? rawTags.map((e) => e.toString()).where((e) => e.isNotEmpty).toList()
        : <String>[];

    final isBookmarked = j['is_bookmarked'] == true || _savedIds.contains(id);
    if (j['is_bookmarked'] == true) {
      _savedIds.add(id);
    }

    final extLink = (j['external_link'] ?? '').toString();

    return KovaArtwork(
      id: id,
      title: (j['title'] ?? KovaL10n.t('untitled')).toString(),
      description: (j['description'] ?? '').toString(),
      aspectRatio: ratio,
      placeholderColor: const Color(0xFFE5DCFF),
      imageUrl: _resolveImageUrl(j['image_url']?.toString()),
      authorId: authorId,
      tags: tags,
      externalLink: extLink.isNotEmpty ? extLink : null,
      likesCount: (j['likes_count'] as num?)?.toInt() ?? 0,
      commentsCount: (j['comments_count'] as num?)?.toInt() ?? 0,
      isLiked: j['is_liked'] == true,
      isSaved: isBookmarked,
      allowComments: j['allow_comments'] ?? true,
      isAiSlopMarked: j['is_ai_slop_marked'] == true,
      authorIsAiSlopMarked: j['author_is_ai_slop_marked'] == true,
    );
  }

    void _upsertUser(KovaUser user, {bool overwriteBanner = true}) {
    if (user.id == currentUser.id) return;
    final idx = users.indexWhere((u) => u.id == user.id);
    if (idx >= 0) {
      final existing = users[idx];
      if (user.username.isNotEmpty) existing.username = user.username;
      if (user.displayName.isNotEmpty) existing.displayName = user.displayName;
      if (user.bio.isNotEmpty) existing.bio = user.bio;
      if (user.avatarUrl != null) existing.avatarUrl = user.avatarUrl;
      if (user.followersCount > 0 || existing.followersCount == 0) {
        existing.followersCount = user.followersCount;
      }
      if (user.followingCount > 0 || existing.followingCount == 0) {
        existing.followingCount = user.followingCount;
      }
      if (user.artworksCount > 0 || existing.artworksCount == 0) {
        existing.artworksCount = user.artworksCount;
      }
      if (overwriteBanner) {
        existing.bannerType = user.bannerType;
        existing.bannerBg = user.bannerBg;
        existing.avatarPosition = user.avatarPosition;
      }
      existing.isFollowing = user.isFollowing || existing.isFollowing;
      existing.isAiSlopMarked = existing.isAiSlopMarked || user.isAiSlopMarked;
    } else {
      users.add(user);
    }
  }


  Future<bool> reportArtworkRemote(String artworkId, String reason) async {
    final res = await _api.reportArtwork(
      artworkId: artworkId,
      reason: reason,
    );
    final marked = res['marked'] == true;
    if (marked) {
      final idx = artworks.indexWhere((a) => a.id == artworkId);
      if (idx >= 0) {
        final art = artworks[idx];
        final authorId = art.authorId;
        artworks[idx] = KovaArtwork(
          id: art.id,
          title: art.title,
          description: art.description,
          aspectRatio: art.aspectRatio,
          placeholderColor: art.placeholderColor,
          imageUrl: art.imageUrl,
          imageBytes: art.imageBytes,
          authorId: art.authorId,
          tags: art.tags,
          externalLink: art.externalLink,
          likesCount: art.likesCount,
          commentsCount: art.commentsCount,
          isLiked: art.isLiked,
          isSaved: art.isSaved,
          allowComments: art.allowComments,
          comments: art.comments,
          isAiSlopMarked: true,
          authorIsAiSlopMarked: true,
        );
        final uIdx = users.indexWhere((u) => u.id == authorId);
        if (uIdx >= 0) {
          users[uIdx].isAiSlopMarked = true;
        }
        if (currentUser.id == authorId) {
          currentUser.isAiSlopMarked = true;
        }
        notifyListeners();
      }
    }
    return marked;
  }


  Future<bool> tryRestoreSession() async {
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

  Future<void> _saveSession(
    String token,
    String userId,
    String emailInput,
  ) async {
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

  Future<void> register(
    String username,
    String emailInput,
    String password,
  ) async {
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
    notifications.clear();
    _followersCache.clear();
    _followingCache.clear();
    notifyListeners();
  }

  Future<void> refreshAll() async {
    await fetchMe();
    await Future.wait([
      fetchBookmarks(),
      fetchArtworks(),
      fetchUserArtworks(currentUser.id),
    ]);
  }

  void _applyMeJson(Map<String, dynamic> data) {
    final parsed = _userFromJson(data);
    currentUser = parsed;
    isPrivateAccount = data['isprivate'] == true;
    avatarPosition = _parseAvatarPosition(data['avatar_position']?.toString());
    notifyLikes = data['notify_likes'] ?? true;
    notifyFollows = data['notify_follows'] ?? true;
    notifyComments = data['notify_comments'] ?? true;
    hideNsfw = data['hide_nsfw'] ?? true;
    allowCommentsByDefault = data['allow_comments_default'] ?? true;
    showInSearch = data['show_in_search'] ?? true;
    allowMessagesFromStrangers = data['allow_mentions'] ?? true;
    final prevTheme = themeModeIndex;
    final prevLang = language;
    switch ((data['theme_mode'] ?? 'light').toString()) {
      case 'dark':
        themeModeIndex = 1;
        break;
      case 'system':
        themeModeIndex = 2;
        break;
      default:
        themeModeIndex = 0;
    }
    final lang = (data['language'] ?? 'en').toString();
    language = (lang == 'ru') ? 'ru' : 'en';
    if (prevTheme != themeModeIndex || prevLang != language) {
      appPrefsVersion.value++;
    }
  }

  Future<void> fetchMe() async {
    if (!_api.hasToken) return;
    final data = await _api.getMe();
    _applyMeJson(data);
    notifyListeners();
  }

  static const int _feedPageSize = 14;

  Future<void> fetchArtworks() async {
    isLoadingFeed = true;
    hasMoreFeed = true;
    notifyListeners();
    try {
      final list = await _api.getArtworks(limit: _feedPageSize, offset: 0);
      artworks
        ..clear()
        ..addAll(list.map((j) => _artworkFromJson(j)));
      hasMoreFeed = list.length >= _feedPageSize;
    } finally {
      isLoadingFeed = false;
      notifyListeners();
    }
  }

  Future<void> fetchMoreArtworks() async {
    if (isLoadingFeed || isLoadingMoreFeed || !hasMoreFeed) return;
    isLoadingMoreFeed = true;
    notifyListeners();
    try {
      final list = await _api.getArtworks(
        limit: _feedPageSize,
        offset: artworks.length,
      );
      for (final j in list) {
        final mapped = _artworkFromJson(j);
        if (!artworks.any((a) => a.id == mapped.id)) {
          artworks.add(mapped);
        }
      }
      hasMoreFeed = list.length >= _feedPageSize;
    } finally {
      isLoadingMoreFeed = false;
      notifyListeners();
    }
  }

  Future<void> fetchUserArtworks(String userId) async {
    final list = await _api.getUserArtworks(userId);
    _mergeUserArtworks(userId, list);
    notifyListeners();
  }

  Future<KovaArtwork?> fetchArtworkByIdRemote(String artworkId) async {
    final j = await _api.getArtworkById(artworkId);
    final mapped = _artworkFromJson(j);
    final idx = artworks.indexWhere((a) => a.id == mapped.id);
    if (idx >= 0) {
      artworks[idx] = mapped;
    } else {
      artworks.insert(0, mapped);
    }
    notifyListeners();
    return mapped;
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
    if (userId == currentUser.id || userId == 'me') {
      await fetchMe();
      await fetchUserArtworks(currentUser.id);
      return;
    }
    final data = await _api.getUserProfile(userId);
    final user = _userFromJson(data);
    final idx = users.indexWhere((u) => u.id == user.id);
    if (idx >= 0) {
      users[idx] = user;
    } else {
      users.add(user);
    }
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
      } else {
        artworks[idx] = art;
      }
    }
  }

  Future<List<KovaArtwork>> searchArtworksRemote(String query) async {
    final q = query.trim();
    if (q.isEmpty) return artworks;
    final list = await _api.searchArtworks(q);
    final mapped = list.map((j) => _artworkFromJson(j)).toList();
    for (final art in mapped) {
      if (!artworks.any((a) => a.id == art.id)) {
        artworks.add(art);
      }
    }
    return mapped;
  }

  Future<List<KovaUser>> searchUsersRemote(String query) async {
    final list = await _api.searchUsers(query.trim());
    final mapped = list.map((j) => _userFromJson(j)).toList();
    for (final u in mapped) {
      _upsertUser(u);
    }
    return mapped;
  }

  Future<void> fetchFollowList(String userId) async {
    final targetId = userId == 'me' ? currentUser.id : userId;
    final results = await Future.wait([
      _api.getFollowers(targetId),
      _api.getFollowing(targetId),
    ]);
    final followers = results[0].map((j) => _userFromJson(j)).toList();
    final following = results[1].map((j) => _userFromJson(j)).toList();
    _followersCache[targetId] = followers;
    _followingCache[targetId] = following;
    for (final u in [...followers, ...following]) {
      _upsertUser(u);
    }
    notifyListeners();
  }

  KovaUser getUserById(String id) {
    if (id == currentUser.id || id == 'me') return currentUser;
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

  List<KovaArtwork> artworksByAuthor(String userId) {
    final targetId = userId == 'me' ? currentUser.id : userId;
    return artworks.where((a) => a.authorId == targetId).toList();
  }

  List<KovaUser> followersOf(String userId) {
    final targetId = userId == 'me' ? currentUser.id : userId;
    return _followersCache[targetId] ?? [];
  }

  List<KovaUser> followingOf(String userId) {
    final targetId = userId == 'me' ? currentUser.id : userId;
    return _followingCache[targetId] ?? [];
  }

  Future<void> toggleLike(String artworkId) async {
    final art = artworks.firstWhere((a) => a.id == artworkId);
    final prevLiked = art.isLiked;
    final prevCount = art.likesCount;

    art.isLiked = !prevLiked;
    art.likesCount += art.isLiked ? 1 : -1;
    if (art.likesCount < 0) art.likesCount = 0;
    notifyListeners();

    try {
      final res = await _api.toggleLike(artworkId);
      art.isLiked = res['liked'] == true;
      art.likesCount = (res['likes_count'] as num?)?.toInt() ?? art.likesCount;
      notifyListeners();
    } catch (_) {
      art.isLiked = prevLiked;
      art.likesCount = prevCount;
      notifyListeners();
      rethrow;
    }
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
    if (user.followersCount < 0) user.followersCount = 0;
    currentUser.followingCount += user.isFollowing ? 1 : -1;
    if (currentUser.followingCount < 0) currentUser.followingCount = 0;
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

  Future<void> fetchComments(String artworkId) async {
    final art = artworks.firstWhere((a) => a.id == artworkId);
    final list = await _api.getComments(artworkId);
    art.comments
      ..clear()
      ..addAll(list.map((c) {
        final fn = (c['firstname'] ?? '').toString().trim();
        final ln = (c['lastname'] ?? '').toString().trim();
        final uname = (c['username'] ?? '').toString();
        final full = [fn, ln].where((s) => s.isNotEmpty).join(' ');
        return KovaComment(
          id: (c['id'] ?? '').toString(),
          authorId: (c['user_id'] ?? '').toString(),
          authorName: full.isNotEmpty ? full : uname,
          authorUsername: uname,
          authorAvatarUrl: _resolveImageUrl(c['avatar']?.toString()),
          text: (c['text'] ?? '').toString(),
          timeAgo: _formatTimeAgo(c['created_at']?.toString()),
        );
      }));
    art.commentsCount = art.comments.length;
    notifyListeners();
  }

  Future<void> addCommentRemote(String artworkId, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final art = artworks.firstWhere((a) => a.id == artworkId);
    if (!art.allowComments) return;

    final c = await _api.addComment(artworkId, trimmed);
    final fn = (c['firstname'] ?? '').toString().trim();
    final ln = (c['lastname'] ?? '').toString().trim();
    final uname = (c['username'] ?? currentUser.username).toString();
    final full = [fn, ln].where((s) => s.isNotEmpty).join(' ');

    art.comments.insert(
      0,
      KovaComment(
        id: (c['id'] ?? '').toString(),
        authorId: (c['user_id'] ?? currentUser.id).toString(),
        authorName: full.isNotEmpty ? full : uname,
        authorUsername: uname,
        authorAvatarUrl: _resolveImageUrl(c['avatar']?.toString()),
        text: (c['text'] ?? trimmed).toString(),
        timeAgo: KovaL10n.t('time_just_now'),
      ),
    );
    art.commentsCount = art.comments.length;
    notifyListeners();
  }

  Future<void> setAvatarPositionRemote(ProfileAvatarPosition pos) async {
    final prev = avatarPosition;
    avatarPosition = pos;
    notifyListeners();
    try {
      final updated = await _api.updateMe(
        avatarPosition: _avatarPositionToString(pos),
      );
      _applyMeJson(updated);
      notifyListeners();
    } catch (_) {
      avatarPosition = prev;
      notifyListeners();
      rethrow;
    }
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
    final cleanUsername = username.trim().replaceAll('@', '');

    if (clearAvatar) {
      await _api.deleteAvatar();
      currentUser.avatarBytes = null;
      currentUser.avatarUrl = null;
    } else if (avatarBytes != null) {
      final avatarUrl = await _api.uploadAvatar(avatarBytes);
      currentUser.avatarUrl = _resolveImageUrl(avatarUrl);
      currentUser.avatarBytes = null;
    }

    if (bannerType == 'image' && bannerBytes != null && !clearBannerBytes) {
      final res = await _api.uploadBannerImage(bannerBytes);
      currentUser.bannerType = 'image';
      currentUser.bannerBg =
          _resolveImageUrl(res['bannerbg']?.toString()) ?? bannerBg;
      currentUser.bannerBytes = null;
    } else if (bannerType == 'color') {
      final res = await _api.updateBannerColor(bannerBg);
      currentUser.bannerType = 'color';
      currentUser.bannerBg = (res['bannerbg'] ?? bannerBg).toString();
      currentUser.bannerBytes = null;
    }

    final updated = await _api.updateMe(
      username: cleanUsername,
      firstName: firstName,
      lastName: lastName,
      bio: bio.trim(),
    );
    _applyMeJson(updated);
    notifyListeners();
  }

  Future<void> updateEmailRemote(String newEmail, String password) async {
    await _api.updateEmail(email: newEmail.trim(), password: password);
    email = newEmail.trim().toLowerCase();
    await _secureStorage.write(key: _emailKey, value: email);
    notifyListeners();
  }

  Future<void> updatePasswordRemote(
    String currentPassword,
    String newPassword,
  ) async {
    await _api.updatePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<void> deleteAccountRemote() async {
    await _api.deleteMe();
    await logout();
  }

  Future<void> publishArtworkRemote(PublishArtworkPayload payload) async {
    final title = (payload.title?.trim().isNotEmpty ?? false)
        ? payload.title!.trim()
        : KovaL10n.t('untitled');
    final created = await _api.publishArtwork(
      title: title,
      description: payload.description,
      externalLink: payload.link,
      tags: payload.tags,
      allowComments: payload.allowComments,
      groupId: payload.groupId,
      imageBytes: payload.imageBytes,
    );
    created['author_id'] = currentUser.id;
    created['username'] = currentUser.username;
    created['firstname'] = currentUser.displayName;
    created['avatar'] = currentUser.avatarUrl ?? '';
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
    if (privateAccount != null) isPrivateAccount = privateAccount;
    if (commentsDefault != null) allowCommentsByDefault = commentsDefault;
    if (inSearch != null) showInSearch = inSearch;
    if (messagesFromStrangers != null) {
      allowMessagesFromStrangers = messagesFromStrangers;
    }
    notifyListeners();

    final updated = await _api.updateMe(
      isPrivate: privateAccount,
      allowCommentsDefault: commentsDefault,
      showInSearch: inSearch,
      allowMentions: messagesFromStrangers,
    );
    _applyMeJson(updated);
    notifyListeners();
  }

  Future<void> updateSettingsRemote({
    bool? likes,
    bool? follows,
    bool? comments,
    bool? nsfw,
    int? themeIndex,
    String? lang,
  }) async {
    if (likes != null) notifyLikes = likes;
    if (follows != null) notifyFollows = follows;
    if (comments != null) notifyComments = comments;
    if (nsfw != null) hideNsfw = nsfw;
    if (themeIndex != null) themeModeIndex = themeIndex;
    if (lang != null) language = lang;
    if (themeIndex != null || lang != null) {
      appPrefsVersion.value++;
    }
    notifyListeners();

    String? modeStr;
    if (themeIndex != null) {
      modeStr = themeIndex == 1 ? 'dark' : (themeIndex == 2 ? 'system' : 'light');
    }

    final updated = await _api.updateMe(
      notifyLikes: likes,
      notifyFollows: follows,
      notifyComments: comments,
      hideNsfw: nsfw,
      themeMode: modeStr,
      language: lang,
    );
    _applyMeJson(updated);
    notifyListeners();
  }

  Future<void> forgotPasswordRemote(String emailInput) async {
    await _api.forgotPassword(emailInput.trim());
  }

  Future<void> resetPasswordRemote({
    required String emailInput,
    required String code,
    required String newPassword,
  }) async {
    await _api.resetPassword(
      email: emailInput.trim(),
      code: code.trim(),
      newPassword: newPassword,
    );
  }

  Future<void> fetchNotifications() async {
    if (!_api.hasToken) return;
    isLoadingNotifications = true;
    notifyListeners();
    try {
      final list = await _api.getNotifications();
      notifications
        ..clear()
        ..addAll(list.map((n) {
          final fn = (n['firstname'] ?? '').toString().trim();
          final ln = (n['lastname'] ?? '').toString().trim();
          final uname = (n['username'] ?? '').toString();
          final full = [fn, ln].where((s) => s.isNotEmpty).join(' ');
          return KovaNotificationItem(
            id: (n['id'] ?? '').toString(),
            type: (n['type'] ?? 'like').toString(),
            actorId: (n['actor_id'] ?? '').toString(),
            username: uname,
            displayName: full.isNotEmpty ? full : uname,
            avatarUrl: _resolveImageUrl(n['avatar']?.toString()),
            artworkId: (n['artwork_id'] ?? '').toString(),
            artworkTitle: (n['artwork_title'] ?? '').toString(),
            artworkUrl: _resolveImageUrl(n['artwork_url']?.toString()),
            text: (n['text'] ?? '').toString(),
            timeAgo: _formatTimeAgo(n['created_at']?.toString()),
            isUnread: n['is_read'] != true,
          );
        }));
    } finally {
      isLoadingNotifications = false;
      notifyListeners();
    }
  }

  Future<void> markAllNotificationsRead() async {
    for (final n in notifications) {
      n.isUnread = false;
    }
    notifyListeners();
    try {
      await _api.markAllNotificationsRead();
    } catch (_) {}
  }

  Future<void> markNotificationRead(String id) async {
    final idx = notifications.indexWhere((n) => n.id == id);
    if (idx >= 0) {
      notifications[idx].isUnread = false;
      notifyListeners();
    }
    try {
      await _api.markNotificationRead(id);
    } catch (_) {}
  }

  KovaGroup _groupFromJson(Map<String, dynamic> j) {
    return KovaGroup(
      id: (j['id'] ?? '').toString(),
      name: (j['name'] ?? '').toString(),
      avatarUrl: _resolveImageUrl(j['avatar_url']?.toString()),
      description: j['description']?.toString(),
      styleTag: (j['style_tag'] ?? '').toString(),
      skillLevel: (j['skill_level'] ?? 'beginner').toString(),
      creatorId: (j['creator_id'] ?? '').toString(),
      memberCount: (j['member_count'] as num?)?.toInt() ?? 0,
      isMember: j['is_member'] == true,
    );
  }

  KovaGroupMessage _groupMessageFromJson(Map<String, dynamic> j) {
    final first = (j['firstname'] ?? '').toString().trim();
    final last = (j['lastname'] ?? '').toString().trim();
    final uname = (j['username'] ?? '').toString();
    final full = [first, last].where((s) => s.isNotEmpty).join(' ');
    return KovaGroupMessage(
      id: (j['id'] ?? '').toString(),
      groupId: (j['group_id'] ?? '').toString(),
      userId: (j['user_id'] ?? '').toString(),
      authorName: full.isNotEmpty ? full : uname,
      authorUsername: uname,
      authorAvatarUrl: _resolveImageUrl(j['avatar']?.toString()),
      text: (j['content'] ?? '').toString(),
      timeAgo: _formatTimeAgo(j['created_at']?.toString()),
    );
  }

  Future<void> fetchGroups({String? styleTag, String? skillLevel}) async {
    isLoadingGroups = true;
    notifyListeners();
    try {
      final list = await _api.getGroups(
        styleTag: styleTag,
        skillLevel: skillLevel,
      );
      groups
        ..clear()
        ..addAll(list.map(_groupFromJson));
    } finally {
      isLoadingGroups = false;
      notifyListeners();
    }
  }

  Future<KovaGroup> createGroupRemote({
    required String name,
    required String styleTag,
    required String skillLevel,
    String? description,
    Uint8List? avatarBytes,
  }) async {
    final created = await _api.createGroup(
      name: name,
      styleTag: styleTag,
      skillLevel: skillLevel,
      description: description,
      avatarBytes: avatarBytes,
    );
    final mapped = _groupFromJson(created);
    groups.insert(0, mapped);
    notifyListeners();
    return mapped;
  }

  Future<KovaGroup> fetchGroupDetail(String groupId) async {
    final data = await _api.getGroupDetail(groupId);
    final mapped = _groupFromJson(data);
    final idx = groups.indexWhere((g) => g.id == mapped.id);
    if (idx >= 0) {
      groups[idx] = mapped;
    } else {
      groups.add(mapped);
    }
    notifyListeners();
    return mapped;
  }

  Future<KovaGroup> toggleJoinGroup(String groupId) async {
    final idx = groups.indexWhere((g) => g.id == groupId);
    final wasMember = idx >= 0 ? groups[idx].isMember : false;
    final res = wasMember
        ? await _api.leaveGroup(groupId)
        : await _api.joinGroup(groupId);
    if (idx >= 0) {
      groups[idx].isMember = res['is_member'] == true;
      groups[idx].memberCount =
          (res['member_count'] as num?)?.toInt() ?? groups[idx].memberCount;
      notifyListeners();
      return groups[idx];
    }
    return fetchGroupDetail(groupId);
  }

  Future<List<KovaArtwork>> fetchGroupArtworks(String groupId) async {
    final list = await _api.getGroupArtworks(groupId);
    final mapped = list.map(_artworkFromJson).toList();
    for (final art in mapped) {
      final idx = artworks.indexWhere((a) => a.id == art.id);
      if (idx >= 0) {
        artworks[idx] = art;
      } else {
        artworks.add(art);
      }
    }
    notifyListeners();
    return mapped;
  }

  Future<List<KovaGroupMessage>> fetchGroupMessages(String groupId) async {
    final list = await _api.getGroupMessages(groupId);
    return list.map(_groupMessageFromJson).toList();
  }

  Future<KovaGroupMessage> sendGroupMessageRemote(
    String groupId,
    String content,
  ) async {
    final created = await _api.sendGroupMessage(groupId, content);
    return _groupMessageFromJson(created);
  }
}
