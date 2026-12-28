import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../screens/no_internet_screen.dart';
import '../theme.dart';
import 'app_connectivity.dart';

class _LoaderDialog extends StatelessWidget {
  const _LoaderDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: context.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                strokeWidth: 2.8,
                color: AppColors.red,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              context.tr('splash_loading'),
              style: TextStyle(fontSize: 13, color: context.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows a short loader, checks the internet, then opens the page.
/// When the internet is off, the user can retry or continue offline.
Future<void> pushPage(
  BuildContext context,
  WidgetBuilder builder, {
  bool replace = false,
  bool clear = false,
}) async {
  final navigator = Navigator.of(context);

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (_) => const _LoaderDialog(),
  );

  final onlineFuture = AppConnectivity.hasInternet();
  await Future.delayed(const Duration(milliseconds: 280));
  final online = await onlineFuture;

  if (!navigator.mounted) return;
  navigator.pop(); // Close the loader.

  if (!online) {
    final choice = await navigator.push<String>(
      MaterialPageRoute<String>(builder: (_) => const NoInternetScreen()),
    );
    if (!navigator.mounted) return;
    // Back or cancel: do not open the page.
    if (choice == null) return;
  }

  if (!navigator.mounted) return;
  final route = MaterialPageRoute<void>(builder: builder);
  if (clear) {
    navigator.pushAndRemoveUntil(route, (_) => false);
  } else if (replace) {
    navigator.pushReplacement(route);
  } else {
    navigator.push(route);
  }
}
