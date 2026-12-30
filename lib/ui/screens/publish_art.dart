import 'dart:typed_data';
import 'package:delightful_toast/delight_toast.dart';
import 'package:delightful_toast/toast/components/toast_card.dart';
import 'package:delightful_toast/toast/utils/enums.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';
import 'package:kova_app/utils/heic_helper.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:image_picker/image_picker.dart';

class PublishArtworkPayload {
  final Uint8List imageBytes;
  final String? title;
  final String? description;
  final String? link;
  final List<String> tags;
  final bool allowComments;
  final String? groupId;

  const PublishArtworkPayload({
    required this.imageBytes,
    this.title,
    this.description,
    this.link,
    this.tags = const [],
    this.allowComments = true,
    this.groupId,
  });
}

class PublishGalleryPickerScreen extends StatefulWidget {
  final Future<void> Function(PublishArtworkPayload payload)? onPublish;
  final String? groupId;

  const PublishGalleryPickerScreen({
    super.key,
    this.onPublish,
    this.groupId,
  });

  @override
  State<PublishGalleryPickerScreen> createState() =>
      _PublishGalleryPickerScreenState();
}

class _PublishGalleryPickerScreenState extends State<PublishGalleryPickerScreen> {
  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _pickWebImage() async {
    final XFile? file = await _imagePicker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 95,
    );
    if (file == null) return;
    var bytes = await file.readAsBytes();
    if (!mounted) return;
    if (isHeicOrHeifBytes(bytes)) {
      final converted = await convertHeicToJpegWeb(bytes);
      if (!mounted) return;
      if (converted == null) {
        showKovaToast(context, context.tr('heic_not_supported_web'));
        return;
      }
      bytes = converted;
    }
    setState(() {
      _selectedPreviewBytes = bytes;
    });
  }
  final ScrollController _scrollController = ScrollController();

  final List<AssetEntity> _assets = [];
  AssetEntity? _selectedAsset;
  Uint8List? _selectedPreviewBytes;
  AssetPathEntity? _recentAlbum;

  int _page = 0;
  bool _isLoading = false;
  bool _hasMore = true;
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _initGallery();
      _scrollController.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 350) {
      _loadMore();
    }
  }

  Future<void> _initGallery() async {
    final PermissionState ps = await PhotoManager.requestPermissionExtend();
    if (!ps.isAuth && !ps.hasAccess) {
      if (mounted) setState(() => _permissionDenied = true);
      return;
    }

    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      onlyAll: true,
    );

    if (albums.isEmpty) return;
    _recentAlbum = albums.first;
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_isLoading || !_hasMore || _recentAlbum == null) return;
    setState(() => _isLoading = true);

    final batch = await _recentAlbum!.getAssetListPaged(page: _page, size: 60);
    if (!mounted) return;

    setState(() {
      _assets.addAll(batch);
      _page++;
      _isLoading = false;
      if (batch.length < 60) _hasMore = false;
    });

    if (_selectedAsset == null && _assets.isNotEmpty) {
      await _selectAsset(_assets.first);
    }
  }

  Future<void> _selectAsset(AssetEntity asset) async {
    setState(() {
      _selectedAsset = asset;
    });
    final bytes = await asset.thumbnailDataWithSize(
      const ThumbnailSize.square(900),
    );
    if (!mounted || _selectedAsset?.id != asset.id) return;
    setState(() => _selectedPreviewBytes = bytes);
  }

  Future<void> _goToDetails() async {
    Uint8List? bytes;
    if (kIsWeb) {
      bytes = _selectedPreviewBytes;
    } else {
      final asset = _selectedAsset;
      if (asset == null) return;
      bytes = await asset.originBytes;
      if (bytes != null && isHeicOrHeifBytes(bytes)) {
        final w = asset.width > 0 ? asset.width : 2048;
        final h = asset.height > 0 ? asset.height : 2048;
        bytes = await asset.thumbnailDataWithSize(
          ThumbnailSize(w, h),
          format: ThumbnailFormat.jpeg,
          quality: 92,
        );
      }
    }
    if (bytes == null || !mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PublishDetailsScreen(
          imageBytes: bytes!,
          groupId: widget.groupId,
          onPublish: widget.onPublish,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool canProceed = kIsWeb ? _selectedPreviewBytes != null : _selectedAsset != null;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [

                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: [
                      _DarkCircleButton(
                        icon: Iconsax.close_circle_copy,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        context.tr('new_art_title'),
                        style: GoogleFonts.geologica(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: canProceed ? const Color(0xFF7B61FF) : const Color(0xFF1F1F24),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: canProceed ? _goToDetails : null,
                        child: Text(
                          context.tr('next'),
                          style: GoogleFonts.geologica(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (kIsWeb)
                  Expanded(child: _buildWebPlaceholder())
                else if (_permissionDenied)
                  Expanded(child: _buildPermissionDenied())
                else ...[

                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Container(
                            color: const Color(0xFF141416),
                            child: _selectedPreviewBytes != null
                                ? Image.memory(
                              _selectedPreviewBytes!,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                            )
                                : const Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Color(0xFF7B61FF),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                      child: Row(
                        children: [
                          Text(
                            context.tr('gallery'),
                            style: GoogleFonts.geologica(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.75),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${_assets.length} ${context.tr('photos_count')}',
                            style: GoogleFonts.geologica(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF71717A),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: GridView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                        gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: _assets.length,
                        itemBuilder: (context, index) {
                          final asset = _assets[index];
                          final isSelected = _selectedAsset?.id == asset.id;

                          return GestureDetector(
                            onTap: () => _selectAsset(asset),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFF7B61FF)
                                      : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(17),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    _AssetThumb(asset: asset),
                                    if (isSelected)
                                      Container(
                                        color: const Color(0xFF7B61FF)
                                            .withValues(alpha: 0.22),
                                        alignment: Alignment.topRight,
                                        padding: const EdgeInsets.all(6),
                                        child: Container(
                                          width: 22,
                                          height: 22,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF7B61FF),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.check_rounded,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionDenied() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Iconsax.gallery_slash_copy,
              size: 42,
              color: Color(0xFF7B61FF),
            ),
            const SizedBox(height: 14),
            Text(
              context.tr('gallery_access_needed'),
              style: GoogleFonts.geologica(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7B61FF),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () => PhotoManager.openSetting(),
              child: Text(
                context.tr('open_settings'),
                style: GoogleFonts.geologica(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebPlaceholder() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
          decoration: BoxDecoration(
            color: const Color(0xFF141416),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFF27272A)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_selectedPreviewBytes != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Image.memory(
                      _selectedPreviewBytes!,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ] else ...[
                const Icon(
                  Iconsax.gallery_add_copy,
                  size: 44,
                  color: Color(0xFF7B61FF),
                ),
                const SizedBox(height: 16),
                Text(
                  context.tr('pick_art_title'),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.geologica(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  context.tr('pick_art_sub'),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.geologica(
                    fontSize: 13,
                    color: const Color(0xFF8E8E93),
                  ),
                ),
                const SizedBox(height: 20),
              ],
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7B61FF),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _pickWebImage,
                icon: const Icon(Iconsax.gallery_copy, size: 18),
                label: Text(
                  _selectedPreviewBytes == null
                      ? context.tr('pick_file')
                      : context.tr('pick_other_file'),
                  style: GoogleFonts.geologica(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}

class _AssetThumb extends StatefulWidget {
  final AssetEntity asset;
  const _AssetThumb({required this.asset});

  @override
  State<_AssetThumb> createState() => _AssetThumbState();
}

class _AssetThumbState extends State<_AssetThumb> {
  late final Future<Uint8List?> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.asset.thumbnailDataWithSize(
      const ThumbnailSize.square(320),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _future,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) {
          return Container(color: const Color(0xFF1C1C20));
        }
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          gaplessPlayback: true,
        );
      },
    );
  }
}

class _DarkCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _DarkCircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1C1C20),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, size: 21, color: Colors.white),
        ),
      ),
    );
  }
}

class PublishDetailsScreen extends StatefulWidget {
  final Uint8List imageBytes;
  final String? groupId;
  final Future<void> Function(PublishArtworkPayload payload)? onPublish;

  const PublishDetailsScreen({
    super.key,
    required this.imageBytes,
    this.groupId,
    this.onPublish,
  });

  @override
  State<PublishDetailsScreen> createState() => _PublishDetailsScreenState();
}

class _PublishDetailsScreenState extends State<PublishDetailsScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _linkController = TextEditingController();
  final _tagController = TextEditingController();

  final List<String> _tags = [];
  bool _allowComments = MockStore.instance.allowCommentsByDefault;
  bool _isPublishing = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _linkController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _addTag(String raw) {
    final cleaned = raw.trim().replaceAll('#', '').toLowerCase();
    if (cleaned.isEmpty || _tags.contains(cleaned) || _tags.length >= 10) {
      _tagController.clear();
      return;
    }
    setState(() {
      _tags.add(cleaned);
      _tagController.clear();
    });
  }

  void _showToast(String message) {
    DelightToastBar(
      position: DelightSnackbarPosition.top,
      autoDismiss: true,
      snackbarDuration: const Duration(milliseconds: 2600),
      builder: (context) => ToastCard(
        color: Colors.white,
        leading: const Icon(
          Icons.check_circle_rounded,
          color: Color(0xFF7B61FF),
          size: 24,
        ),
        title: Text(
          message,
          style: GoogleFonts.geologica(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1625),
          ),
        ),
      ),
    ).show(context);
  }

  Future<void> _submit() async {
    if (_tagController.text.trim().isNotEmpty) {
      _addTag(_tagController.text);
    }

    final payload = PublishArtworkPayload(
      imageBytes: widget.imageBytes,
      title: _titleController.text.trim().isEmpty
          ? null
          : _titleController.text.trim(),
      description: _descController.text.trim().isEmpty
          ? null
          : _descController.text.trim(),
      link: _linkController.text.trim().isEmpty
          ? null
          : _linkController.text.trim(),
      tags: List.unmodifiable(_tags),
      allowComments: _allowComments,
      groupId: widget.groupId,
    );

    setState(() => _isPublishing = true);
    try {
      await widget.onPublish?.call(payload);
      if (!mounted) return;
      _showToast(context.tr('art_published'));
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (_) {
      // Error toast is handled by onPublish; keep user on details screen.
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
  }

  Widget _buildField({
    required BuildContext context,
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onSubmitted,
    Widget? suffixIcon,
  }) {
    final c = context.kova;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.geologica(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: c.text,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          onSubmitted: onSubmitted,
          style: GoogleFonts.geologica(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: c.text,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: GoogleFonts.geologica(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
              color: c.textMuted,
            ),
            filled: true,
            fillColor: c.inputBg,
            suffixIcon: suffixIcon,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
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
                      Material(
                        color: c.surface,
                        shape: const CircleBorder(),
                        child: InkWell(
                          onTap: () => Navigator.of(context).pop(),
                          customBorder: const CircleBorder(),
                          child: SizedBox(
                            width: 42,
                            height: 42,
                            child: Icon(
                              Iconsax.arrow_left_2_copy,
                              size: 20,
                              color: c.text,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        context.tr('publish_title'),
                        style: GoogleFonts.geologica(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: c.text,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    children: [

                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: AspectRatio(
                          aspectRatio: 16 / 11,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.memory(
                                widget.imageBytes,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                right: 10,
                                bottom: 10,
                                child: GestureDetector(
                                  onTap: () => Navigator.of(context).pop(),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.7),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      context.tr('edit_btn'),
                                      style: GoogleFonts.geologica(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      _buildField(
                        context: context,
                        controller: _titleController,
                        label: context.tr('title_optional'),
                        hint: context.tr('title_hint'),
                      ),
                      const SizedBox(height: 16),

                      _buildField(
                        context: context,
                        controller: _descController,
                        label: context.tr('desc_optional'),
                        hint: context.tr('desc_hint'),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),

                      _buildField(
                        context: context,
                        controller: _linkController,
                        label: context.tr('link_optional'),
                        hint: 'https://...',
                        keyboardType: TextInputType.url,
                      ),
                      const SizedBox(height: 16),

                      _buildField(
                        context: context,
                        controller: _tagController,
                        label: context.tr('tags_label'),
                        hint: context.tr('tags_hint'),
                        onSubmitted: _addTag,
                        suffixIcon: IconButton(
                          icon: Icon(
                            Iconsax.add_circle_copy,
                            color: c.accent,
                          ),
                          onPressed: () => _addTag(_tagController.text),
                        ),
                      ),
                      if (_tags.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _tags.map((tag) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: c.accentSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '#$tag',
                                    style: GoogleFonts.geologica(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: c.accent,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _tags.remove(tag)),
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                      color: c.accent,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 20),

                      Container(
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: SwitchListTile(
                          value: _allowComments,
                          onChanged: (v) => setState(() => _allowComments = v),
                          activeTrackColor: c.primaryBtnBg,
                          activeThumbColor: c.primaryBtnFg,
                          inactiveTrackColor: c.isDark
                              ? const Color(0xFF3A3A44)
                              : const Color(0xFFDCDCDF),
                          inactiveThumbColor: Colors.white,
                          trackOutlineColor:
                          const WidgetStatePropertyAll(Colors.transparent),
                          secondary: Icon(
                            Iconsax.message_copy,
                            size: 22,
                            color: c.text,
                          ),
                          title: Text(
                            context.tr('allow_comments'),
                            style: GoogleFonts.geologica(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  color: c.bg,
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.primaryBtnBg,
                          foregroundColor: c.primaryBtnFg,
                          disabledBackgroundColor:
                              c.primaryBtnBg.withValues(alpha: 0.5),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: _isPublishing ? null : _submit,
                        child: _isPublishing
                            ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: c.primaryBtnFg,
                          ),
                        )
                            : Text(
                          context.tr('publish_btn'),
                          style: GoogleFonts.geologica(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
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
