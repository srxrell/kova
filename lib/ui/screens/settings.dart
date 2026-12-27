import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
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
  bool _notifyLikes = true;
  bool _notifyFollows = true;
  bool _notifyComments = true;
  bool _hideNsfw = true;
  int _themeModeIndex = 0;

  void _clearCache() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    showKovaToast(context, 'Кэш изображений очищен');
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
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Выйти из аккаунта?',
          style: GoogleFonts.geologica(fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Отмена',
              style: GoogleFonts.geologica(
                color: const Color(0xFF8E8E93),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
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
              'Выйти',
              style: GoogleFonts.geologica(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Удалить аккаунт?',
          style: GoogleFonts.geologica(fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Это действие необратимо. Все публикации и сохранённые арты будут удалены.',
          style: GoogleFonts.geologica(
            fontSize: 13.5,
            color: const Color(0xFF6E6E73),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Отмена',
              style: GoogleFonts.geologica(
                color: const Color(0xFF8E8E93),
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
                showKovaToast(context, 'Аккаунт удалён');
                Navigator.of(context).pushAndRemoveUntil(
                  kovaRoute(const AuthScreen()),
                  (route) => false,
                );
              } catch (e) {
                if (mounted) showKovaToast(context, '$e');
              }
            },
            child: Text(
              'Удалить',
              style: GoogleFonts.geologica(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MockStore.instance,
      builder: (context, _) {
        final store = MockStore.instance;
        final user = store.currentUser;
        final artworksCount = store.artworksByAuthor(user.id).length;

        return Scaffold(
          backgroundColor: Colors.white,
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
                            'НАСТРОЙКИ',
                            style: GoogleFonts.geologica(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                        children: [

                          const _SectionTitle(title: 'Позиция профиля'),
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
                            items: const [
                              (ProfileAvatarPosition.left, 'Слева'),
                              (ProfileAvatarPosition.top, 'Сверху'),
                              (ProfileAvatarPosition.right, 'Справа'),
                            ],
                          ),

                          const SizedBox(height: 26),
                          const _SectionTitle(title: 'Профиль и аккаунт'),
                          const SizedBox(height: 10),
                          _SettingsGroup(
                            children: [
                              _SettingsTile(
                                icon: Iconsax.user_edit_copy,
                                title: 'Редактировать профиль',
                                subtitle: 'Имя, юзернейм, баннер',
                                onTap: () {
                                  Navigator.of(context).push(
                                    kovaRoute(const EditProfileScreen()),
                                  );
                                },
                              ),
                              _SettingsTile(
                                icon: Iconsax.sms_copy,
                                title: 'Почта и пароль',
                                subtitle: store.email,
                                onTap: () {
                                  Navigator.of(context).push(
                                    kovaRoute(const EmailPasswordScreen()),
                                  );
                                },
                              ),
                              _SettingsTile(
                                icon: Iconsax.shield_tick_copy,
                                title: 'Приватность',
                                onTap: () {
                                  Navigator.of(context).push(
                                    kovaRoute(const PrivacySettingsScreen()),
                                  );
                                },
                              ),
                            ],
                          ),

                          const SizedBox(height: 22),
                          const _SectionTitle(title: 'Лента и уведомления'),
                          const SizedBox(height: 10),
                          _SettingsGroup(
                            children: [
                              _SettingsSwitchTile(
                                icon: Iconsax.heart_copy,
                                title: 'Лайки',
                                value: _notifyLikes,
                                onChanged: (v) =>
                                    setState(() => _notifyLikes = v),
                              ),
                              _SettingsSwitchTile(
                                icon: Iconsax.user_add_copy,
                                title: 'Новые подписчики',
                                value: _notifyFollows,
                                onChanged: (v) =>
                                    setState(() => _notifyFollows = v),
                              ),
                              _SettingsSwitchTile(
                                icon: Iconsax.message_copy,
                                title: 'Комментарии',
                                value: _notifyComments,
                                onChanged: (v) =>
                                    setState(() => _notifyComments = v),
                              ),
                              _SettingsSwitchTile(
                                icon: Iconsax.eye_slash_copy,
                                title: 'Скрывать NSFW / 18+',
                                value: _hideNsfw,
                                onChanged: (v) =>
                                    setState(() => _hideNsfw = v),
                              ),
                            ],
                          ),

                          const SizedBox(height: 22),
                          const _SectionTitle(title: 'Внешний вид'),
                          const SizedBox(height: 10),
                          _BlackSegmentedControl<int>(
                            selected: _themeModeIndex,
                            onChanged: (v) {
                              setState(() => _themeModeIndex = v);
                              const names = ['Светлая', 'Тёмная', 'Системная'];
                              showKovaToast(
                                context,
                                'Тема: ${names[v]}',
                              );
                            },
                            items: const [
                              (0, 'Светлая'),
                              (1, 'Тёмная'),
                              (2, 'Система'),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _SettingsGroup(
                            children: [
                              _SettingsTile(
                                icon: Iconsax.trash_copy,
                                title: 'Очистить кэш',
                                subtitle: 'Освободить память от превью',
                                onTap: _clearCache,
                              ),
                            ],
                          ),

                          const SizedBox(height: 22),
                          const _SectionTitle(title: 'О приложении'),
                          const SizedBox(height: 10),
                          _SettingsGroup(
                            children: [
                              _SettingsTile(
                                icon: Iconsax.info_circle_copy,
                                title: 'Версия KOVA',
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
                                backgroundColor: Colors.black,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              onPressed: _confirmLogout,
                              child: Text(
                                'Выйти из аккаунта',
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
                                'Удалить аккаунт',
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
    final isTop = position == ProfileAvatarPosition.top;
    final isLeft = position == ProfileAvatarPosition.left;

    final avatar = Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(
        color: Colors.white,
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
                  : null,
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
                      label: 'Подписчиков',
                      centered: isTop,
                    ),
                    const SizedBox(width: 18),
                    _StatItem(
                      count: user.followingCount,
                      label: 'Подписок',
                      centered: isTop,
                    ),
                    const SizedBox(width: 18),
                    _StatItem(
                      count: artworksCount,
                      label: 'Публикаций',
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
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F6),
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
                  color: isSelected ? Colors.black : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  item.$2,
                  style: GoogleFonts.geologica(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: isSelected
                        ? Colors.white
                        : const Color(0xFF6E6E73),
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
        color: const Color(0xFF8E8E93),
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
        color: const Color(0xFFF5F5F7),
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Icon(icon, size: 20, color: Colors.black87),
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
                        color: Colors.black,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: GoogleFonts.geologica(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF8E8E93),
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
                    color: const Color(0xFF8E8E93),
                  ),
                )
              else
                const Icon(
                  Iconsax.arrow_right_3_copy,
                  size: 16,
                  color: Color(0xFFAEAEB2),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.black87),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.geologica(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: const Color(0xFF7B61FF),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
