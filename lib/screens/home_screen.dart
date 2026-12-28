import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../data.dart';
import '../data/shops.dart';
import '../services/content_repo.dart';
import '../services/navigation.dart';
import '../services/notification_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/feedback_card.dart';
import 'about_screen.dart';
import 'contact_screen.dart';
import 'feedback_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerController =
      PageController(viewportFraction: 0.92);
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
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: sheetContext.softGold,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: AppColors.gold, size: 19),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: sheetContext.textColor,
                      ),
                    ),
                  ),
                  Icon(CupertinoIcons.chevron_right,
                      size: 16, color: sheetContext.muted),
                ],
              ),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: sheetContext.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          ),
          padding: EdgeInsets.fromLTRB(
              20, 12, 20, 20 + MediaQuery.of(sheetContext).padding.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: sheetContext.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),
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
                widget.onOpenTab(3);
              }),
              item(Icons.rate_review_outlined, context.tr('feedback_title'), () {
                Navigator.pop(sheetContext);
                pushPage(context, (_) => const FeedbackScreen());
              }),
              item(Icons.call_outlined, context.tr('home_menu_contact'), () {
                Navigator.pop(sheetContext);
                pushPage(context, (_) => const ContactScreen());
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
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Row(
              children: [
                CircleIconButton(icon: Icons.menu_rounded, onTap: _showMenu),
                const Expanded(
                  child: Center(child: BarberLogo(fontSize: 22)),
                ),
                ListenableBuilder(
                  listenable: notificationStore,
                  builder: (context, _) {
                    return CircleIconButton(
                      icon: Icons.notifications_none_rounded,
                      badge: notificationStore.unreadCount > 0,
                      onTap: () =>
                          pushPage(context, (_) => const NotificationsScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: Listenable.merge([contentRepo, appState]),
              builder: (context, _) {
                final banners = contentRepo.banners.isEmpty
                    ? defaultBanners
                    : contentRepo.banners;
                final services = contentRepo.services;
                final current = _banner.clamp(0, banners.length - 1);
                final city = cityById(appState.selectedCityId);
                final nearest = nearbyShops(appState.selectedCityId).take(2).toList();
                final userName = appState.userName.isEmpty
                    ? context.tr('guest')
                    : appState.userName.split(' ').first;

                void openBanner(BannerItem banner) {
                  final service = contentRepo.serviceById(banner.serviceId) ??
                      (services.isNotEmpty
                          ? services.first
                          : defaultServices.first);
                  showServiceSheet(context, service);
                }

                return ListView(
                  padding: const EdgeInsets.only(bottom: 28),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr(
                              'home_greeting',
                              namedArgs: {'name': userName},
                            ),
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                              color: context.textColor,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Container(
                                width: 20,
                                height: 2.5,
                                decoration: BoxDecoration(
                                  color: AppColors.gold,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  context.tr('home_tagline'),
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                    color: context.muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 200,
                      child: PageView.builder(
                        controller: _bannerController,
                        itemCount: banners.length,
                        onPageChanged: (value) =>
                            setState(() => _banner = value),
                        itemBuilder: (context, index) {
                          final banner = banners[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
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
                            width: i == current ? 20 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: i == current
                                  ? AppColors.gold
                                  : context.border,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: _QuickAction(
                              icon: Icons.content_cut_rounded,
                              label: context.tr('home_quick_book'),
                              colors: const [
                                Color(0xFFE5383B),
                                Color(0xFFB2171B),
                              ],
                              onTap: () => widget.onOpenTab(1),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _QuickAction(
                              icon: Icons.call_rounded,
                              label: context.tr('home_quick_contact'),
                              colors: const [
                                Color(0xFF2A2A36),
                                Color(0xFF16161D),
                              ],
                              onTap: () => pushPage(
                                  context, (_) => const ContactScreen()),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SectionHeader(
                      title: context.tr('home_nearby_title'),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          for (final shop in nearest)
                            _NearbyShopTile(
                              shop: shop,
                              cityId: city.id,
                              onTap: () => pushPage(
                                  context, (_) => const ContactScreen()),
                            ),
                        ],
                      ),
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
                    const SizedBox(height: 22),
                    SectionHeader(title: context.tr('feedback_title')),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: FeedbackCard(),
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

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 88,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 19),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NearbyShopTile extends StatelessWidget {
  const _NearbyShopTile({
    required this.shop,
    required this.cityId,
    required this.onTap,
  });

  final Barbershop shop;
  final String cityId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shopCity = cityById(shop.cityId);
    final km = shopDistanceKm(shop, cityId);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: context.softGold,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(Icons.storefront_rounded,
                  color: AppColors.gold, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shop.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: context.textColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${shopCity.name(appState.localeCode)} · ${shop.street}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: context.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: context.softRed,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                distanceLabel(km),
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.red,
                ),
              ),
            ),
          ],
        ),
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
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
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
                    Colors.black.withValues(alpha: 0.90),
                    Colors.black.withValues(alpha: 0.50),
                    Colors.black.withValues(alpha: 0.05),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              top: 16,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Text(
                      context.tr('premium_barbershop'),
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    context.tr(banner.title),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    context.tr(banner.accent),
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.red, AppColors.redDeep],
                      ),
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
                            fontWeight: FontWeight.w800,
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
