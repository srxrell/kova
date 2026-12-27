import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/ui/screens/notifications.dart';
import 'package:kova_app/ui/screens/profile_view.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final ScrollController _scrollController = ScrollController();

  // Временные данные для вёрстки (потом заменишь на ответ с бэкенда)
  final List<_MockSavedArt> _items = const [
    _MockSavedArt(aspectRatio: 0.82),
    _MockSavedArt(aspectRatio: 1.25),
    _MockSavedArt(aspectRatio: 0.95),
    _MockSavedArt(aspectRatio: 0.75),
    _MockSavedArt(aspectRatio: 1.1),
    _MockSavedArt(aspectRatio: 1.4),
  ];

  bool _isLoading = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _isLoading = false);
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
                // Шапка: СОХРАНЁННОЕ + уведомления + поиск
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Row(
                    children: [
                      Text(
                        'СОХРАНЁННОЕ',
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

                // Сетка сохранённых артов
                Expanded(
                  child: _items.isEmpty
                      ? _EmptySavedState()
                      : RefreshIndicator(
                    color: const Color(0xFF7B61FF),
                    onRefresh: _refresh,
                    child: CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        SliverPadding(
                          padding:
                          const EdgeInsets.fromLTRB(14, 4, 14, 24),
                          sliver: SliverMasonryGrid.count(
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childCount: _items.length,
                            itemBuilder: (context, index) {
                              return _SavedArtCard(item: _items[index]);
                            },
                          ),
                        ),
                        if (_isLoading)
                          const SliverToBoxAdapter(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Color(0xFF7B61FF),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Нижний бар навигации (вкладка 2 — закладки)
                _BottomNavBar(
                  selectedIndex: 2,
                  onTap: (index) {
                    if (index == 0) {
                      Navigator.of(context).pop();
                    } else if (index == 3) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const ProfileView()),
                      );
                    }
                  },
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

class _SavedArtCard extends StatelessWidget {
  final _MockSavedArt item;

  const _SavedArtCard({required this.item});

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
            // Когда подключишь бэк — вместо Container:
            // Image.network(item.imageUrl, fit: BoxFit.cover, cacheWidth: 500),

            // Кнопка снятия закладки в правом верхнем углу
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Iconsax.bookmark_2,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySavedState extends StatelessWidget {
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
                Iconsax.bookmark_2_copy,
                size: 28,
                color: Color(0xFF7B61FF),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Пока пусто',
              style: GoogleFonts.geologica(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Сохраняйте понравившиеся арты из ленты — они появятся здесь',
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
                  onTap(i);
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

class _MockSavedArt {
  final double aspectRatio;

  const _MockSavedArt({required this.aspectRatio});
}
