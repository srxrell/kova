import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/artwork_detail_screen.dart';
import 'package:kova_app/ui/screens/notifications.dart';
import 'package:kova_app/ui/screens/search_screen.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      await MockStore.instance.fetchBookmarks();
    } catch (_) {
      if (mounted) showKovaToast(context, context.tr('saved_refresh_failed'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return ListenableBuilder(
      listenable: MockStore.instance,
      builder: (context, _) {
        final store = MockStore.instance;
        final items = store.savedArtworks;

        return SafeArea(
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
                        Text(
                          context.tr('saved_title'),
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
                              kovaRoute(const NotificationsScreen()),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        KovaCircleIconButton(
                          icon: Iconsax.search_normal_1_copy,
                          onTap: () {
                            Navigator.of(context).push(
                              kovaRoute(const SearchScreen()),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: items.isEmpty
                        ? _EmptySavedState()
                        : RefreshIndicator(
                            color: c.accent,
                            onRefresh: _refresh,
                            child: CustomScrollView(
                              controller: _scrollController,
                              slivers: [
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(
                                    14,
                                    4,
                                    14,
                                    24,
                                  ),
                                  sliver: SliverMasonryGrid.count(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 10,
                                    crossAxisSpacing: 10,
                                    childCount: items.length,
                                    itemBuilder: (context, index) {
                                      final item = items[index];
                                      return KovaArtCard(
                                        item: item,
                                        showBookmarkBadge: true,
                                        onBookmarkTap: () async {
                                          try {
                                            await store.toggleSave(item.id);
                                          } catch (_) {
                                            if (context.mounted) {
                                              showKovaToast(
                                                context,
                                                context.tr('bookmark_error'),
                                              );
                                            }
                                          }
                                        },
                                        onTap: () {
                                          Navigator.of(context).push(
                                            kovaRoute(
                                              ArtworkDetailScreen(
                                                artworkId: item.id,
                                              ),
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptySavedState extends StatelessWidget {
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
                Iconsax.bookmark_2_copy,
                size: 28,
                color: c.accent,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('empty_saved_title'),
              style: GoogleFonts.geologica(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: c.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.tr('empty_saved_sub'),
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
