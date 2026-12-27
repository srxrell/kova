import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/ui/screens/artwork_detail_screen.dart';
import 'package:kova_app/ui/screens/profile_view.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';

enum NotificationType { like, follow, save, comment }

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Временные данные для вёрстки (потом заменишь на ответ с бэкенда)
  final List<_MockNotification> _items = [
    _MockNotification(
      id: '1',
      type: NotificationType.follow,
      username: 'artem_dev',
      text: 'подписался на вас',
      timeAgo: '2 мин назад',
      isUnread: true,
    ),
    _MockNotification(
      id: '2',
      type: NotificationType.like,
      username: 'mira.draws',
      text: 'оценила ваш арт «Neon Sketch»',
      timeAgo: '18 мин назад',
      isUnread: true,
      hasPreview: true,
    ),
    _MockNotification(
      id: '3',
      type: NotificationType.save,
      username: 'kairat_3d',
      text: 'сохранил ваш арт в коллекцию',
      timeAgo: '1 ч назад',
      isUnread: false,
      hasPreview: true,
    ),
    _MockNotification(
      id: '4',
      type: NotificationType.comment,
      username: 'lina_art',
      text: 'оставила комментарий: «Очень чистая композиция!»',
      timeAgo: '3 ч назад',
      isUnread: false,
      hasPreview: true,
    ),
  ];

  bool get _hasUnread => _items.any((n) => n.isUnread);

  void _markAllRead() {
    setState(() {
      for (final item in _items) {
        item.isUnread = false;
      }
    });
  }

  void _openNotification(_MockNotification item) {
    setState(() => item.isUnread = false);
    if (item.type == NotificationType.follow) {
      final user = MockStore.instance.getUserByUsername(item.username);
      Navigator.of(context).push(
        kovaRoute(ProfileView(userId: user.id, isOwnProfile: false)),
      );
    } else {
      final art = MockStore.instance.artworks.first;
      Navigator.of(context).push(
        kovaRoute(ArtworkDetailScreen(artworkId: art.id)),
      );
    }
  }

  Future<void> _refresh() async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    final newItems = _items.where((n) => n.isUnread).toList();
    final earlierItems = _items.where((n) => !n.isUnread).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                // Шапка: назад + УВЕДОМЛЕНИЯ + прочитать все
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Row(
                    children: [
                      _CircleIconButton(
                        icon: Iconsax.arrow_left_2_copy,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'УВЕДОМЛЕНИЯ',
                        style: GoogleFonts.geologica(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: Colors.black,
                        ),
                      ),
                      const Spacer(),
                      if (_hasUnread)
                        _CircleIconButton(
                          icon: Iconsax.tick_circle_copy,
                          onTap: _markAllRead,
                        ),
                    ],
                  ),
                ),

                // Список уведомлений
                Expanded(
                  child: _items.isEmpty
                      ? _EmptyNotificationsState()
                      : RefreshIndicator(
                    color: const Color(0xFF7B61FF),
                    onRefresh: _refresh,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                      children: [
                        if (newItems.isNotEmpty) ...[
                          _SectionTitle(title: 'Новые'),
                          const SizedBox(height: 8),
                          ...newItems.map(
                                (item) => _NotificationTile(
                              item: item,
                              onTap: () => _openNotification(item),
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
                        if (earlierItems.isNotEmpty) ...[
                          _SectionTitle(title: 'Ранее'),
                          const SizedBox(height: 8),
                          ...earlierItems.map(
                                (item) => _NotificationTile(
                              item: item,
                              onTap: () => _openNotification(item),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: GoogleFonts.geologica(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: Colors.black,
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final _MockNotification item;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.item,
    required this.onTap,
  });

  IconData _badgeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.like:
        return Iconsax.heart;
      case NotificationType.follow:
        return Iconsax.user_add;
      case NotificationType.save:
        return Iconsax.bookmark_2;
      case NotificationType.comment:
        return Iconsax.message;
    }
  }

  Color _badgeColor(NotificationType type) {
    switch (type) {
      case NotificationType.like:
        return const Color(0xFFFF4D6D);
      case NotificationType.follow:
        return const Color(0xFF7B61FF);
      case NotificationType.save:
        return const Color(0xFF1A1625);
      case NotificationType.comment:
        return const Color(0xFF3B82F6);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: item.isUnread
            ? const Color(0xFFF6F4FF)
            : const Color(0xFFF5F5F7),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Аватар + маленький бейдж типа уведомления
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const CircleAvatar(
                      radius: 23,
                      backgroundColor: Color(0xFFE0E0E5),
                      child: Icon(
                        Iconsax.user_copy,
                        size: 20,
                        color: Color(0xFF6E6E73),
                      ),
                    ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: _badgeColor(item.type),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Icon(
                          _badgeIcon(item.type),
                          size: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),

                // Текст уведомления + время
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: GoogleFonts.geologica(
                            fontSize: 13.5,
                            color: Colors.black,
                            height: 1.3,
                          ),
                          children: [
                            TextSpan(
                              text: '${item.username} ',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(
                              text: item.text,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF3A3A3C),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.timeAgo,
                        style: GoogleFonts.geologica(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF8E8E93),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                // Превью арта или кнопка "В ответ" для подписки
                if (item.hasPreview)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 44,
                      height: 44,
                      color: const Color(0xFFDCDCDF),
                    ),
                  )
                else if (item.type == NotificationType.follow)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'В ответ',
                      style: GoogleFonts.geologica(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),

                // Точка непрочитанного
                if (item.isUnread) ...[
                  const SizedBox(width: 8),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Color(0xFF7B61FF),
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyNotificationsState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFF4F1FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Iconsax.notification_bing_copy,
                size: 28,
                color: Color(0xFF7B61FF),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Нет уведомлений',
              style: GoogleFonts.geologica(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Здесь появятся лайки, сохранения и новые подписчики',
              textAlign: TextAlign.center,
              style: GoogleFonts.geologica(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF8E8E93),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF5F5F7),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 20, color: Colors.black87),
        ),
      ),
    );
  }
}

class _MockNotification {
  final String id;
  final NotificationType type;
  final String username;
  final String text;
  final String timeAgo;
  final bool hasPreview;
  bool isUnread;

  _MockNotification({
    required this.id,
    required this.type,
    required this.username,
    required this.text,
    required this.timeAgo,
    this.hasPreview = false,
    this.isUnread = false,
  });
}
