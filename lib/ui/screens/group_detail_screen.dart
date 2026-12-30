import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/artwork_detail_screen.dart';
import 'package:kova_app/ui/screens/groups_screen.dart';
import 'package:kova_app/ui/screens/profile_view.dart';
import 'package:kova_app/ui/screens/publish_art.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;

  const GroupDetailScreen({super.key, required this.groupId});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  int _tabIndex = 0;
  bool _loadingGroup = true;
  bool _togglingMembership = false;
  bool _loadingArtworks = true;
  bool _loadingMessages = true;
  bool _sendingMessage = false;

  KovaGroup? _group;
  List<KovaArtwork> _artworks = [];
  List<KovaGroupMessage> _messages = [];

  final _msgController = TextEditingController();
  final _chatScrollController = ScrollController();
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _loadAll();
    _pollTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted && _tabIndex == 1) {
        _refreshMessages(silent: true);
      }
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _msgController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    await Future.wait([
      _refreshGroup(),
      _refreshArtworks(),
      _refreshMessages(),
    ]);
  }

  Future<void> _refreshGroup() async {
    try {
      final g = await MockStore.instance.fetchGroupDetail(widget.groupId);
      if (mounted) {
        setState(() {
          _group = g;
          _loadingGroup = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingGroup = false);
    }
  }

  Future<void> _refreshArtworks() async {
    try {
      final list = await MockStore.instance.fetchGroupArtworks(widget.groupId);
      if (mounted) {
        setState(() {
          _artworks = list;
          _loadingArtworks = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingArtworks = false);
    }
  }

  Future<void> _refreshMessages({bool silent = false}) async {
    try {
      final list = await MockStore.instance.fetchGroupMessages(widget.groupId);
      if (!mounted) return;
      final hadCount = _messages.length;
      setState(() {
        _messages = list;
        _loadingMessages = false;
      });
      if (!silent || list.length > hadCount) {
        _scrollChatToBottom();
      }
    } catch (_) {
      if (mounted && !silent) setState(() => _loadingMessages = false);
    }
  }

  void _scrollChatToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_chatScrollController.hasClients) {
        _chatScrollController.animateTo(
          _chatScrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _toggleJoin() async {
    if (_togglingMembership) return;
    setState(() => _togglingMembership = true);
    try {
      final updated = await MockStore.instance.toggleJoinGroup(widget.groupId);
      if (mounted) setState(() => _group = updated);
    } catch (e) {
      if (mounted) showKovaToast(context, '$e');
    } finally {
      if (mounted) setState(() => _togglingMembership = false);
    }
  }

  Future<void> _sendMessage() async {
    final text = _msgController.text.trim();
    if (text.isEmpty || _sendingMessage) return;
    setState(() => _sendingMessage = true);
    try {
      final created = await MockStore.instance.sendGroupMessageRemote(
        widget.groupId,
        text,
      );
      if (!mounted) return;
      _msgController.clear();
      setState(() => _messages.add(created));
      _scrollChatToBottom();
    } catch (e) {
      if (mounted) showKovaToast(context, '$e');
    } finally {
      if (mounted) setState(() => _sendingMessage = false);
    }
  }

  void _openPublishToGroup() {
    Navigator.of(context).push(
      kovaRoute(
        PublishGalleryPickerScreen(
          groupId: widget.groupId,
          onPublish: (payload) async {
            try {
              await MockStore.instance.publishArtworkRemote(payload);
              if (mounted) {
                showKovaToast(context, context.tr('art_published_short'));
                _refreshArtworks();
              }
            } catch (e) {
              if (mounted) {
                showKovaToast(context, '${context.tr('publish_error')}: $e');
              }
              rethrow;
            }
          },
        ),
      ),
    );
  }

  String _skillLabel(BuildContext context, String skill) {
    switch (skill) {
      case 'beginner':
        return context.tr('skill_beginner');
      case 'intermediate':
        return context.tr('skill_intermediate');
      case 'pro':
        return context.tr('skill_pro');
      default:
        return skill;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    final g = _group;

    if (_loadingGroup && g == null) {
      return Scaffold(
        backgroundColor: c.bg,
        body: Center(
          child: CircularProgressIndicator(strokeWidth: 2.5, color: c.accent),
        ),
      );
    }

    if (g == null) {
      return Scaffold(
        backgroundColor: c.bg,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                KovaCircleIconButton(
                  icon: Iconsax.arrow_left_2_copy,
                  onTap: () => Navigator.of(context).pop(),
                ),
                const SizedBox(height: 16),
                Text(
                  context.tr('groups_empty_title'),
                  style: GoogleFonts.geologica(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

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
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      KovaCircleIconButton(
                        icon: Iconsax.arrow_left_2_copy,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      GroupAvatar(
                        name: g.name,
                        avatarUrl: g.avatarUrl,
                        radius: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              g.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.geologica(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: c.text,
                              ),
                            ),
                            Text(
                              '${g.memberCount} ${context.tr('members_short')} · #${g.styleTag} · ${_skillLabel(context, g.skillLevel)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.geologica(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: c.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              g.isMember ? c.surface : c.primaryBtnBg,
                          foregroundColor:
                              g.isMember ? c.text : c.primaryBtnFg,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _togglingMembership ? null : _toggleJoin,
                        child: Text(
                          g.isMember
                              ? context.tr('leave_group')
                              : context.tr('join_group'),
                          style: GoogleFonts.geologica(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (g.description != null && g.description!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        g.description!,
                        style: GoogleFonts.geologica(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: c.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        _TabButton(
                          label: context.tr('group_feed_tab'),
                          icon: Iconsax.gallery_copy,
                          selected: _tabIndex == 0,
                          onTap: () => setState(() => _tabIndex = 0),
                        ),
                        _TabButton(
                          label: context.tr('group_chat_tab'),
                          icon: Iconsax.message_copy,
                          selected: _tabIndex == 1,
                          onTap: () {
                            setState(() => _tabIndex = 1);
                            _refreshMessages();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _tabIndex == 0
                      ? _buildFeedTab(g)
                      : _buildChatTab(g),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeedTab(KovaGroup g) {
    final c = context.kova;
    return Column(
      children: [
        if (g.isMember)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.accent,
                  side: BorderSide(color: c.accent.withValues(alpha: 0.35)),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _openPublishToGroup,
                icon: const Icon(Iconsax.add_circle_copy, size: 18),
                label: Text(
                  context.tr('group_post_art'),
                  style: GoogleFonts.geologica(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            color: c.accent,
            onRefresh: _refreshArtworks,
            child: _loadingArtworks
                ? Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: c.accent,
                    ),
                  )
                : _artworks.isEmpty
                    ? ListView(
                        children: [
                          const SizedBox(height: 90),
                          Center(
                            child: Text(
                              context.tr('group_empty_feed'),
                              style: GoogleFonts.geologica(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: c.textMuted,
                              ),
                            ),
                          ),
                        ],
                      )
                    : CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                            sliver: SliverMasonryGrid.count(
                              crossAxisCount: 2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childCount: _artworks.length,
                              itemBuilder: (context, index) {
                                final item = _artworks[index];
                                return KovaArtCard(
                                  item: item,
                                  showAuthorOverlay: true,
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
    );
  }

  Widget _buildChatTab(KovaGroup g) {
    final c = context.kova;
    final currentUserId = MockStore.instance.currentUser.id;
    return Column(
      children: [
        Expanded(
          child: _loadingMessages
              ? Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: c.accent,
                  ),
                )
              : _messages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        child: Text(
                          context.tr('group_empty_chat'),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.geologica(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: c.textMuted,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _chatScrollController,
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final m = _messages[index];
                        final isMe = m.userId == currentUserId;
                        final author = KovaUser(
                          id: m.userId,
                          displayName: m.authorName,
                          username: m.authorUsername,
                          avatarUrl: m.authorAvatarUrl,
                        );
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: isMe
                                ? MainAxisAlignment.end
                                : MainAxisAlignment.start,
                            children: [
                              if (!isMe) ...[
                                GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      kovaRoute(
                                        ProfileView(
                                          userId: author.id,
                                          isOwnProfile: false,
                                        ),
                                      ),
                                    );
                                  },
                                  child: KovaUserAvatar(user: author, radius: 16),
                                ),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isMe ? c.accentSoft : c.surface,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            m.authorName,
                                            style: GoogleFonts.geologica(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: isMe ? c.accent : c.text,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            m.timeAgo,
                                            style: GoogleFonts.geologica(
                                              fontSize: 10.5,
                                              fontWeight: FontWeight.w500,
                                              color: c.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        m.text,
                                        style: GoogleFonts.geologica(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w400,
                                          color: c.textSecondary,
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          color: c.bg,
          child: SafeArea(
            top: false,
            child: g.isMember
                ? Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _msgController,
                          onSubmitted: (_) => _sendMessage(),
                          style: GoogleFonts.geologica(
                            fontSize: 14,
                            color: c.text,
                          ),
                          decoration: InputDecoration(
                            hintText: context.tr('group_chat_hint'),
                            hintStyle: GoogleFonts.geologica(
                              fontSize: 14,
                              color: c.textMuted,
                            ),
                            filled: true,
                            fillColor: c.inputBg,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(20),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: c.primaryBtnBg,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: _sendingMessage ? null : _sendMessage,
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: _sendingMessage
                                ? Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: c.primaryBtnFg,
                                    ),
                                  )
                                : Icon(
                                    Iconsax.send_1_copy,
                                    size: 19,
                                    color: c.primaryBtnFg,
                                  ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      context.tr('group_join_to_chat'),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.geologica(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: c.textMuted,
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.icon,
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
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? c.bg : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? c.text : c.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.geologica(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? c.text : c.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
