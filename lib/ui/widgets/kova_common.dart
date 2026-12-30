import 'dart:typed_data';
import 'package:delightful_toast/delight_toast.dart';
import 'package:delightful_toast/toast/components/toast_card.dart';
import 'package:delightful_toast/toast/utils/enums.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/providers/theme_provider.dart';

Color parseHexColor(String hex, {Color fallback = const Color(0xFF8372F8)}) {
  final cleaned = hex.replaceAll('#', '').trim();
  if (cleaned.length == 6) {
    final parsed = int.tryParse('FF$cleaned', radix: 16);
    if (parsed != null) return Color(parsed);
  }
  return fallback;
}

bool isHeicOrHeifBytes(Uint8List bytes) {
  if (bytes.length < 12) return false;
  if (bytes[4] != 0x66 ||
      bytes[5] != 0x74 ||
      bytes[6] != 0x79 ||
      bytes[7] != 0x70) {
    return false;
  }
  final brand = String.fromCharCodes(bytes.sublist(8, 12)).toLowerCase();
  return brand == 'heic' ||
      brand == 'heix' ||
      brand == 'hevc' ||
      brand == 'hevx' ||
      brand == 'mif1' ||
      brand == 'msf1';
}

void showKovaToast(BuildContext context, String message) {
  DelightToastBar(
    position: DelightSnackbarPosition.top,
    autoDismiss: true,
    snackbarDuration: const Duration(milliseconds: 2400),
    animationDuration: const Duration(milliseconds: 300),
    builder: (ctx) => ToastCard(
      color: ctx.kova.surface,
      leading: Icon(
        Icons.info_outline_rounded,
        color: ctx.kova.accent,
        size: 22,
      ),
      title: Text(
        message,
        style: GoogleFonts.geologica(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: ctx.kova.text,
        ),
      ),
    ),
  ).show(context);
}

class KovaCircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? iconColor;

  const KovaCircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return Material(
      color: backgroundColor ?? c.surface,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 20, color: iconColor ?? c.text),
        ),
      ),
    );
  }
}

class KovaUserAvatar extends StatelessWidget {
  final KovaUser user;
  final double radius;

  const KovaUserAvatar({
    super.key,
    required this.user,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    ImageProvider? image;
    if (user.avatarBytes != null) {
      image = ResizeImage.resizeIfNeeded(
        128,
        null,
        MemoryImage(user.avatarBytes!),
      );
    } else if (user.avatarUrl != null && user.avatarUrl!.isNotEmpty) {
      image = ResizeImage.resizeIfNeeded(
        128,
        null,
        NetworkImage(user.avatarUrl!),
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: context.kova.surface,
      backgroundImage: image,
      child: image == null
          ? Icon(
              Iconsax.user_copy,
              size: radius * 0.85,
              color: const Color(0xFF8E8E93),
            )
          : null,
    );
  }
}

class KovaArtCard extends StatelessWidget {
  final KovaArtwork item;
  final VoidCallback onTap;
  final bool showAuthorOverlay;
  final bool showBookmarkBadge;
  final VoidCallback? onBookmarkTap;

  const KovaArtCard({
    super.key,
    required this.item,
    required this.onTap,
    this.showAuthorOverlay = false,
    this.showBookmarkBadge = false,
    this.onBookmarkTap,
  });

  @override
  Widget build(BuildContext context) {
    final author = MockStore.instance.getUserById(item.authorId);

    return RepaintBoundary(
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: item.aspectRatio,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (item.imageBytes != null)
                  Image.memory(
                    item.imageBytes!,
                    fit: BoxFit.cover,
                    cacheWidth: 600,
                    filterQuality: FilterQuality.medium,
                  )
                else if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                  Image.network(
                    item.imageUrl!,
                    fit: BoxFit.cover,
                    cacheWidth: 600,
                    filterQuality: FilterQuality.medium,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      return Container(color: item.placeholderColor);
                    },
                    errorBuilder: (context, _, _) => Container(
                      color: item.placeholderColor,
                      child: Center(
                        child: Icon(
                          Iconsax.gallery_slash_copy,
                          size: 26,
                          color: Colors.black.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                  )
              else
                Container(
                  color: item.placeholderColor,
                  child: Center(
                    child: Icon(
                      Iconsax.gallery_copy,
                      size: 28,
                      color: Colors.black.withValues(alpha: 0.14),
                    ),
                  ),
                ),

              if (showAuthorOverlay)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.0),
                          Colors.black.withValues(alpha: 0.62),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        KovaUserAvatar(user: author, radius: 11),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.geologica(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '@${author.username}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.geologica(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              if (item.isAiSlopMarked || item.authorIsAiSlopMarked)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'AI SLOP',
                      style: GoogleFonts.geologica(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),

              if (showBookmarkBadge)
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: onBookmarkTap,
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
