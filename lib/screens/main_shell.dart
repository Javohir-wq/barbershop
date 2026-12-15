import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'blog_screen.dart';
import 'contact_screen.dart';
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
    const BlogScreen(),
    const ContactScreen(),
    const ProfileScreen(),
  ];

  static const _items = [
    (icon: Icons.home_rounded, label: 'nav_home'),
    (icon: Icons.grid_view_rounded, label: 'nav_services'),
    (icon: Icons.article_outlined, label: 'nav_blog'),
    (icon: Icons.call_outlined, label: 'nav_contact'),
    (icon: Icons.person_outline_rounded, label: 'nav_profile'),
  ];

  void _openTab(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.card,
          border: Border(top: BorderSide(color: context.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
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
                            _items[i].icon,
                            size: 22,
                            color: i == _index ? AppColors.red : context.muted,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.tr(_items[i].label),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight:
                                  i == _index ? FontWeight.w700 : FontWeight.w500,
                              color: i == _index ? AppColors.red : context.muted,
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
    );
  }
}
