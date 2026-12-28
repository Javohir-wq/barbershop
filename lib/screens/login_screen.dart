import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/navigation.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'main_shell.dart';
import 'signup_screen.dart';

InputDecoration authFieldDecoration(
  BuildContext context, {
  required String hint,
  required IconData icon,
  Widget? suffix,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: context.muted, fontSize: 15),
    filled: true,
    fillColor: context.card,
    prefixIcon: Icon(icon, color: context.muted, size: 20),
    suffixIcon: suffix,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: context.border, width: 0.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.red, width: 1.4),
    ),
  );
}

void showAuthError(BuildContext context, String key) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(context.tr(key)),
      backgroundColor: AppColors.red,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = AuthService();
  bool _obscure = true;
  bool _busy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_busy) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      showAuthError(context, 'err_fields');
      return;
    }
    setState(() => _busy = true);
    final error = await _auth.signIn(email, password);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      showAuthError(context, error);
      return;
    }
    pushPage(context, (_) => const MainShell(), clear: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -120,
            right: -90,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.red.withValues(alpha: context.isDark ? 0.16 : 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withValues(alpha: context.isDark ? 0.12 : 0.14),
              ),
            ),
          ),
          SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 44, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: BarberLogo(fontSize: 52)),
              const SizedBox(height: 26),
              Text(
                context.tr('login_title'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: context.textColor,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.tr('login_subtitle'),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: context.muted),
              ),
              const SizedBox(height: 26),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(color: context.textColor, fontSize: 14),
                cursorColor: AppColors.red,
                decoration: authFieldDecoration(
                  context,
                  hint: context.tr('login_id_hint'),
                  icon: Icons.person_outline_rounded,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _passwordController,
                obscureText: _obscure,
                style: TextStyle(color: context.textColor, fontSize: 14),
                cursorColor: AppColors.red,
                onSubmitted: (_) => _login(),
                decoration: authFieldDecoration(
                  context,
                  hint: context.tr('password_hint'),
                  icon: Icons.lock_outline_rounded,
                  suffix: IconButton(
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: context.muted,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              RedButton(
                label: context.tr('login_btn'),
                onTap: _busy ? null : _login,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${context.tr('no_account')} ',
                    style: TextStyle(fontSize: 13, color: context.muted),
                  ),
                  GestureDetector(
                    onTap: () => pushPage(context, (_) => const SignupScreen()),
                    child: Text(
                      context.tr('signup_link'),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
          ),
        ],
      ),
    );
  }
}
