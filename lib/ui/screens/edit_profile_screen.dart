import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;
  late final TextEditingController _hexController;

  late String _bannerType; // 'color' | 'image'
  late String _bannerHex;
  Uint8List? _avatarBytes;
  bool _clearAvatar = false;
  Uint8List? _bannerBytes;
  bool _clearBannerBytes = false;
  bool _isSaving = false;

  static const List<String> _presetColors = [
    '#8372F8',
    '#7B61FF',
    '#1A1625',
    '#2563EB',
    '#10B981',
    '#FF5E7E',
    '#F59E0B',
  ];

  @override
  void initState() {
    super.initState();
    final user = MockStore.instance.currentUser;
    _nameController = TextEditingController(text: user.displayName);
    _usernameController = TextEditingController(text: user.username);
    _bioController = TextEditingController(text: user.bio);
    _bannerType = user.bannerType;
    _bannerHex = user.bannerType == 'color' ? user.bannerBg : '#8372F8';
    _hexController = TextEditingController(text: _bannerHex);
    _avatarBytes = user.avatarBytes;
    _bannerBytes = user.bannerBytes;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _hexController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _avatarBytes = bytes;
      _clearAvatar = false;
    });
  }

  Future<void> _pickBannerImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1400,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() {
      _bannerType = 'image';
      _bannerBytes = bytes;
      _clearBannerBytes = false;
    });
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final username = _usernameController.text.trim().replaceAll('@', '');
    if (name.isEmpty || username.isEmpty) {
      showKovaToast(context, 'Имя и юзернейм не могут быть пустыми');
      return;
    }

    setState(() => _isSaving = true);
    try {
      await MockStore.instance.updateProfileRemote(
        displayName: name,
        username: username,
        bio: _bioController.text,
        bannerType: _bannerType,
        bannerBg: _bannerHex,
        avatarBytes: _avatarBytes,
        clearAvatar: _clearAvatar,
        bannerBytes: _bannerBytes,
        clearBannerBytes: _clearBannerBytes,
      );
      if (!mounted) return;
      showKovaToast(context, 'Профиль обновлён');
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showKovaToast(context, 'Ошибка сохранения: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = MockStore.instance.currentUser;
    final previewColor = parseHexColor(_bannerHex);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                // Шапка
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Row(
                    children: [
                      KovaCircleIconButton(
                        icon: Iconsax.arrow_left_2_copy,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'РЕДАКТИРОВАНИЕ',
                        style: GoogleFonts.geologica(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                    children: [
                      // Превью баннера и аватарки
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: double.infinity,
                            height: 126,
                            padding: const EdgeInsets.fromLTRB(18, 22, 100, 18),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: previewColor,
                              image: _bannerType == 'image' &&
                                      _bannerBytes != null
                                  ? DecorationImage(
                                      image: MemoryImage(_bannerBytes!),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _nameController.text.isEmpty
                                      ? 'Имя профиля'
                                      : _nameController.text,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.geologica(
                                    fontSize: 21,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  '@${_usernameController.text.isEmpty ? 'username' : _usernameController.text}',
                                  style: GoogleFonts.geologica(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            right: 10,
                            bottom: -28,
                            child: GestureDetector(
                              onTap: _pickAvatar,
                              child: Stack(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                    ),
                                    child: CircleAvatar(
                                      radius: 34,
                                      backgroundColor: const Color(0xFFE5E5EA),
                                      backgroundImage: !_clearAvatar &&
                                              _avatarBytes != null
                                          ? MemoryImage(_avatarBytes!)
                                          : (!_clearAvatar &&
                                                  user.avatarUrl != null
                                              ? NetworkImage(user.avatarUrl!)
                                              : null),
                                      child: (_clearAvatar ||
                                              (_avatarBytes == null &&
                                                  user.avatarUrl == null))
                                          ? const Icon(
                                              Iconsax.user_copy,
                                              size: 28,
                                              color: Color(0xFF8E8E93),
                                            )
                                          : null,
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Iconsax.camera_copy,
                                        size: 13,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 36),

                      // Кнопки управления аватаркой
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: _pickAvatar,
                            icon: const Icon(
                              Iconsax.gallery_edit_copy,
                              size: 18,
                              color: Color(0xFF7B61FF),
                            ),
                            label: Text(
                              'Сменить аватар',
                              style: GoogleFonts.geologica(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF7B61FF),
                              ),
                            ),
                          ),
                          if (!_clearAvatar &&
                              (_avatarBytes != null || user.avatarUrl != null))
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _avatarBytes = null;
                                  _clearAvatar = true;
                                });
                              },
                              child: Text(
                                'Удалить',
                                style: GoogleFonts.geologica(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFFF3B30),
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      _FieldLabel('Отображаемое имя'),
                      const SizedBox(height: 6),
                      _KovaInput(
                        controller: _nameController,
                        hint: 'Например, Serell Vorne',
                        onChanged: (_) => setState(() {}),
                      ),

                      const SizedBox(height: 16),
                      _FieldLabel('Юзернейм'),
                      const SizedBox(height: 6),
                      _KovaInput(
                        controller: _usernameController,
                        hint: 'username',
                        prefixText: '@',
                        onChanged: (_) => setState(() {}),
                      ),

                      const SizedBox(height: 16),
                      _FieldLabel('О себе'),
                      const SizedBox(height: 6),
                      _KovaInput(
                        controller: _bioController,
                        hint: 'Расскажите о своём стиле и инструментах',
                        maxLines: 3,
                      ),

                      const SizedBox(height: 22),
                      _FieldLabel('Баннер профиля'),
                      const SizedBox(height: 10),

                      // Переключатель Цвет / Картинка
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F3F6),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _BannerModeBtn(
                                label: 'Цвет HEX',
                                selected: _bannerType == 'color',
                                onTap: () =>
                                    setState(() => _bannerType = 'color'),
                              ),
                            ),
                            Expanded(
                              child: _BannerModeBtn(
                                label: 'Картинка',
                                selected: _bannerType == 'image',
                                onTap: () =>
                                    setState(() => _bannerType = 'image'),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),

                      if (_bannerType == 'color') ...[
                        // Палитра готовых цветов
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _presetColors.map((hex) {
                            final isSelected =
                                _bannerHex.toUpperCase() == hex.toUpperCase();
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _bannerHex = hex;
                                  _hexController.text = hex;
                                });
                              },
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: parseHexColor(hex),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected
                                        ? Colors.black
                                        : Colors.transparent,
                                    width: 2.5,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      )
                                    : null,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 12),
                        _KovaInput(
                          controller: _hexController,
                          hint: '#8372F8',
                          onChanged: (val) {
                            setState(() {
                              _bannerHex = val.trim();
                            });
                          },
                        ),
                      ] else ...[
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.black,
                              side: const BorderSide(color: Color(0xFFE5E5EA)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: _pickBannerImage,
                            icon: const Icon(Iconsax.image_copy, size: 20),
                            label: Text(
                              _bannerBytes != null
                                  ? 'Выбрать другую картинку'
                                  : 'Выбрать картинку из галереи',
                              style: GoogleFonts.geologica(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          onPressed: _isSaving ? null : _save,
                          child: _isSaving
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  'Сохранить изменения',
                                  style: GoogleFonts.geologica(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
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
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: GoogleFonts.geologica(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: Colors.black,
      ),
    );
  }
}

class _KovaInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String? prefixText;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const _KovaInput({
    required this.controller,
    required this.hint,
    this.prefixText,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      onChanged: onChanged,
      style: GoogleFonts.geologica(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: Colors.black,
      ),
      decoration: InputDecoration(
        hintText: hint,
        prefixText: prefixText,
        prefixStyle: GoogleFonts.geologica(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF8E8E93),
        ),
        hintStyle: GoogleFonts.geologica(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF9E9EA8),
        ),
        filled: true,
        fillColor: const Color(0xFFF3F3F6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _BannerModeBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _BannerModeBtn({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.black : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.geologica(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : const Color(0xFF6E6E73),
          ),
        ),
      ),
    );
  }
}
