import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../data.dart';
import '../services/content_repo.dart';
import '../services/navigation.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerController = PageController(viewportFraction: 0.94);
  int _banner = 0;

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  void _showMenu() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        Widget item(IconData icon, String title, VoidCallback onTap) {
          return GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Row(
                children: [
                  Icon(icon, color: AppColors.red, size: 21),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: sheetContext.textColor,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: sheetContext.muted),
                ],
              ),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: sheetContext.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.fromLTRB(
              20, 12, 20, 20 + MediaQuery.of(sheetContext).padding.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: sheetContext.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              item(Icons.info_outline_rounded, context.tr('home_menu_about'), () {
                Navigator.pop(sheetContext);
                pushPage(context, (_) => const AboutScreen());
              }),
              item(Icons.grid_view_rounded, context.tr('home_menu_services'), () {
                Navigator.pop(sheetContext);
                widget.onOpenTab(1);
              }),
              item(Icons.article_outlined, context.tr('home_menu_blog'), () {
                Navigator.pop(sheetContext);
                widget.onOpenTab(2);
              }),
              item(Icons.call_outlined, context.tr('home_menu_contact'), () {
                Navigator.pop(sheetContext);
                widget.onOpenTab(3);
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                CircleIconButton(icon: Icons.menu_rounded, onTap: _showMenu),
                const Expanded(
                  child: Center(child: BarberLogo(fontSize: 22)),
                ),
                CircleIconButton(
                  icon: Icons.notifications_none_rounded,
                  badge: true,
                  onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(context.tr('no_notifications')),
                      backgroundColor: AppColors.red,
                      behavior: SnackBarBehavior.floating,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: contentRepo,
              builder: (context, _) {
                final banners = contentRepo.banners.isEmpty
                    ? defaultBanners
                    : contentRepo.banners;
                final services = contentRepo.services;
                final current = _banner.clamp(0, banners.length - 1);

                void openBanner(BannerItem banner) {
                  final service =
                      contentRepo.serviceById(banner.serviceId) ??
                          (services.isNotEmpty
                              ? services.first
                              : defaultServices.first);
                  showServiceSheet(context, service);
                }

                return ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    const SizedBox(height: 6),
                    SizedBox(
                      height: 190,
                      child: PageView.builder(
                        controller: _bannerController,
                        itemCount: banners.length,
                        onPageChanged: (value) =>
                            setState(() => _banner = value),
                        itemBuilder: (context, index) {
                          final banner = banners[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: _BannerCard(
                              banner: banner,
                              onTap: () => openBanner(banner),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < banners.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == current ? 18 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color:
                                  i == current ? AppColors.red : context.border,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SectionHeader(
                      title: context.tr('nav_services'),
                      action: context.tr('see_all'),
                      onAction: () => widget.onOpenTab(1),
                    ),
                    if (services.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: Text(
                            context.tr('admin_empty'),
                            style: TextStyle(color: context.muted, fontSize: 14),
                          ),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemCount: services.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.92,
                          ),
                          itemBuilder: (context, index) {
                            final service = services[index];
                            return ServiceGridCard(
                              service: service,
                              onTap: () => showServiceSheet(context, service),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.banner, required this.onTap});

  final BannerItem banner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppImage(path: banner.image),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.black.withValues(alpha: 0.88),
                    Colors.black.withValues(alpha: 0.45),
                    Colors.black.withValues(alpha: 0.05),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    banner.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  Text(
                    banner.accent,
                    style: const TextStyle(
                      color: AppColors.red,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.tr('details'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(Icons.arrow_forward_rounded,
                            color: Colors.white, size: 14),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
