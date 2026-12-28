import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/contact_store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  Future<void> _launch(BuildContext context, Uri uri) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(uri.toString()),
            backgroundColor: AppColors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(uri.toString()),
            backgroundColor: AppColors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  String _handle(String value) => value.trim().replaceFirst(RegExp(r'^@'), '');

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: contactStore,
        builder: (context, _) {
          final info = contactStore.info;
          return Column(
            children: [
              ScreenHeader(
                title: context.tr('contact_title'),
                onBack: Navigator.canPop(context)
                    ? () => Navigator.of(context).pop()
                    : null,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    _ContactCard(
                      icon: Icons.call_rounded,
                      title: info.phone,
                      subtitle: context.tr('contact_call_sub'),
                      onTap: () => _launch(
                        context,
                        Uri.parse('tel:${info.phone.replaceAll(' ', '')}'),
                      ),
                    ),
                    _ContactCard(
                      icon: Icons.location_on_rounded,
                      title: context.tr(info.address),
                      subtitle: context.tr('contact_address_sub'),
                      onTap: () => _launch(
                        context,
                        Uri.parse(
                          'https://yandex.com/maps/?text=${Uri.encodeComponent(info.mapQuery)}',
                        ),
                      ),
                    ),
                    _ContactCard(
                      icon: Icons.mail_rounded,
                      title: info.email,
                      subtitle: context.tr('contact_email_sub'),
                      onTap: () => _launch(
                        context,
                        Uri.parse('mailto:${info.email}'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _SocialIcon(
                          icon: Icons.send_rounded,
                          onTap: () {
                            final handle = _handle(info.telegram);
                            _launch(
                              context,
                              Uri.parse('https://t.me/$handle'),
                            );
                          },
                        ),
                        const SizedBox(width: 14),
                        _SocialIcon(
                          icon: Icons.camera_alt_outlined,
                          onTap: () {
                            final handle = _handle(info.instagram);
                            _launch(
                              context,
                              Uri.parse('https://instagram.com/$handle'),
                            );
                          },
                        ),
                        const SizedBox(width: 14),
                        _SocialIcon(
                          icon: Icons.play_circle_outline_rounded,
                          onTap: () {
                            final handle = _handle(info.youtube);
                            _launch(
                              context,
                              Uri.parse('https://youtube.com/@$handle'),
                            );
                          },
                        ),
                        const SizedBox(width: 14),
                        _SocialIcon(
                          icon: Icons.music_note_rounded,
                          onTap: () {
                            final handle = _handle(info.tiktok);
                            _launch(
                              context,
                              Uri.parse('https://tiktok.com/@$handle'),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: context.border),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.red,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white, size: 21),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: context.textColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: context.muted),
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

class _SocialIcon extends StatelessWidget {
  const _SocialIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: context.card,
          shape: BoxShape.circle,
          border: Border.all(color: context.border),
        ),
        child: Icon(icon, color: context.textColor, size: 21),
      ),
    );
  }
}
