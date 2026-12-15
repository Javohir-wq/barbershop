import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../services/app_connectivity.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Shown when the internet check fails before opening a page.
/// Pops with 'retry', 'continue' or null (back).
class NoInternetScreen extends StatefulWidget {
  const NoInternetScreen({super.key});

  @override
  State<NoInternetScreen> createState() => _NoInternetScreenState();
}

class _NoInternetScreenState extends State<NoInternetScreen> {
  bool _checking = false;
  bool _stillOffline = false;

  Future<void> _retry() async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _stillOffline = false;
    });
    final online = await AppConnectivity.hasInternet();
    if (!mounted) return;
    setState(() => _checking = false);
    if (online) {
      Navigator.of(context).pop('retry');
    } else {
      setState(() => _stillOffline = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: AppColors.red.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.wifi_off_rounded,
                            color: AppColors.red, size: 42),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        context.tr('no_internet_title'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: context.textColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        context.tr('no_internet_text'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: context.muted,
                        ),
                      ),
                      if (_stillOffline) ...[
                        const SizedBox(height: 14),
                        Text(
                          context.tr('still_offline'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.red,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              RedButton(
                label: context.tr('retry'),
                onTap: _checking ? null : _retry,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop('continue'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.textColor,
                    side: BorderSide(color: context.border),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    context.tr('continue_offline'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
