import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/artwork_detail_screen.dart';
import 'package:kova_app/ui/screens/follow_list_screen.dart';
import 'package:kova_app/ui/screens/notifications.dart';
import 'package:kova_app/ui/screens/settings.dart';
import 'package:kova_app/ui/screens/settings_subscreens.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';

class ProfileView extends StatefulWidget {
  final String userId;
  final bool isOwnProfile;

  const ProfileView({
    super.key,
    this.userId = 'me',
    this.isOwnProfile = true,
  });

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    MockStore.instance.fetchUserProfile(widget.userId).catchError((_) {});
  }

  Future<void> _refresh() async {
    await MockStore.instance.fetchUserProfile(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return ListenableBuilder(
      listenable: MockStore.instance,
      builder: (context, _) {
        final store = MockStore.instance;
        final user = widget.isOwnProfile
            ? store.currentUser
            : store.getUserById(widget.userId);
        final artworks = store.artworksByAuthor(user.id);
        final pos = widget.isOwnProfile
            ? store.avatarPosition
            : ProfileAvatarPosition.right;

        final isTop = pos == ProfileAvatarPosition.top;
        final isLeft = pos == ProfileAvatarPosition.left;

        final avatar = Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: c.bg,
            shape: BoxShape.circle,
          ),
          child: KovaUserAvatar(user: user, radius: 34),
        );

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: c.bg,
          endDrawer: widget.isOwnProfile
              ? Padding(
                  padding: const EdgeInsets.all(10),
                  child: Drawer(
                    backgroundColor: c.surface,
                    child: SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(
                              top: 20,
                              left: 18,
                              bottom: 8,
                            ),
                            child: Text(
                              context.tr('options'),
                              style: GoogleFonts.geologica(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: c.text,
                              ),
                            ),
                          ),
                          Expanded(
                            child: ListView(
                              children: [
                                ListTile(
                                  title: Text(
                                    context.tr('settings'),
                                    style: GoogleFonts.geologica(
                                      fontWeight: FontWeight.w600,
                                      color: c.text,
                                    ),
                                  ),
                                  trailing: Icon(Iconsax.setting, color: c.text),
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    Navigator.of(context).push(
                                      kovaRoute(const SettingsScreen()),
                                    );
                                  },
                                ),
                                ListTile(
                                  title: Text(
                                    context.tr('policy'),
                                    style: GoogleFonts.geologica(
                                      fontWeight: FontWeight.w600,
                                      color: c.text,
                                    ),
                                  ),
                                  trailing: Icon(Iconsax.security, color: c.text),
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    Navigator.of(context).push(
                                      kovaRoute(const PolicyScreen()),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : null,
          body: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: RefreshIndicator(
                  color: c.accent,
                  onRefresh: _refresh,
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                          child: widget.isOwnProfile
                              ? Row(
                                  children: [
                                    Text(
                                      context.tr('profile_title'),
                                      style: GoogleFonts.geologica(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.5,
                                        color: c.text,
                                      ),
                                    ),
                                    const Spacer(),
                                    KovaCircleIconButton(
                                      icon: Iconsax.notification_bing_copy,
                                      onTap: () {
                                        Navigator.of(context).push(
                                          kovaRoute(
                                            const NotificationsScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    KovaCircleIconButton(
                                      icon: Iconsax.textalign_right_copy,
                                      onTap: () {
                                        _scaffoldKey.currentState
                                            ?.openEndDrawer();
                                      },
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    KovaCircleIconButton(
                                      icon: Iconsax.arrow_left_2_copy,
                                      onTap: () => Navigator.of(context).pop(),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              '@${user.username}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.geologica(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w800,
                                                color: c.text,
                                              ),
                                            ),
                                          ),
                                          if (user.isAiSlopMarked) ...[
                                            const SizedBox(width: 8),
                                            const _AiSlopBadge(),
                                          ],
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: user.isFollowing
                                            ? c.surface
                                            : c.primaryBtnBg,
                                        foregroundColor: user.isFollowing
                                            ? c.text
                                            : c.primaryBtnFg,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 11,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      onPressed: () =>
                                          store.toggleFollow(user.id),
                                      child: Text(
                                        user.isFollowing
                                            ? context.tr('following_btn')
                                            : context.tr('follow'),
                                        style: GoogleFonts.geologica(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            isTop ? 36 : 0,
                            16,
                            isTop ? 0 : 28,
                          ),
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                curve: Curves.easeOutCubic,
                                width: double.infinity,
                                height: isTop ? 152 : 126,
                                padding: EdgeInsets.fromLTRB(
                                  isLeft ? 98 : 18,
                                  isTop ? 52 : 22,
                                  isTop ? 18 : (isLeft ? 18 : 98),
                                  18,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: user.bannerType == 'color'
                                      ? parseHexColor(user.bannerBg)
                                      : const Color(0xFF8372F8),
                                  image: user.bannerType == 'image' &&
                                          user.bannerBytes != null
                                      ? DecorationImage(
                                          image: MemoryImage(user.bannerBytes!),
                                          fit: BoxFit.cover,
                                        )
                                      : (user.bannerType == 'image' &&
                                              user.bannerBg.startsWith('http')
                                          ? DecorationImage(
                                              image:
                                                  NetworkImage(user.bannerBg),
                                              fit: BoxFit.cover,
                                            )
                                          : null),
                                ),
                                child: Column(
                                  crossAxisAlignment: isTop
                                      ? CrossAxisAlignment.center
                                      : (isLeft
                                          ? CrossAxisAlignment.end
                                          : CrossAxisAlignment.start),
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment: isTop
                                          ? MainAxisAlignment.center
                                          : (isLeft
                                              ? MainAxisAlignment.end
                                              : MainAxisAlignment.start),
                                      children: [
                                        Flexible(
                                          child: Text(
                                            user.displayName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: isTop
                                                ? TextAlign.center
                                                : (isLeft ? TextAlign.right : TextAlign.left),
                                            style: GoogleFonts.geologica(
                                              fontSize: 22,
                                              fontWeight: FontWeight.w800,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        if (user.isAiSlopMarked) ...[
                                          const SizedBox(width: 8),
                                          const _AiSlopBadge(),
                                        ],
                                      ],
                                    ),

                                    Row(
                                      mainAxisAlignment: isTop
                                          ? MainAxisAlignment.center
                                          : (isLeft
                                              ? MainAxisAlignment.end
                                              : MainAxisAlignment.start),
                                      children: [
                                        _StatItem(
                                          count: user.followersCount,
                                          label: context.tr('followers'),
                                          centered: isTop,
                                          onTap: () {
                                            Navigator.of(context).push(
                                              kovaRoute(
                                                FollowListScreen(
                                                  userId: user.id,
                                                  initialTab: 0,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 18),
                                        _StatItem(
                                          count: user.followingCount,
                                          label: context.tr('following'),
                                          centered: isTop,
                                          onTap: () {
                                            Navigator.of(context).push(
                                              kovaRoute(
                                                FollowListScreen(
                                                  userId: user.id,
                                                  initialTab: 1,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                        const SizedBox(width: 18),
                                        _StatItem(
                                          count: artworks.length,
                                          label: context.tr('posts'),
                                          centered: isTop,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              AnimatedPositioned(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutCubic,
                                top: isTop ? -36 : null,
                                bottom: isTop ? null : -28,
                                left: isLeft ? 10 : (isTop ? 0 : null),
                                right: isLeft ? null : (isTop ? 0 : 10),
                                child: isTop ? Center(child: avatar) : avatar,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (user.bio.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                            child: Text(
                              user.bio,
                              style: GoogleFonts.geologica(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w400,
                                color: c.textMuted,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                          child: Text(
                            context.tr('publications'),
                            style: GoogleFonts.geologica(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: c.text,
                            ),
                          ),
                        ),
                      ),
                      if (artworks.isEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: Text(
                                context.tr('no_posts'),
                                style: GoogleFonts.geologica(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: c.textMuted,
                                ),
                              ),
                            ),
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                          sliver: SliverMasonryGrid.count(
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childCount: artworks.length,
                            itemBuilder: (context, index) {
                              final art = artworks[index];
                              return KovaArtCard(
                                item: art,
                                onTap: () {
                                  Navigator.of(context).push(
                                    kovaRoute(
                                      ArtworkDetailScreen(artworkId: art.id),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final int count;
  final String label;
  final bool centered;
  final VoidCallback? onTap;

  const _StatItem({
    required this.count,
    required this.label,
    this.centered = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final col = Column(
      crossAxisAlignment:
          centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$count',
          style: GoogleFonts.geologica(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1.1,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.geologica(
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ),
      ],
    );

    if (onTap == null) return col;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: col,
    );
  }
}


class _AiSlopBadge extends StatelessWidget {
  const _AiSlopBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'AI SLOP',
        style: GoogleFonts.geologica(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
          height: 1.0,
        ),
      ),
    );
  }
}
