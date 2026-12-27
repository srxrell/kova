import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/auth_screen.dart';
import 'package:kova_app/ui/screens/edit_profile_screen.dart';
import 'package:kova_app/ui/screens/email_password_screen.dart';
import 'package:kova_app/ui/screens/settings_subscreens.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  void _clearCache() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    showKovaToast(context, context.tr('clear_cache'));
  }

  Future<void> _logoutToAuth() async {
    await MockStore.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      kovaRoute(const AuthScreen()),
      (route) => false,
    );
  }

  void _confirmLogout() {
    final c = context.kova;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          context.tr('logout_confirm'),
          style: GoogleFonts.geologica(
            fontWeight: FontWeight.w800,
            color: c.text,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              context.tr('cancel'),
              style: GoogleFonts.geologica(
                color: c.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: c.primaryBtnBg,
              foregroundColor: c.primaryBtnFg,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _logoutToAuth();
            },
            child: Text(
              context.tr('logout'),
              style: GoogleFonts.geologica(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount() {
    final c = context.kova;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          context.tr('delete_confirm'),
          style: GoogleFonts.geologica(
            fontWeight: FontWeight.w800,
            color: c.text,
          ),
        ),
        content: Text(
          context.tr('delete_desc'),
          style: GoogleFonts.geologica(
            fontSize: 13.5,
            color: c.textMuted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              context.tr('cancel'),
              style: GoogleFonts.geologica(
                color: c.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF3B30),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await MockStore.instance.deleteAccountRemote();
                if (!mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  kovaRoute(const AuthScreen()),
                  (route) => false,
                );
              } catch (e) {
                if (mounted) showKovaToast(context, '$e');
              }
            },
            child: Text(
              context.tr('delete_btn'),
              style: GoogleFonts.geologica(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return ListenableBuilder(
      listenable: MockStore.instance,
      builder: (context, _) {
        final store = MockStore.instance;
        final user = store.currentUser;
        final artworksCount = store.artworksByAuthor(user.id).length;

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
                            context.tr('settings_title'),
                            style: GoogleFonts.geologica(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                              color: c.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                        children: [
                          _SectionTitle(title: context.tr('profile_pos')),
                          const SizedBox(height: 12),
                          _ProfileBannerPreview(
                            user: user,
                            artworksCount: artworksCount,
                            position: store.avatarPosition,
                          ),
                          const SizedBox(height: 14),
                          _BlackSegmentedControl<ProfileAvatarPosition>(
                            selected: store.avatarPosition,
                            onChanged: (pos) {
                              store.setAvatarPositionRemote(pos).catchError((_) {});
                            },
                            items: [
                              (ProfileAvatarPosition.left, context.tr('pos_left')),
                              (ProfileAvatarPosition.top, context.tr('pos_top')),
                              (ProfileAvatarPosition.right, context.tr('pos_right')),
                            ],
                          ),
                          const SizedBox(height: 26),
                          _SectionTitle(title: context.tr('account_section')),
                          const SizedBox(height: 10),
                          _SettingsGroup(
                            children: [
                              _SettingsTile(
                                icon: Iconsax.user_edit_copy,
                                title: context.tr('edit_profile'),
                                subtitle: context.tr('edit_profile_sub'),
                                onTap: () {
                                  Navigator.of(context).push(
                                    kovaRoute(const EditProfileScreen()),
                                  );
                                },
                              ),
                              _SettingsTile(
                                icon: Iconsax.sms_copy,
                                title: context.tr('email_password'),
                                subtitle: store.email,
                                onTap: () {
                                  Navigator.of(context).push(
                                    kovaRoute(const EmailPasswordScreen()),
                                  );
                                },
                              ),
                              _SettingsTile(
                                icon: Iconsax.shield_tick_copy,
                                title: context.tr('privacy'),
                                onTap: () {
                                  Navigator.of(context).push(
                                    kovaRoute(const PrivacySettingsScreen()),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          _SectionTitle(title: context.tr('feed_notif_section')),
                          const SizedBox(height: 10),
                          _SettingsGroup(
                            children: [
                              _SettingsSwitchTile(
                                icon: Iconsax.heart_copy,
                                title: context.tr('likes'),
                                value: store.notifyLikes,
                                onChanged: (v) =>
                                    store.updateSettingsRemote(likes: v),
                              ),
                              _SettingsSwitchTile(
                                icon: Iconsax.user_add_copy,
                                title: context.tr('new_followers'),
                                value: store.notifyFollows,
                                onChanged: (v) =>
                                    store.updateSettingsRemote(follows: v),
                              ),
                              _SettingsSwitchTile(
                                icon: Iconsax.message_copy,
                                title: context.tr('comments'),
                                value: store.notifyComments,
                                onChanged: (v) =>
                                    store.updateSettingsRemote(comments: v),
                              ),
                              _SettingsSwitchTile(
                                icon: Iconsax.eye_slash_copy,
                                title: context.tr('hide_nsfw'),
                                value: store.hideNsfw,
                                onChanged: (v) =>
                                    store.updateSettingsRemote(nsfw: v),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          _SectionTitle(title: context.tr('appearance_section')),
                          const SizedBox(height: 10),
                          _BlackSegmentedControl<int>(
                            selected: store.themeModeIndex,
                            onChanged: (v) =>
                                store.updateSettingsRemote(themeIndex: v),
                            items: [
                              (0, context.tr('theme_light')),
                              (1, context.tr('theme_dark')),
                              (2, context.tr('theme_system')),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _BlackSegmentedControl<String>(
                            selected: store.language,
                            onChanged: (lang) =>
                                store.updateSettingsRemote(lang: lang),
                            items: [
                              ('ru', context.tr('lang_ru')),
                              ('en', context.tr('lang_en')),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _SettingsGroup(
                            children: [
                              _SettingsTile(
                                icon: Iconsax.trash_copy,
                                title: context.tr('clear_cache'),
                                subtitle: context.tr('clear_cache_sub'),
                                onTap: _clearCache,
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          _SectionTitle(title: context.tr('about_section')),
                          const SizedBox(height: 10),
                          _SettingsGroup(
                            children: [
                              _SettingsTile(
                                icon: Iconsax.info_circle_copy,
                                title: context.tr('app_version'),
                                trailingText: '1.0.0',
                                onTap: () {
                                  Navigator.of(context).push(
                                    kovaRoute(const AboutAppScreen()),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: c.primaryBtnBg,
                                foregroundColor: c.primaryBtnFg,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              onPressed: _confirmLogout,
                              child: Text(
                                context.tr('logout'),
                                style: GoogleFonts.geologica(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: TextButton(
                              onPressed: _confirmDeleteAccount,
                              child: Text(
                                context.tr('delete_account'),
                                style: GoogleFonts.geologica(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFFF3B30),
                                ),
                              ),
                            ),
                          ),
                        ],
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

class _ProfileBannerPreview extends StatelessWidget {
  final KovaUser user;
  final int artworksCount;
  final ProfileAvatarPosition position;

  const _ProfileBannerPreview({
    required this.user,
    required this.artworksCount,
    required this.position,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    final isTop = position == ProfileAvatarPosition.top;
    final isLeft = position == ProfileAvatarPosition.left;

    final avatar = Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.bg,
        shape: BoxShape.circle,
      ),
      child: KovaUserAvatar(user: user, radius: 34),
    );

    return Padding(
      padding: EdgeInsets.only(
        top: isTop ? 36 : 0,
        bottom: isTop ? 0 : 28,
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
              color: user.bannerType == 'color'
                  ? parseHexColor(user.bannerBg)
                  : const Color(0xFF8372F8),
              borderRadius: BorderRadius.circular(20),
              image: user.bannerType == 'image' && user.bannerBytes != null
                  ? DecorationImage(
                      image: MemoryImage(user.bannerBytes!),
                      fit: BoxFit.cover,
                    )
                  : (user.bannerType == 'image' &&
                          user.bannerBg.startsWith('http')
                      ? DecorationImage(
                          image: NetworkImage(user.bannerBg),
                          fit: BoxFit.cover,
                        )
                      : null),
            ),
            child: Column(
              crossAxisAlignment: isTop
                  ? CrossAxisAlignment.center
                  : (isLeft ? CrossAxisAlignment.end : CrossAxisAlignment.start),
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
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
                    ),
                    const SizedBox(width: 18),
                    _StatItem(
                      count: user.followingCount,
                      label: context.tr('following'),
                      centered: isTop,
                    ),
                    const SizedBox(width: 18),
                    _StatItem(
                      count: artworksCount,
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
    );
  }
}

class _StatItem extends StatelessWidget {
  final int count;
  final String label;
  final bool centered;

  const _StatItem({
    required this.count,
    required this.label,
    this.centered = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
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
  }
}

class _BlackSegmentedControl<T> extends StatelessWidget {
  final T selected;
  final ValueChanged<T> onChanged;
  final List<(T, String)> items;

  const _BlackSegmentedControl({
    required this.selected,
    required this.onChanged,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.inputBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: items.map((item) {
          final isSelected = item.$1 == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(item.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: isSelected ? c.primaryBtnBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  item.$2,
                  style: GoogleFonts.geologica(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? c.primaryBtnFg : c.textMuted,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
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
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: context.kova.textMuted,
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final List<Widget> children;

  const _SettingsGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.kova.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: children,
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Icon(icon, size: 20, color: c.text),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.geologica(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: GoogleFonts.geologica(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: c.textMuted,
                        ),
                      ),
                  ],
                ),
              ),
              if (trailingText != null)
                Text(
                  trailingText!,
                  style: GoogleFonts.geologica(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.textMuted,
                  ),
                )
              else
                Icon(
                  Iconsax.arrow_right_3_copy,
                  size: 16,
                  color: c.textMuted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c.text),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.geologica(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: c.accent,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
