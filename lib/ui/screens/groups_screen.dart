import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/group_detail_screen.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';
import 'package:kova_app/utils/heic_helper.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  String _selectedSkill = '';
  String _selectedStyle = '';

  static const _styles = [
    '',
    'anime',
    'realism',
    'pixel',
    'concept',
    'sketch',
    '3d',
  ];

  static const _skills = ['', 'beginner', 'intermediate', 'pro'];

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    try {
      await MockStore.instance.fetchGroups(
        styleTag: _selectedStyle.isEmpty ? null : _selectedStyle,
        skillLevel: _selectedSkill.isEmpty ? null : _selectedSkill,
      );
    } catch (_) {}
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
        return context.tr('skill_all');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return ListenableBuilder(
      listenable: MockStore.instance,
      builder: (context, _) {
        final store = MockStore.instance;
        final items = store.groups;

        return SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                    child: Row(
                      children: [
                        Text(
                          context.tr('groups_title'),
                          style: GoogleFonts.geologica(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                            color: c.text,
                          ),
                        ),
                        const Spacer(),
                        KovaCircleIconButton(
                          icon: Iconsax.add_copy,
                          onTap: () async {
                            final created =
                                await Navigator.of(context).push<KovaGroup>(
                              kovaRoute(const CreateGroupScreen()),
                            );
                            if (created != null && context.mounted) {
                              Navigator.of(context).push(
                                kovaRoute(
                                  GroupDetailScreen(groupId: created.id),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _skills.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final skill = _skills[index];
                        final active = _selectedSkill == skill;
                        return _FilterPill(
                          label: _skillLabel(context, skill),
                          active: active,
                          onTap: () {
                            setState(() => _selectedSkill = skill);
                            _loadGroups();
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 34,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _styles.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final style = _styles[index];
                        final active = _selectedStyle == style;
                        return _FilterPill(
                          label: style.isEmpty
                              ? context.tr('style_all')
                              : '#$style',
                          active: active,
                          soft: true,
                          onTap: () {
                            setState(() => _selectedStyle = style);
                            _loadGroups();
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: RefreshIndicator(
                      color: c.accent,
                      onRefresh: _loadGroups,
                      child: store.isLoadingGroups && items.isEmpty
                          ? Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: c.accent,
                              ),
                            )
                          : items.isEmpty
                              ? ListView(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 28,
                                    vertical: 80,
                                  ),
                                  children: [
                                    Center(
                                      child: Container(
                                        width: 64,
                                        height: 64,
                                        decoration: BoxDecoration(
                                          color: c.accentSoft,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Iconsax.people_copy,
                                          size: 28,
                                          color: c.accent,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      context.tr('groups_empty_title'),
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.geologica(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: c.text,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      context.tr('groups_empty_sub'),
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.geologica(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                        color: c.textMuted,
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.separated(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                  itemCount: items.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, index) {
                                    final g = items[index];
                                    return _GroupCard(
                                      group: g,
                                      skillLabel:
                                          _skillLabel(context, g.skillLevel),
                                      onTap: () {
                                        Navigator.of(context).push(
                                          kovaRoute(
                                            GroupDetailScreen(groupId: g.id),
                                          ),
                                        );
                                      },
                                    );
                                  },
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

class _FilterPill extends StatelessWidget {
  final String label;
  final bool active;
  final bool soft;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.active,
    this.soft = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    final bg = active
        ? (soft ? c.accentSoft : c.primaryBtnBg)
        : c.surface;
    final fg = active
        ? (soft ? c.accent : c.primaryBtnFg)
        : c.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.geologica(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  final KovaGroup group;
  final String skillLabel;
  final VoidCallback onTap;

  const _GroupCard({
    required this.group,
    required this.skillLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return Material(
      color: c.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GroupAvatar(
                name: group.name,
                avatarUrl: group.avatarUrl,
                radius: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            group.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.geologica(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: c.text,
                            ),
                          ),
                        ),
                        if (group.isMember)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: c.accentSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              context.tr('joined_badge'),
                              style: GoogleFonts.geologica(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: c.accent,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _MiniBadge(
                          label: '#${group.styleTag}',
                          bg: c.accentSoft,
                          fg: c.accent,
                        ),
                        _MiniBadge(
                          label: skillLabel,
                          bg: c.inputBg,
                          fg: c.textSecondary,
                        ),
                        _MiniBadge(
                          label:
                              '${group.memberCount} ${context.tr('members_short')}',
                          bg: c.inputBg,
                          fg: c.textMuted,
                        ),
                      ],
                    ),
                    if (group.description != null &&
                        group.description!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        group.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.geologica(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: c.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _MiniBadge({
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.geologica(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class GroupAvatar extends StatelessWidget {
  final String name;
  final String? avatarUrl;
  final Uint8List? avatarBytes;
  final double radius;

  const GroupAvatar({
    super.key,
    required this.name,
    this.avatarUrl,
    this.avatarBytes,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    ImageProvider? image;
    if (avatarBytes != null) {
      image = ResizeImage.resizeIfNeeded(128, null, MemoryImage(avatarBytes!));
    } else if (avatarUrl != null && avatarUrl!.isNotEmpty) {
      image = ResizeImage.resizeIfNeeded(128, null, NetworkImage(avatarUrl!));
    }

    final letter = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'G';
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: c.accentSoft,
        borderRadius: BorderRadius.circular(radius * 0.65),
        image: image != null
            ? DecorationImage(image: image, fit: BoxFit.cover)
            : null,
      ),
      child: image == null
          ? Center(
              child: Text(
                letter,
                style: GoogleFonts.geologica(
                  fontSize: radius * 0.85,
                  fontWeight: FontWeight.w900,
                  color: c.accent,
                ),
              ),
            )
          : null,
    );
  }
}

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _styleController = TextEditingController();
  final _picker = ImagePicker();

  Uint8List? _avatarBytes;
  String _skillLevel = 'beginner';
  bool _isSaving = false;

  static const _quickStyles = [
    'anime',
    'realism',
    'pixel',
    'concept',
    'sketch',
    '3d',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _styleController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 92,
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
    setState(() => _avatarBytes = bytes);
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final style = _styleController.text.trim().replaceAll('#', '').toLowerCase();
    if (name.isEmpty || style.isEmpty) {
      showKovaToast(context, context.tr('group_name_style_required'));
      return;
    }

    setState(() => _isSaving = true);
    try {
      final created = await MockStore.instance.createGroupRemote(
        name: name,
        styleTag: style,
        skillLevel: _skillLevel,
        description: _descController.text.trim().isEmpty
            ? null
            : _descController.text.trim(),
        avatarBytes: _avatarBytes,
      );
      if (!mounted) return;
      showKovaToast(context, context.tr('group_created'));
      Navigator.of(context).pop(created);
    } catch (e) {
      if (mounted) showKovaToast(context, '$e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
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
                      KovaCircleIconButton(
                        icon: Iconsax.arrow_left_2_copy,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        context.tr('create_group_title'),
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
                      Center(
                        child: GestureDetector(
                          onTap: _pickAvatar,
                          child: Column(
                            children: [
                              Stack(
                                children: [
                                  GroupAvatar(
                                    name: _nameController.text.isEmpty
                                        ? 'K'
                                        : _nameController.text,
                                    avatarBytes: _avatarBytes,
                                    radius: 40,
                                  ),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: c.primaryBtnBg,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: c.bg,
                                          width: 2,
                                        ),
                                      ),
                                      child: Icon(
                                        Iconsax.camera_copy,
                                        size: 14,
                                        color: c.primaryBtnFg,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                context.tr('group_pick_avatar'),
                                style: GoogleFonts.geologica(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: c.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _FieldLabel(context.tr('group_name_label')),
                      const SizedBox(height: 6),
                      _GroupTextField(
                        controller: _nameController,
                        hint: context.tr('group_name_hint'),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel(context.tr('group_style_label')),
                      const SizedBox(height: 6),
                      _GroupTextField(
                        controller: _styleController,
                        hint: context.tr('group_style_hint'),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _quickStyles.map((s) {
                          final selected = _styleController.text
                                  .trim()
                                  .replaceAll('#', '')
                                  .toLowerCase() ==
                              s;
                          return GestureDetector(
                            onTap: () => setState(() => _styleController.text = s),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: selected ? c.accentSoft : c.surface,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                '#$s',
                                style: GoogleFonts.geologica(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: selected ? c.accent : c.textSecondary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      _FieldLabel(context.tr('group_skill_label')),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: c.inputBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            _SkillSegment(
                              label: context.tr('skill_beginner'),
                              selected: _skillLevel == 'beginner',
                              onTap: () =>
                                  setState(() => _skillLevel = 'beginner'),
                            ),
                            _SkillSegment(
                              label: context.tr('skill_intermediate'),
                              selected: _skillLevel == 'intermediate',
                              onTap: () =>
                                  setState(() => _skillLevel = 'intermediate'),
                            ),
                            _SkillSegment(
                              label: context.tr('skill_pro'),
                              selected: _skillLevel == 'pro',
                              onTap: () => setState(() => _skillLevel = 'pro'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _FieldLabel(context.tr('group_desc_label')),
                      const SizedBox(height: 6),
                      _GroupTextField(
                        controller: _descController,
                        hint: context.tr('group_desc_hint'),
                        maxLines: 3,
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
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.primaryBtnBg,
                          foregroundColor: c.primaryBtnFg,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: _isSaving ? null : _submit,
                        child: _isSaving
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: c.primaryBtnFg,
                                ),
                              )
                            : Text(
                                context.tr('create_group_btn'),
                                style: GoogleFonts.geologica(
                                  fontSize: 15.5,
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

class _SkillSegment extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SkillSegment({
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
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? c.bg : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.geologica(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? c.text : c.textMuted,
              ),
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
        color: context.kova.text,
      ),
    );
  }
}

class _GroupTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  const _GroupTextField({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return TextField(
      controller: controller,
      maxLines: maxLines,
      onChanged: onChanged,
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
