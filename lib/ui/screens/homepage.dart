import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/ui/screens/notifications.dart';
import 'package:kova_app/ui/screens/profile_view.dart';
import 'package:kova_app/ui/screens/publish_art.dart';
import 'package:kova_app/ui/screens/saved.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final ScrollController _scrollController = ScrollController();

  // Временные данные для вёрстки (потом заменишь на ответ с GET /api/artworks)
  final List<_MockArt> _items = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _loadMore();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 400) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore) return;
    setState(() => _isLoading = true);

    await Future.delayed(const Duration(milliseconds: 500));

    final ratios = [0.85, 1.35, 0.9, 0.72, 1.0, 1.45, 0.8, 1.15];
    final start = _items.length;
    final batch = List.generate(
      8,
      (i) => _MockArt(
        aspectRatio: ratios[i % ratios.length],
        showOverlay: (start + i) == 0,
      ),
    );

    if (!mounted) return;
    setState(() {
      _items.addAll(batch);
      _isLoading = false;
      if (_items.length >= 40) _hasMore = false;
    });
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
                // Шапка: KOVA + уведомления + поиск
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Row(
                    children: [
                      Text(
                        'KOVA',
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
                        icon: Iconsax.search_normal_1_copy,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),

                // Бесконечная сетка
                Expanded(
                  child: CustomScrollView(
                    controller: _scrollController,
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        sliver: SliverMasonryGrid.count(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childCount: _items.length,
                          itemBuilder: (context, index) {
                            return _ArtCard(item: _items[index]);
                          },
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: _isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.5,
                                      color: Color(0xFF7B61FF),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Нижний бар навигации
                _BottomNavBar(
                  selectedIndex: _selectedTab,
                  onTap: (index) => setState(() => _selectedTab = index),
                ),
              ],
            ),
          ),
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

class _ArtCard extends StatelessWidget {
  final _MockArt item;

  const _ArtCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: item.aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(color: const Color(0xFFDCDCDF)),
            // Когда подключишь бэк — вместо Container будет:
            // Image.network(item.imageUrl, fit: BoxFit.cover, cacheWidth: 500),

            if (item.showOverlay)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  color: const Color(0xCC7B7B80),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 68,
                            height: 5,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 44,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.white70,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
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
      Iconsax.camera_copy, // или Iconsax.gallery_add_copy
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
                onPressed: () => {
                  if(i==3){
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => ProfileView()))
                  } else if (i==2) {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => SavedScreen()))
                  } else if (i==1) {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => PublishGalleryPickerScreen()))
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

class _MockArt {
  final double aspectRatio;
  final bool showOverlay;

  const _MockArt({required this.aspectRatio, this.showOverlay = false});
}
