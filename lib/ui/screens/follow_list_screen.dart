import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/profile_view.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';

class FollowListScreen extends StatefulWidget {
  final String userId;
  final int initialTab;

  const FollowListScreen({
    super.key,
    required this.userId,
    this.initialTab = 0,
  });

  @override
  State<FollowListScreen> createState() => _FollowListScreenState();
}

class _FollowListScreenState extends State<FollowListScreen> {
  late int _selectedTab;
  final TextEditingController _filterController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _load();
  }

  Future<void> _load() async {
    try {
      await MockStore.instance.fetchFollowList(widget.userId);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return ListenableBuilder(
      listenable: MockStore.instance,
      builder: (context, _) {
        final store = MockStore.instance;
        final owner = store.getUserById(widget.userId);
        final rawList = _selectedTab == 0
            ? store.followersOf(widget.userId)
            : store.followingOf(widget.userId);

        final q = _filterController.text.trim().toLowerCase();
        final users = rawList.where((u) {
          if (q.isEmpty) return true;
          return u.displayName.toLowerCase().contains(q) ||
              u.username.toLowerCase().contains(q);
        }).toList();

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
                          Expanded(
                            child: Text(
                              owner.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.geologica(
                                fontSize: 19,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.4,
                                color: c.text,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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
                            _TabBtn(
                              label:
                                  '${context.tr('followers_tab')} (${owner.followersCount})',
                              selected: _selectedTab == 0,
                              onTap: () => setState(() => _selectedTab = 0),
                            ),
                            _TabBtn(
                              label:
                                  '${context.tr('following_tab')} (${owner.followingCount})',
                              selected: _selectedTab == 1,
                              onTap: () => setState(() => _selectedTab = 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextField(
                        controller: _filterController,
                        onChanged: (_) => setState(() {}),
                        style: GoogleFonts.geologica(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                          color: c.text,
                        ),
                        decoration: InputDecoration(
                          hintText: context.tr('search_list_hint'),
                          hintStyle: GoogleFonts.geologica(
                            fontSize: 14,
                            color: c.textMuted,
                          ),
                          prefixIcon: Icon(
                            Iconsax.search_normal_1_copy,
                            size: 18,
                            color: c.textMuted,
                          ),
                          filled: true,
                          fillColor: c.inputBg,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: _isLoading
                          ? Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: c.accent,
                              ),
                            )
                          : users.isEmpty
                              ? Center(
                                  child: Text(
                                    context.tr('list_empty'),
                                    style: GoogleFonts.geologica(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: c.textMuted,
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                  itemCount: users.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, index) {
                                    final u = users[index];
                                    final isMe = u.id == store.currentUser.id;
                                    return Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: c.surface,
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
                                                    ProfileView(
                                                      userId: u.id,
                                                      isOwnProfile: isMe,
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: Row(
                                                children: [
                                                  KovaUserAvatar(
                                                    user: u,
                                                    radius: 22,
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          u.displayName,
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: GoogleFonts
                                                              .geologica(
                                                            fontSize: 14.5,
                                                            fontWeight:
                                                                FontWeight.w800,
                                                            color: c.text,
                                                          ),
                                                        ),
                                                        Text(
                                                          '@${u.username}',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: GoogleFonts
                                                              .geologica(
                                                            fontSize: 12.5,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            color: c.textMuted,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          if (!isMe) ...[
                                            const SizedBox(width: 8),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: u.isFollowing
                                                    ? c.bg
                                                    : c.primaryBtnBg,
                                                foregroundColor: u.isFollowing
                                                    ? c.text
                                                    : c.primaryBtnFg,
                                                elevation: 0,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 14,
                                                  vertical: 10,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              onPressed: () =>
                                                  store.toggleFollow(u.id),
                                              child: Text(
                                                u.isFollowing
                                                    ? context.tr('unfollow')
                                                    : context.tr('follow'),
                                                style: GoogleFonts.geologica(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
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
      },
    );
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabBtn({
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
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? c.primaryBtnBg : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.geologica(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? c.primaryBtnFg : c.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
