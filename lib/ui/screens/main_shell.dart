import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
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
  // Индексы в IndexedStack: 0 = Feed, 1 = Saved, 2 = Profile
  late int _stackIndex;

  // Индекс в нижней панели: 0 = Feed, 1 = Publish, 2 = Saved, 3 = Profile
  int get _navIndex {
    if (_stackIndex == 0) return 0;
    if (_stackIndex == 1) return 2;
    return 3;
  }

  @override
  void initState() {
    super.initState();
    _stackIndex = widget.initialTab;
  }

  void _onNavTap(int index) {
    if (index == 1) {
      Navigator.of(context).push(
        kovaRoute(
          PublishGalleryPickerScreen(
            onPublish: (payload) async {
              try {
                await MockStore.instance.publishArtworkRemote(payload);
                if (mounted) {
                  showKovaToast(context, 'Арт опубликован');
                }
              } catch (e) {
                if (mounted) {
                  showKovaToast(context, 'Ошибка публикации: $e');
                }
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
      } else if (index == 2) {
        _stackIndex = 1;
      } else if (index == 3) {
        _stackIndex = 2;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: _stackIndex,
        children: const [
          FeedScreen(),
          SavedScreen(),
          ProfileView(isOwnProfile: true),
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
    final icons = [
      Iconsax.home_2_copy,
      Iconsax.camera_copy,
      Iconsax.bookmark_2_copy,
      Iconsax.profile_circle_copy,
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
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
                      color: active ? Colors.black : const Color(0xFFB5B5BD),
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
