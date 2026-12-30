import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/profile_view.dart';
import 'package:kova_app/ui/screens/search_screen.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';
import 'package:kova_app/utils/share_helper.dart';

class ArtworkDetailScreen extends StatefulWidget {
  final String artworkId;

  const ArtworkDetailScreen({
    super.key,
    required this.artworkId,
  });

  @override
  State<ArtworkDetailScreen> createState() => _ArtworkDetailScreenState();
}

class _ArtworkDetailScreenState extends State<ArtworkDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocus = FocusNode();
  bool _sendingComment = false;
  bool _loadingArtwork = false;

  @override
  void initState() {
    super.initState();
    final store = MockStore.instance;
    if (!store.artworks.any((a) => a.id == widget.artworkId)) {
      _loadingArtwork = true;
      store.fetchArtworkByIdRemote(widget.artworkId).catchError((_) => null).whenComplete(() {
        if (mounted) setState(() => _loadingArtwork = false);
      });
    }
    store.fetchComments(widget.artworkId).catchError((_) {});
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  void _openFullscreenViewer(KovaArtwork art) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black,
        pageBuilder: (_, _, _) => _FullscreenImageViewer(art: art),
      ),
    );
  }

  void _openAuthorProfile(KovaUser author) {
    final isOwn = author.id == MockStore.instance.currentUser.id;
    Navigator.of(context).push(
      kovaRoute(
        ProfileView(
          userId: author.id,
          isOwnProfile: isOwn,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(KovaArtwork art) async {
    final c = context.kova;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          context.tr('delete_art_confirm'),
          style: GoogleFonts.geologica(
            fontWeight: FontWeight.w800,
            color: c.text,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              context.tr('cancel'),
              style: GoogleFonts.geologica(color: const Color(0xFF8E8E93)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF3B30),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              context.tr('delete_btn'),
              style: GoogleFonts.geologica(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await MockStore.instance.deleteArtworkRemote(art.id);
      if (!mounted) return;
      showKovaToast(context, context.tr('art_deleted'));
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showKovaToast(context, '${context.tr('delete_failed')}: $e');
    }
  }

  Future<void> _shareArtwork(KovaArtwork art) async {
    final link = 'https://kova-artworks.serrelvorne.workers.dev/?artwork=${art.id}';
    final shared = await shareLinkNative(
      title: art.title,
      text: art.title,
      url: link,
    );
    if (!shared) {
      await Clipboard.setData(ClipboardData(text: link));
      if (mounted) {
        showKovaToast(context, context.tr('art_link_copied'));
      }
    }
  }

  Future<void> _submitComment(KovaArtwork art) async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _sendingComment) return;
    setState(() => _sendingComment = true);
    try {
      await MockStore.instance.addCommentRemote(art.id, text);
      _commentController.clear();
      _commentFocus.unfocus();
    } catch (e) {
      if (mounted) showKovaToast(context, '${context.tr('send_failed')}: $e');
    } finally {
      if (mounted) setState(() => _sendingComment = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MockStore.instance,
      builder: (context, _) {
        final store = MockStore.instance;
        final c = context.kova;
        final art = store.artworks.cast<KovaArtwork?>().firstWhere(
              (a) => a?.id == widget.artworkId,
              orElse: () => null,
            );
        if (art == null) {
          return Scaffold(
            backgroundColor: c.bg,
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                        child: Row(
                          children: [
                            KovaCircleIconButton(
                              icon: Iconsax.arrow_left_2_copy,
                              onTap: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: _loadingArtwork
                              ? CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: c.accent,
                                )
                              : Text(
                                  context.tr('arts_not_found'),
                                  style: GoogleFonts.geologica(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: c.textMuted,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        final author = store.getUserById(art.authorId);
        final isOwn = author.id == store.currentUser.id;
        return Scaffold(
          backgroundColor: c.bg,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                      child: Row(
                        children: [
                          KovaCircleIconButton(
                            icon: Iconsax.arrow_left_2_copy,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                          const Spacer(),
                          if (isOwn) ...[
                            KovaCircleIconButton(
                              icon: Iconsax.trash_copy,
                              iconColor: const Color(0xFFFF3B30),
                              onTap: () => _confirmDelete(art),
                            ),
                            const SizedBox(width: 8),
                          ] else ...[
                            KovaCircleIconButton(
                              icon: Iconsax.flag_copy,
                              iconColor: const Color(0xFFFF3B30),
                              onTap: () => _showReportSheet(art),
                            ),
                            const SizedBox(width: 8),
                          ],
                          KovaCircleIconButton(
                            icon: Iconsax.maximize_4_copy,
                            onTap: () => _openFullscreenViewer(art),
                          ),
                          const SizedBox(width: 8),
                          KovaCircleIconButton(
                            icon: Iconsax.export_1_copy,
                            onTap: () => _shareArtwork(art),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        children: [
                          GestureDetector(
                            onDoubleTap: () => _openFullscreenViewer(art),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: AspectRatio(
                                aspectRatio: art.aspectRatio.clamp(0.65, 1.5),
                                child: InteractiveViewer(
                                  minScale: 1.0,
                                  maxScale: 4.0,
                                  child: art.imageBytes != null
                                      ? Image.memory(
                                          art.imageBytes!,
                                          fit: BoxFit.cover,
                                        )
                                      : (art.imageUrl != null &&
                                              art.imageUrl!.isNotEmpty)
                                          ? Image.network(
                                              art.imageUrl!,
                                              fit: BoxFit.cover,
                                            )
                                          : Container(
                                              color: art.placeholderColor,
                                              child: Center(
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Iconsax.gallery_copy,
                                                      size: 44,
                                                      color: c.textMuted
                                                          .withValues(
                                                        alpha: 0.5,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Text(
                                                      context.tr('pinch_zoom'),
                                                      style:
                                                          GoogleFonts.geologica(
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: c.textMuted,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              _ActionPillButton(
                                icon: art.isLiked
                                    ? Iconsax.heart
                                    : Iconsax.heart_copy,
                                label: '${art.likesCount}',
                                isActive: art.isLiked,
                                activeColor: const Color(0xFFFF3B5C),
                                onTap: () async {
                                  try {
                                    await store.toggleLike(art.id);
                                  } catch (_) {
                                    if (context.mounted) {
                                      showKovaToast(
                                        context,
                                        context.tr('like_failed'),
                                      );
                                    }
                                  }
                                },
                              ),
                              const SizedBox(width: 8),
                              _ActionPillButton(
                                icon: art.isSaved
                                    ? Iconsax.bookmark_2
                                    : Iconsax.bookmark_2_copy,
                                label: art.isSaved
                                    ? context.tr('saved')
                                    : context.tr('save'),
                                isActive: art.isSaved,
                                activeColor: const Color(0xFF7B61FF),
                                onTap: () async {
                                  try {
                                    await store.toggleSave(art.id);
                                    if (context.mounted) {
                                      showKovaToast(
                                        context,
                                        art.isSaved
                                            ? context.tr('added_to_saved')
                                            : context.tr('removed_from_saved'),
                                      );
                                    }
                                  } catch (_) {
                                    if (context.mounted) {
                                      showKovaToast(
                                        context,
                                        context.tr('save_error'),
                                      );
                                    }
                                  }
                                },
                              ),
                              const Spacer(),
                              _ActionPillButton(
                                icon: Iconsax.share_copy,
                                label: context.tr('share'),
                                onTap: () => _shareArtwork(art),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Container(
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
                                    onTap: () => _openAuthorProfile(author),
                                    child: Row(
                                      children: [
                                        KovaUserAvatar(
                                          user: author,
                                          radius: 22,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      author.displayName,
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: GoogleFonts.geologica(
                                                        fontSize: 15,
                                                        fontWeight: FontWeight.w800,
                                                        color: c.text,
                                                      ),
                                                    ),
                                                  ),
                                                  if (art.isAiSlopMarked ||
                                      author.isAiSlopMarked ||
                                      art.authorIsAiSlopMarked) ...[
                                                    const SizedBox(width: 8),
                                                    const _AiSlopBadge(),
                                                  ],
                                                ],
                                              ),
                                              Text(
                                                '@${author.username}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: GoogleFonts.geologica(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w500,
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
                                if (!isOwn) ...[
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: author.isFollowing
                                          ? c.bg
                                          : c.primaryBtnBg,
                                      foregroundColor: author.isFollowing
                                          ? c.text
                                          : c.primaryBtnFg,
                                      elevation: 0,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () =>
                                        store.toggleFollow(author.id),
                                    child: Text(
                                      author.isFollowing
                                          ? context.tr('following_btn')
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
                          ),
                          const SizedBox(height: 16),
                          Text(
                            art.title,
                            style: GoogleFonts.geologica(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: c.text,
                              letterSpacing: -0.3,
                            ),
                          ),
                          if (art.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              art.description,
                              style: GoogleFonts.geologica(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: c.textSecondary,
                                height: 1.45,
                              ),
                            ),
                          ],
                          if (art.externalLink != null &&
                              art.externalLink!.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(text: art.externalLink!),
                                );
                                showKovaToast(context, context.tr('link_copied'));
                              },
                              child: Row(
                                children: [
                                  const Icon(
                                    Iconsax.link_2_copy,
                                    size: 16,
                                    color: Color(0xFF7B61FF),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      art.externalLink!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.geologica(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF7B61FF),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (art.tags.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: art.tags.map((tag) {
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.of(context).push(
                                      kovaRoute(
                                        SearchScreen(initialQuery: tag),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF4F1FF),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '#$tag',
                                      style: GoogleFonts.geologica(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF7B61FF),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              Text(
                                context.tr('comments'),
                                style: GoogleFonts.geologica(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: c.text,
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (art.allowComments)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.surface,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${art.comments.length}',
                                    style: GoogleFonts.geologica(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (!art.allowComments)
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: c.surface,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Iconsax.lock_1_copy,
                                    size: 18,
                                    color: c.textMuted,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      context.tr('comments_disabled'),
                                      style: GoogleFonts.geologica(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: c.textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else if (art.comments.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: c.surface,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                context.tr('comments_empty'),
                                style: GoogleFonts.geologica(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: c.textMuted,
                                ),
                              ),
                            )
                          else
                            ...art.comments.map((c) {
                              final cAuthor = KovaUser(
                                id: c.authorId,
                                displayName: c.authorName,
                                username: c.authorUsername,
                                avatarUrl: c.authorAvatarUrl,
                              );
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: context.kova.surface,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      GestureDetector(
                                        onTap: () =>
                                            _openAuthorProfile(cAuthor),
                                        child: KovaUserAvatar(
                                          user: cAuthor,
                                          radius: 17,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  c.authorName,
                                                  style: GoogleFonts.geologica(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w700,
                                                    color: context.kova.text,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  c.timeAgo,
                                                  style: GoogleFonts.geologica(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w500,
                                                    color:
                                                        context.kova.textMuted,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              c.text,
                                              style: GoogleFonts.geologica(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w400,
                                                color:
                                                    context.kova.textSecondary,
                                                height: 1.35,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                    if (art.allowComments)
                      Container(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                        decoration: BoxDecoration(
                          color: c.bg,
                          border: Border(
                            top: BorderSide(color: c.border),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _commentController,
                                focusNode: _commentFocus,
                                textInputAction: TextInputAction.send,
                                onSubmitted: (_) => _submitComment(art),
                                style: GoogleFonts.geologica(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: c.text,
                                ),
                                decoration: InputDecoration(
                                  hintText: context.tr('write_comment'),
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
                                    borderRadius: BorderRadius.circular(16),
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
                                customBorder: const CircleBorder(),
                                onTap: _sendingComment
                                    ? null
                                    : () => _submitComment(art),
                                child: SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: _sendingComment
                                      ? Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: c.primaryBtnFg,
                                          ),
                                        )
                                      : Icon(
                                          Iconsax.send_2_copy,
                                          size: 19,
                                          color: c.primaryBtnFg,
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
      },
    );
  }
    void _showReportSheet(KovaArtwork art) {
    final c = context.kova;
    const reasons = [
      ('ai_generated', 'AI Generated'),
      ('nsfw', 'NSFW'),
      ('stolen_art', 'Stolen Art'),
      ('spam_or_harassment', 'Spam or harassment'),
      ('other', 'Other'),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                context.tr('report_art'),
                style: GoogleFonts.geologica(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: c.text,
                ),
              ),
            ),
            for (final (value, label) in reasons)
              ListTile(
                title: Text(
                  label,
                  style: GoogleFonts.geologica(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: value == 'ai_generated'
                        ? Colors.redAccent
                        : c.text,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  try {
                    final marked =
                        await MockStore.instance.reportArtworkRemote(
                      art.id,
                      value,
                    );
                    if (!mounted) return;
                    showKovaToast(
                      context,
                      marked ? 'Marked as AI SLOP' : context.tr('report_sent'),
                    );
                  } catch (e) {
                    if (!mounted) return;
                    showKovaToast(context, '${context.tr('send_failed')}: $e');
                  }
                },
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _AiSlopBadge extends StatelessWidget {
  const _AiSlopBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'AI SLOP',
        style: GoogleFonts.geologica(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
          height: 1.0,
        ),
      ),
    );
  }
}


class _ActionPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;
  final Color activeColor;

  const _ActionPillButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
    this.activeColor = const Color(0xFF7B61FF),
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    final bg = isActive
        ? activeColor.withValues(alpha: 0.14)
        : c.surface;
    final fg = isActive ? activeColor : c.text;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.geologica(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FullscreenImageViewer extends StatelessWidget {
  final KovaArtwork art;

  const _FullscreenImageViewer({required this.art});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 5.0,
                child: art.imageBytes != null
                    ? Image.memory(art.imageBytes!, fit: BoxFit.contain)
                    : (art.imageUrl != null && art.imageUrl!.isNotEmpty)
                        ? Image.network(art.imageUrl!, fit: BoxFit.contain)
                        : AspectRatio(
                            aspectRatio: art.aspectRatio,
                            child: Container(
                              margin: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: art.placeholderColor,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Center(
                                child: Icon(
                                  Iconsax.gallery_copy,
                                  size: 64,
                                  color: Colors.black26,
                                ),
                              ),
                            ),
                          ),
              ),
            ),
            Positioned(
              top: 14,
              right: 16,
              child: KovaCircleIconButton(
                icon: Icons.close_rounded,
                backgroundColor: Colors.white.withValues(alpha: 0.16),
                iconColor: Colors.white,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
