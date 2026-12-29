import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/artwork_detail_screen.dart';
import 'package:kova_app/ui/screens/profile_view.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';

class SearchScreen extends StatefulWidget {
  final String? initialQuery;

  const SearchScreen({super.key, this.initialQuery});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _searchController;
  int _selectedTab = 0;
  Timer? _debounce;
  List<KovaArtwork>? _remoteArts;
  List<KovaUser>? _remoteUsers;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery ?? '');
    _runSearch();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  String get _query => _searchController.text.trim().toLowerCase();

  void _onQueryChanged() {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _runSearch);
  }

  Future<void> _runSearch() async {
    final q = _searchController.text.trim();
    setState(() => _isSearching = true);
    try {
      final results = await Future.wait([
        MockStore.instance.searchArtworksRemote(q),
        MockStore.instance.searchUsersRemote(q),
      ]);
      if (!mounted) return;
      setState(() {
        _remoteArts = results[0] as List<KovaArtwork>;
        _remoteUsers = results[1] as List<KovaUser>;
        _isSearching = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  void _selectTag(String tag) {
    setState(() {
      _searchController.text = tag;
      _searchController.selection = TextSelection.fromPosition(
        TextPosition(offset: tag.length),
      );
      _selectedTab = 0;
    });
    _runSearch();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MockStore.instance,
      builder: (context, _) {
        final store = MockStore.instance;
        final q = _query;

        final filteredArts = q.isEmpty
            ? store.artworks
            : (_remoteArts ??
                store.artworks.where((art) {
                  final author = store.getUserById(art.authorId);
                  return art.title.toLowerCase().contains(q) ||
                      art.description.toLowerCase().contains(q) ||
                      art.tags.any((t) => t.toLowerCase().contains(q)) ||
                      author.displayName.toLowerCase().contains(q) ||
                      author.username.toLowerCase().contains(q);
                }).toList());

        final filteredUsers = (_remoteUsers ?? store.users)
            .where((u) => u.id != store.currentUser.id)
            .toList();

        final c = context.kova;
        return Scaffold(
          backgroundColor: c.bg,
          body: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                      child: Row(
                        children: [
                          KovaCircleIconButton(
                            icon: Iconsax.arrow_left_2_copy,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              autofocus: widget.initialQuery == null,
                              onChanged: (_) => _onQueryChanged(),
                              style: GoogleFonts.geologica(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: c.text,
                              ),
                              decoration: InputDecoration(
                                hintText: context.tr('search_hint'),
                                hintStyle: GoogleFonts.geologica(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w500,
                                  color: c.textMuted,
                                ),
                                prefixIcon: Icon(
                                  Iconsax.search_normal_1_copy,
                                  size: 18,
                                  color: c.textMuted,
                                ),
                                suffixIcon: q.isNotEmpty
                                    ? IconButton(
                                        icon: Icon(
                                          Icons.close_rounded,
                                          size: 18,
                                          color: c.textMuted,
                                        ),
                                        onPressed: () {
                                          _searchController.clear();
                                          _onQueryChanged();
                                        },
                                      )
                                    : null,
                                filled: true,
                                fillColor: c.inputBg,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 38,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: store.popularTags.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final tag = store.popularTags[index];
                          final active = q == tag.toLowerCase();
                          return GestureDetector(
                            onTap: () {
                              if (active) {
                                _searchController.clear();
                                _onQueryChanged();
                              } else {
                                _selectTag(tag);
                              }
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? const Color(0xFF7B61FF)
                                    : const Color(0xFFF4F1FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '#$tag',
                                style: GoogleFonts.geologica(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: active
                                      ? Colors.white
                                      : const Color(0xFF7B61FF),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: c.inputBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            _SegmentTab(
                              label: '${context.tr('arts_tab')} (${filteredArts.length})',
                              selected: _selectedTab == 0,
                              onTap: () => setState(() => _selectedTab = 0),
                            ),
                            _SegmentTab(
                              label: '${context.tr('authors_tab')} (${filteredUsers.length})',
                              selected: _selectedTab == 1,
                              onTap: () => setState(() => _selectedTab = 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: _isSearching
                          ? const Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Color(0xFF7B61FF),
                              ),
                            )
                          : _selectedTab == 0
                              ? _buildArtResults(filteredArts)
                              : _buildAuthorResults(filteredUsers),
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

  Widget _buildArtResults(List<KovaArtwork> arts) {
    if (arts.isEmpty) {
      return _EmptySearchState(
        icon: Iconsax.gallery_slash_copy,
        title: context.tr('arts_not_found'),
        subtitle: context.tr('arts_not_found_sub'),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
          sliver: SliverMasonryGrid.count(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childCount: arts.length,
            itemBuilder: (context, index) {
              final art = arts[index];
              return KovaArtCard(
                item: art,
                showAuthorOverlay: true,
                onTap: () {
                  Navigator.of(context).push(
                    kovaRoute(ArtworkDetailScreen(artworkId: art.id)),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAuthorResults(List<KovaUser> users) {
    if (users.isEmpty) {
      return _EmptySearchState(
        icon: Iconsax.user_search_copy,
        title: context.tr('authors_not_found'),
        subtitle: context.tr('authors_not_found_sub'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: users.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final user = users[index];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F7),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    Navigator.of(context).push(
                      kovaRoute(
                        ProfileView(userId: user.id, isOwnProfile: false),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      KovaUserAvatar(user: user, radius: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.geologica(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Colors.black,
                              ),
                            ),
                            Text(
                              '@${user.username} · ${user.followersCount} ${context.tr('followers_short')}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.geologica(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF8E8E93),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      user.isFollowing ? Colors.white : Colors.black,
                  foregroundColor:
                      user.isFollowing ? Colors.black : Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => MockStore.instance.toggleFollow(user.id),
                child: Text(
                  user.isFollowing
                      ? context.tr('following_btn')
                      : context.tr('follow'),
                  style: GoogleFonts.geologica(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? c.primaryBtnBg : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.geologica(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: selected ? c.primaryBtnFg : c.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptySearchState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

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
              child: Icon(icon, size: 28, color: const Color(0xFF7B61FF)),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: GoogleFonts.geologica(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.geologica(
                fontSize: 13.5,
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
