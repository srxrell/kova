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

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 400) {
      MockStore.instance.fetchMoreArtworks().catchError((_) {});
    }
  }

  Future<void> _refresh() async {
    try {
      await MockStore.instance.fetchArtworks();
    } catch (_) {
      if (mounted) showKovaToast(context, context.tr('feed_refresh_failed'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return ListenableBuilder(
      listenable: MockStore.instance,
      builder: (context, _) {
        final items = MockStore.instance.artworks;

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
                          'KOVA',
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
                    child: RefreshIndicator(
                      color: c.accent,
                      onRefresh: _refresh,
                      child: MockStore.instance.isLoadingFeed && items.isEmpty
                          ? Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: c.accent,
                              ),
                            )
                          : items.isEmpty
                              ? ListView(
                                  children: [
                                    const SizedBox(height: 120),
                                    Center(
                                      child: Text(
                                        context.tr('empty_feed'),
                                        style: GoogleFonts.geologica(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: c.textMuted,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : CustomScrollView(
                                  controller: _scrollController,
                                  slivers: [
                                    SliverPadding(
                                      padding: const EdgeInsets.fromLTRB(
                                        14,
                                        0,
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
                                            showAuthorOverlay: index == 0,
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
