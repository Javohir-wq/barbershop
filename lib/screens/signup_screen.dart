import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/navigation.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'login_screen.dart';
import 'main_shell.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _auth = AuthService();
  bool _obscure = true;
  bool _busy = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (_busy) return;
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (name.isEmpty ||
        email.isEmpty ||
        phone.isEmpty ||
        password.isEmpty ||
        confirm.isEmpty) {
      showAuthError(context, 'err_fields');
      return;
    }
    if (!AuthService.isValidPhone(phone)) {
      showAuthError(context, 'err_phone_invalid');
      return;
    }
    if (!AuthService.isValidEmail(email)) {
      showAuthError(context, 'err_email_invalid');
      return;
    }
    if (password.length < 6) {
      showAuthError(context, 'err_short_password');
      return;
    }
    if (password != confirm) {
      showAuthError(context, 'err_passwords_match');
      return;
    }

    setState(() => _busy = true);
    final error = await _auth.signUp(name, email, password, phone: phone);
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
    final strength = AuthService.passwordStrength(_passwordController.text);
    final strengthColor = switch (strength) {
      0 => Colors.orange,
      1 => Colors.amber,
      _ => Colors.green,
    };
    final strengthKey = switch (strength) {
      0 => 'strength_weak',
      1 => 'strength_medium',
      _ => 'strength_strong',
    };

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: CircleIconButton(
                  icon: CupertinoIcons.back,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                context.tr('signup_title'),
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
                context.tr('signup_subtitle'),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: context.muted),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _nameController,
                style: TextStyle(color: context.textColor, fontSize: 14),
                cursorColor: AppColors.red,
                decoration: authFieldDecoration(
                  context,
                  hint: context.tr('name_hint'),
                  icon: Icons.person_outline_rounded,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(color: context.textColor, fontSize: 14),
                cursorColor: AppColors.red,
                decoration: authFieldDecoration(
                  context,
                  hint: context.tr('email_hint'),
                  icon: Icons.mail_outline_rounded,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: TextStyle(color: context.textColor, fontSize: 14),
                cursorColor: AppColors.red,
                decoration: authFieldDecoration(
                  context,
                  hint: context.tr('phone_hint'),
                  icon: Icons.phone_outlined,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _passwordController,
                obscureText: _obscure,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: context.textColor, fontSize: 14),
                cursorColor: AppColors.red,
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
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        for (var i = 0; i < 3; i++) ...[
                          Expanded(
                            child: Container(
                              height: 5,
                              decoration: BoxDecoration(
                                color: _passwordController.text.isEmpty
                                    ? context.border
                                    : (i <= strength
                                        ? strengthColor
                                        : context.border),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                          if (i < 2) const SizedBox(width: 5),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _passwordController.text.isEmpty
                        ? context.tr('password_strength')
                        : context.tr(strengthKey),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _passwordController.text.isEmpty
                          ? context.muted
                          : strengthColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _confirmController,
                obscureText: _obscure,
                style: TextStyle(color: context.textColor, fontSize: 14),
                cursorColor: AppColors.red,
                onSubmitted: (_) => _signup(),
                decoration: authFieldDecoration(
                  context,
                  hint: context.tr('confirm_hint'),
                  icon: Icons.lock_outline_rounded,
                ),
              ),
              const SizedBox(height: 22),
              RedButton(
                label: context.tr('signup_btn'),
                onTap: _busy ? null : _signup,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${context.tr('have_account')} ',
                    style: TextStyle(fontSize: 13, color: context.muted),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Text(
                      context.tr('login_link'),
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
    );
  }
}
