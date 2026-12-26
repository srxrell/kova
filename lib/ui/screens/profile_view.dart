import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ProfileView extends StatefulWidget {
  final String displayName;
  final int followersCount;
  final int followingCount;
  final int artworksCount;
  final String? avatarUrl;
  final String bannerType; // 'color' | 'image'
  final String bannerBg;   // '#7C69FF' или URL картинки

  const ProfileView({
    super.key,
    this.displayName = 'Serell Vorne',
    this.followersCount = 12,
    this.followingCount = 12,
    this.artworksCount = 12,
    this.avatarUrl,
    this.bannerType = 'color',
    this.bannerBg = '#8372F8',
  });

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  // Временные пропорции карточек для вёрстки (потом заменишь на реальные арты с бэка)
  final List<double> _mockRatios = const [0.85, 1.3, 0.9, 0.72, 1.1, 1.4];

  Color _parseHexColor(String hex) {
    final cleaned = hex.replaceAll('#', '');
    if (cleaned.length == 6) {
      return Color(int.parse('FF$cleaned', radix: 16));
    }
    return const Color(0xFF8372F8);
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
            child: CustomScrollView(
              slivers: [
                // Шапка: ПРОФИЛЬ + уведомления + меню
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Row(
                      children: [
                        Text(
                          'ПРОФИЛЬ',
                          style: GoogleFonts.geologica(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            color: Colors.black,
                          ),
                        ),
                        const Spacer(),
                        _CircleIconButton(
                          icon: Iconsax.notification_bing_copy,
                          onTap: () {},
                        ),
                        const SizedBox(width: 8),
                        _CircleIconButton(
                          icon: Iconsax.textalign_right_copy,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                ),

                // Баннер профиля + аватарка поверх правого нижнего угла
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: double.infinity,
                          height: 126,
                          padding: const EdgeInsets.fromLTRB(18, 22, 100, 18),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: widget.bannerType == 'color'
                                ? _parseHexColor(widget.bannerBg)
                                : const Color(0xFF8372F8),
                            image: widget.bannerType == 'image'
                                ? DecorationImage(
                                    image: NetworkImage(widget.bannerBg),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                widget.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.geologica(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              Row(
                                children: [
                                  _StatItem(
                                    count: widget.followersCount,
                                    label: 'Подписчиков',
                                  ),
                                  const SizedBox(width: 18),
                                  _StatItem(
                                    count: widget.followingCount,
                                    label: 'Подписок',
                                  ),
                                  const SizedBox(width: 18),
                                  _StatItem(
                                    count: widget.artworksCount,
                                    label: 'Артов',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Аватарка с белой обводкой
                        Positioned(
                          right: 10,
                          bottom: -30,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: CircleAvatar(
                              radius: 34,
                              backgroundColor: const Color(0xFFE5E5EA),
                              backgroundImage: widget.avatarUrl != null
                                  ? NetworkImage(widget.avatarUrl!)
                                  : null,
                              child: widget.avatarUrl == null
                                  ? const Icon(
                                      Iconsax.user_copy,
                                      size: 28,
                                      color: Color(0xFF8E8E93),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Заголовок "Публикации"
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 22, 16, 14),
                    child: Text(
                      'Публикации',
                      style: GoogleFonts.geologica(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),

                // Сетка публикаций
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                  sliver: SliverMasonryGrid.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childCount: _mockRatios.length,
                    itemBuilder: (context, index) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: AspectRatio(
                          aspectRatio: _mockRatios[index],
                          child: Container(
                            color: const Color(0xFFDCDCDF),
                          ),
                        ),
                      );
                    },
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

class _StatItem extends StatelessWidget {
  final int count;
  final String label;

  const _StatItem({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
