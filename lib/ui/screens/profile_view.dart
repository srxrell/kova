import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/ui/screens/homepage.dart';
import 'package:kova_app/ui/screens/notifications.dart';
import 'package:kova_app/ui/screens/publish_art.dart';
import 'package:kova_app/ui/screens/saved.dart';
import 'package:kova_app/ui/screens/settings.dart';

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
    final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
    return Scaffold(
      key: _scaffoldKey,
      endDrawer:  Padding(
        padding: EdgeInsets.all(10),
        child: Drawer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: 30, left: 15),
                child: Text("Опции", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: ListView(
                  children: [
                    ListTile(
                      title: Text("Настройки"),
                      trailing: Icon(Iconsax.setting),
                      onTap: (){
                        Navigator.of(context).push(MaterialPageRoute(builder: (context) => SettingsScreen()));
                      },
                    ),
                    ListTile(
                      title: Text("Политика"),
                      trailing: Icon(Iconsax.security),
                      onTap: (){},
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.white,
      bottomNavigationBar: _BottomNavBar(
        selectedIndex: 3, // индекс вкладки профиля
        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).pop(); // вернуться в ленту
          }
          else if (index == 1) {
            Navigator.of(context).push(MaterialPageRoute(builder: (context) => PublishGalleryPickerScreen()));
          } else if (index == 2) {
            Navigator.of(context).push(MaterialPageRoute(builder: (context) => SavedScreen()));
          }
        },
      ),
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
                          onTap: () {
                            Navigator.of(context).push(MaterialPageRoute(builder: (context) => NotificationsScreen()));
                          },
                        ),
                        const SizedBox(width: 8),
                        _CircleIconButton(
                          icon: Iconsax.textalign_right_copy,
                          onTap: () {
                            // showDrawer
                            _scaffoldKey.currentState?.openEndDrawer();
                          },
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
                                    label: 'Публикаций',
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

class _BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _BottomNavBar({
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final icons = [
      Iconsax.home_2_copy,
      Iconsax.camera_copy,
      Iconsax.bookmark_2_copy,
      Iconsax.profile_circle_copy,
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(icons.length, (i) {
              final active = i == selectedIndex;
              return IconButton(
                onPressed: () {
                  if(i==3){
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => ProfileView()));
                  } else if (i==2) {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => SavedScreen()));
                  } else if (i==0) {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => FeedScreen()));
                  }
                },
                icon: Icon(
                  icons[i],
                  size: 26,
                  color: active ? Colors.black : const Color(0xFF8E8E93),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
