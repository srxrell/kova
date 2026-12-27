import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

enum ProfileAvatarPosition { left, top, right }

class SettingsScreen extends StatefulWidget {
  final String displayName;
  final int followersCount;
  final int followingCount;
  final int artworksCount;
  final String? avatarUrl;
  final String bannerBg;
  final ProfileAvatarPosition initialPosition;
  final ValueChanged<ProfileAvatarPosition>? onPositionChanged;
  final VoidCallback? onLogout;

  const SettingsScreen({
    super.key,
    this.displayName = 'Serell Vorne',
    this.followersCount = 12,
    this.followingCount = 12,
    this.artworksCount = 12,
    this.avatarUrl,
    this.bannerBg = '#8372F8',
    this.initialPosition = ProfileAvatarPosition.right,
    this.onPositionChanged,
    this.onLogout,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late ProfileAvatarPosition _avatarPosition;

  bool _notifyLikes = true;
  bool _notifyFollows = true;
  bool _notifyComments = true;
  bool _hideNsfw = true;
  int _themeModeIndex = 0; // 0: Светлая, 1: Тёмная, 2: Системная

  @override
  void initState() {
    super.initState();
    _avatarPosition = widget.initialPosition;
  }

  Color _parseHexColor(String hex) {
    final cleaned = hex.replaceAll('#', '');
    if (cleaned.length == 6) {
      return Color(int.parse('FF$cleaned', radix: 16));
    }
    return const Color(0xFF8372F8);
  }

  void _setPosition(ProfileAvatarPosition pos) {
    setState(() => _avatarPosition = pos);
    widget.onPositionChanged?.call(pos);
  }

  void _clearCache() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Кэш изображений очищен',
          style: GoogleFonts.geologica(fontWeight: FontWeight.w600),
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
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
              widget.onLogout?.call();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                // Шапка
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

                // Контент
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                    children: [
                      // Секция позиционирования профиля
                      const _SectionTitle(title: 'Позиция профиля'),
                      const SizedBox(height: 12),
                      _ProfileBannerPreview(
                        displayName: widget.displayName,
                        followersCount: widget.followersCount,
                        followingCount: widget.followingCount,
                        artworksCount: widget.artworksCount,
                        avatarUrl: widget.avatarUrl,
                        bannerColor: _parseHexColor(widget.bannerBg),
                        position: _avatarPosition,
                      ),
                      const SizedBox(height: 14),
                      _BlackSegmentedControl<ProfileAvatarPosition>(
                        selected: _avatarPosition,
                        onChanged: _setPosition,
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
                            onTap: () {},
                          ),
                          _SettingsTile(
                            icon: Iconsax.sms_copy,
                            title: 'Почта и пароль',
                            onTap: () {},
                          ),
                          _SettingsTile(
                            icon: Iconsax.shield_tick_copy,
                            title: 'Приватность',
                            onTap: () {},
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
                            onChanged: (v) => setState(() => _notifyLikes = v),
                          ),
                          _SettingsSwitchTile(
                            icon: Iconsax.user_add_copy,
                            title: 'Новые подписчики',
                            value: _notifyFollows,
                            onChanged: (v) => setState(() => _notifyFollows = v),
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
                            onChanged: (v) => setState(() => _hideNsfw = v),
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),
                      const _SectionTitle(title: 'Внешний вид'),
                      const SizedBox(height: 10),
                      _BlackSegmentedControl<int>(
                        selected: _themeModeIndex,
                        onChanged: (v) => setState(() => _themeModeIndex = v),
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
                            onTap: () {},
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                      // Выход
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
                          onPressed: () {},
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
  }
}

/// Живое превью баннера профиля с поддержкой позиций Left / Top / Right
class _ProfileBannerPreview extends StatelessWidget {
  final String displayName;
  final int followersCount;
  final int followingCount;
  final int artworksCount;
  final String? avatarUrl;
  final Color bannerColor;
  final ProfileAvatarPosition position;

  const _ProfileBannerPreview({
    required this.displayName,
    required this.followersCount,
    required this.followingCount,
    required this.artworksCount,
    required this.avatarUrl,
    required this.bannerColor,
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
      child: CircleAvatar(
        radius: 34,
        backgroundColor: const Color(0xFFE5E5EA),
        backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl!) : null,
        child: avatarUrl == null
            ? const Icon(
          Iconsax.user_copy,
          size: 28,
          color: Color(0xFF8E8E93),
        )
            : null,
      ),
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
              color: bannerColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: isTop
                  ? CrossAxisAlignment.center
                  : (isLeft
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start),
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  displayName,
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
                      count: followersCount,
                      label: 'Подписчиков',
                      centered: isTop,
                    ),
                    const SizedBox(width: 18),
                    _StatItem(
                      count: followingCount,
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

          // Позиция аватарки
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

/// Чёрный segmented button в стиле KOVA
class _BlackSegmentedControl<T> extends StatelessWidget {
  final T selected;
  final List<(T value, String label)> items;
  final ValueChanged<T> onChanged;

  const _BlackSegmentedControl({
    required this.selected,
    required this.items,
    required this.onChanged,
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
                duration: const Duration(milliseconds: 200),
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
                    color: isSelected ? Colors.white : const Color(0xFF6E6E73),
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
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: Colors.black,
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
        children: List.generate(children.length, (i) {
          return Column(
            children: [
              children[i],
              if (i != children.length - 1)
                const Divider(
                  height: 1,
                  indent: 52,
                  endIndent: 16,
                  color: Color(0xFFE7E7EC),
                ),
            ],
          );
        }),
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
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      leading: Icon(icon, size: 22, color: Colors.black),
      title: Text(
        title,
        style: GoogleFonts.geologica(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: Colors.black,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
        subtitle!,
        style: GoogleFonts.geologica(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF8E8E93),
        ),
      )
          : null,
      trailing: trailingText != null
          ? Text(
        trailingText!,
        style: GoogleFonts.geologica(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF8E8E93),
        ),
      )
          : const Icon(
        Iconsax.arrow_right_3_copy,
        size: 18,
        color: Color(0xFF8E8E93),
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
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeTrackColor: Colors.black,
      activeThumbColor: Colors.white,
      inactiveTrackColor: const Color(0xFFDCDCDF),
      inactiveThumbColor: Colors.white,
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      secondary: Icon(icon, size: 22, color: Colors.black),
      title: Text(
        title,
        style: GoogleFonts.geologica(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          color: Colors.black,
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
