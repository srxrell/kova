import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/groups_screen.dart';
import 'package:kova_app/ui/screens/homepage.dart';
import 'package:kova_app/ui/screens/profile_view.dart';
import 'package:kova_app/ui/screens/publish_art.dart';
import 'package:kova_app/ui/screens/saved.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';

class MainShell extends StatefulWidget {
  final int initialTab;

  const MainShell({super.key, this.initialTab = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {

  late int _stackIndex;
  late final Set<int> _visitedTabs;

  int get _navIndex {
    if (_stackIndex == 0) return 0;
    if (_stackIndex == 1) return 1;
    if (_stackIndex == 2) return 3;
    return 4;
  }

  @override
  void initState() {
    super.initState();
    _stackIndex = widget.initialTab;
    _visitedTabs = {_stackIndex};
  }

  void _onNavTap(int index) {
    if (index == 2) {
      Navigator.of(context).push(
        kovaRoute(
          PublishGalleryPickerScreen(
            onPublish: (payload) async {
              try {
                await MockStore.instance.publishArtworkRemote(payload);
                if (mounted) {
                  showKovaToast(context, context.tr('art_published_short'));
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
      return;
    }

    setState(() {
      if (index == 0) {
        _stackIndex = 0;
      } else if (index == 1) {
        _stackIndex = 1;
      } else if (index == 3) {
        _stackIndex = 2;
      } else if (index == 4) {
        _stackIndex = 3;
      }
      _visitedTabs.add(_stackIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.kova.bg,
      body: IndexedStack(
        index: _stackIndex,
        children: [
          _visitedTabs.contains(0)
              ? const FeedScreen()
              : const SizedBox.shrink(),
          _visitedTabs.contains(1)
              ? const GroupsScreen()
              : const SizedBox.shrink(),
          _visitedTabs.contains(2)
              ? const SavedScreen()
              : const SizedBox.shrink(),
          _visitedTabs.contains(3)
              ? const ProfileView(isOwnProfile: true)
              : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: _MainBottomNavBar(
        selectedIndex: _navIndex,
        onTap: _onNavTap,
      ),
    );
  }
}

class _MainBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _MainBottomNavBar({
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    final icons = [
      Iconsax.home_2_copy,
      Iconsax.people_copy,
      Iconsax.camera_copy,
      Iconsax.bookmark_2_copy,
      Iconsax.profile_circle_copy,
    ];

    return Container(
      decoration: BoxDecoration(
        color: c.bg,
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SizedBox(
              height: 64,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(icons.length, (i) {
                  final active = i == selectedIndex;
                  return IconButton(
                    onPressed: () => onTap(i),
                    icon: Icon(
                      icons[i],
                      size: 25,
                      color: active ? c.text : c.textMuted,
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
