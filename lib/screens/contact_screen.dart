import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/common.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  void _show(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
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
                  title: '+998 90 123 45 67',
                  subtitle: context.tr('contact_call_sub'),
                  onTap: () => _show(
                    context,
                    "${context.tr('contact_call_sub')}: +998 90 123 45 67",
                  ),
                ),
                _ContactCard(
                  icon: Icons.location_on_rounded,
                  title: 'Kitob tumani,',
                  subtitle: 'Qashqadaryo',
                  onTap: () => _show(
                    context,
                    "${context.tr('contact_address_sub')}: Kitob tumani, Qashqadaryo",
                  ),
                ),
                _ContactCard(
                  icon: Icons.mail_rounded,
                  title: 'barbershop@gmail.com',
                  subtitle: context.tr('contact_email_sub'),
                  onTap: () => _show(
                    context,
                    "${context.tr('contact_email_sub')}: barbershop@gmail.com",
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _SocialIcon(
                      icon: Icons.send_rounded,
                      onTap: () => _show(context, 'Telegram: @barbershop'),
                    ),
                    const SizedBox(width: 14),
                    _SocialIcon(
                      icon: Icons.camera_alt_outlined,
                      onTap: () => _show(context, 'Instagram: @barbershop'),
                    ),
                    const SizedBox(width: 14),
                    _SocialIcon(
                      icon: Icons.play_circle_outline_rounded,
                      onTap: () => _show(context, 'YouTube: Barbershop'),
                    ),
                    const SizedBox(width: 14),
                    _SocialIcon(
                      icon: Icons.music_note_rounded,
                      onTap: () => _show(context, 'TikTok: @barbershop'),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    height: 170,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: context.isDark
                                  ? const [
                                      Color(0xFF1B2430),
                                      Color(0xFF10161E),
                                    ]
                                  : const [
                                      Color(0xFFDDE7F0),
                                      Color(0xFFBFD0DE),
                                    ],
                            ),
                          ),
                        ),
                        CustomPaint(painter: _MapGridPainter(context.border)),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.location_on_rounded,
                                  color: AppColors.red, size: 46),
                              const SizedBox(height: 4),
                              Text(
                                'Barbershop',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: context.textColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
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

class _MapGridPainter extends CustomPainter {
  _MapGridPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..strokeWidth = 1.2;
    for (var x = 0.0; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x + 40, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += 34) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y - 20), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) =>
      oldDelegate.color != color;
}
