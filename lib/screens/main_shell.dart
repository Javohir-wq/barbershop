import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'blog_screen.dart';
import 'chat_list_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'services_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  late final List<Widget> _pages = [
    HomeScreen(onOpenTab: _openTab),
    const ServicesScreen(),
    const ChatListScreen(),
    const BlogScreen(),
    const ProfileScreen(),
  ];

  static const _items = [
    (icon: CupertinoIcons.house, active: CupertinoIcons.house_fill, label: 'nav_home'),
    (icon: CupertinoIcons.scissors, active: CupertinoIcons.scissors, label: 'nav_services'),
    (icon: CupertinoIcons.chat_bubble_2, active: CupertinoIcons.chat_bubble_2_fill, label: 'nav_chat'),
    (icon: CupertinoIcons.doc_text, active: CupertinoIcons.doc_text_fill, label: 'nav_blog'),
    (icon: CupertinoIcons.person, active: CupertinoIcons.person_fill, label: 'nav_profile'),
  ];

  void _openTab(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            decoration: BoxDecoration(
              color: context.barFill,
              border: Border(
                top: BorderSide(
                  color: context.border.withValues(alpha: 0.7),
                  width: 0.5,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 52,
                child: Row(
                  children: [
                    for (var i = 0; i < _items.length; i++)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _openTab(i),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                i == _index
                                    ? _items[i].active
                                    : _items[i].icon,
                                size: 24,
                                color: i == _index
                                    ? AppColors.red
                                    : context.muted,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                context.tr(_items[i].label),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: -0.1,
                                  color: i == _index
                                      ? AppColors.red
                                      : context.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
