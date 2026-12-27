import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/artwork_detail_screen.dart';
import 'package:kova_app/ui/screens/profile_view.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    MockStore.instance.fetchNotifications().catchError((_) {});
  }

  Future<void> _refresh() async {
    await MockStore.instance.fetchNotifications();
  }

  void _openNotification(KovaNotificationItem item) {
    MockStore.instance.markNotificationRead(item.id);
    if (item.type == 'follow' || item.artworkId.isEmpty) {
      Navigator.of(context).push(
        kovaRoute(ProfileView(userId: item.actorId, isOwnProfile: false)),
      );
    } else {
      Navigator.of(context).push(
        kovaRoute(ArtworkDetailScreen(artworkId: item.artworkId)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return ListenableBuilder(
      listenable: MockStore.instance,
      builder: (context, _) {
        final store = MockStore.instance;
        final items = store.notifications;
        final hasUnread = items.any((n) => n.isUnread);
        final newItems = items.where((n) => n.isUnread).toList();
        final earlierItems = items.where((n) => !n.isUnread).toList();

        return Scaffold(
          backgroundColor: c.bg,
          body: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                      child: Row(
                        children: [
                          KovaCircleIconButton(
                            icon: Iconsax.arrow_left_2_copy,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            context.tr('notifications_title'),
                            style: GoogleFonts.geologica(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                              color: c.text,
                            ),
                          ),
                          const Spacer(),
                          if (hasUnread)
                            KovaCircleIconButton(
                              icon: Iconsax.tick_circle_copy,
                              onTap: () => store.markAllNotificationsRead(),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: store.isLoadingNotifications && items.isEmpty
                          ? Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: c.accent,
                              ),
                            )
                          : items.isEmpty
                              ? _EmptyNotificationsState()
                              : RefreshIndicator(
                                  color: c.accent,
                                  onRefresh: _refresh,
                                  child: ListView(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      6,
                                      16,
                                      24,
                                    ),
                                    children: [
                                      if (newItems.isNotEmpty) ...[
                                        _SectionTitle(
                                          title: context.tr('notif_new'),
                                        ),
                                        const SizedBox(height: 8),
                                        ...newItems.map(
                                          (item) => _NotificationTile(
                                            item: item,
                                            onTap: () =>
                                                _openNotification(item),
                                          ),
                                        ),
                                        const SizedBox(height: 18),
                                      ],
                                      if (earlierItems.isNotEmpty) ...[
                                        _SectionTitle(
                                          title: context.tr('notif_earlier'),
                                        ),
                                        const SizedBox(height: 8),
                                        ...earlierItems.map(
                                          (item) => _NotificationTile(
                                            item: item,
                                            onTap: () =>
                                                _openNotification(item),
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
      },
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
        color: context.kova.text,
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final KovaNotificationItem item;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.item,
    required this.onTap,
  });

  IconData _badgeIcon(String type) {
    switch (type) {
      case 'like':
        return Iconsax.heart;
      case 'follow':
        return Iconsax.user_add;
      case 'save':
        return Iconsax.bookmark_2;
      case 'comment':
        return Iconsax.message;
      default:
        return Iconsax.notification;
    }
  }

  Color _badgeColor(String type) {
    switch (type) {
      case 'like':
        return const Color(0xFFFF4D6D);
      case 'follow':
        return const Color(0xFF7B61FF);
      case 'save':
        return const Color(0xFF1A1625);
      case 'comment':
        return const Color(0xFF3B82F6);
      default:
        return const Color(0xFF7B61FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    final actor = KovaUser(
      id: item.actorId,
      displayName: item.displayName,
      username: item.username,
      avatarUrl: item.avatarUrl,
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: item.isUnread ? c.accentSoft : c.surface,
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
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    KovaUserAvatar(user: actor, radius: 23),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: _badgeColor(item.type),
                          shape: BoxShape.circle,
                          border: Border.all(color: c.bg, width: 2),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: GoogleFonts.geologica(
                            fontSize: 13.5,
                            color: c.text,
                            height: 1.35,
                          ),
                          children: [
                            TextSpan(
                              text: '@${item.username} ',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(
                              text: item.text,
                              style: const TextStyle(
                                fontWeight: FontWeight.w400,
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
                          fontWeight: FontWeight.w500,
                          color: c.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (item.artworkUrl != null && item.artworkUrl!.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      item.artworkUrl!,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  ),
                ],
                if (item.isUnread) ...[
                  const SizedBox(width: 10),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: c.accent,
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
    final c = context.kova;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: c.accentSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.notification_bing_copy,
                size: 28,
                color: c.accent,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('notif_empty_title'),
              style: GoogleFonts.geologica(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: c.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.tr('notif_empty_sub'),
              textAlign: TextAlign.center,
              style: GoogleFonts.geologica(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: c.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
