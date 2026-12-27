import 'package:delightful_toast/delight_toast.dart';
import 'package:delightful_toast/toast/components/toast_card.dart';
import 'package:delightful_toast/toast/utils/enums.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/screens/forgot_password_screen.dart';
import 'package:kova_app/ui/screens/main_shell.dart';
import 'package:kova_app/ui/widgets/kova_glow_background.dart';
import 'package:kova_app/ui/widgets/kova_route.dart';

class AuthScreen extends StatefulWidget {
  final Future<void> Function(String email, String password)? onLogin;
  final Future<void> Function(String username, String email, String password)?
      onRegister;

  const AuthScreen({
    super.key,
    this.onLogin,
    this.onRegister,
  });

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isLogin = true;
  bool _isLoading = false;

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
    });
  }

  void _showToast(String message) {
    DelightToastBar(
      position: DelightSnackbarPosition.top,
      autoDismiss: true,
      snackbarDuration: const Duration(milliseconds: 2800),
      animationDuration: const Duration(milliseconds: 350),
      builder: (context) => ToastCard(
        color: Colors.white,
        leading: const Icon(
          Icons.info_outline_rounded,
          color: Color(0xFF7B61FF),
          size: 24,
        ),
        title: Text(
          message,
          style: GoogleFonts.geologica(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1625),
          ),
        ),
      ),
    ).show(context);
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final username = _usernameController.text.trim();

    if (email.isEmpty ||
        password.length < 6 ||
        (!_isLogin && username.isEmpty)) {
      _showToast('Fill all fields (password min 6 chars)');
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (_isLogin) {
        if (widget.onLogin != null) {
          await widget.onLogin!(email, password);
        } else {
          await MockStore.instance.login(email, password);
        }
      } else {
        if (widget.onRegister != null) {
          await widget.onRegister!(username, email, password);
        } else {
          await MockStore.instance.register(username, email, password);
        }
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(kovaRoute(const MainShell()));
    } catch (e) {
      if (!mounted) return;
      _showToast(e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      enableSuggestions: !obscure,
      autocorrect: false,
      keyboardType: keyboardType,
      style: GoogleFonts.geologica(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: Colors.black,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.geologica(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF9E9EA8),
        ),
        filled: true,
        fillColor: const Color(0xFFF3F3F6),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildButton({
    required String label,
    required VoidCallback? onPressed,
    bool loading = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.black54,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        onPressed: onPressed,
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: GoogleFonts.geologica(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: KovaGlowBackground(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFF4F1FF), Color(0xFFE5DEFF)],
                      ),
                    ),
                    child: Text(
                      'K.',
                      style: GoogleFonts.geologica(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF1A1625),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    _isLogin
                        ? context.tr('login_title')
                        : context.tr('register_title'),
                    style: GoogleFonts.geologica(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: Column(
                  children: [
                    if (!_isLogin) ...[
                      _buildInput(
                        controller: _usernameController,
                        hint: context.tr('enter_username'),
                      ),
                      const SizedBox(height: 12),
                    ],
                    _buildInput(
                      controller: _emailController,
                      hint: context.tr('enter_email'),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    _buildInput(
                      controller: _passwordController,
                      hint: context.tr('enter_password'),
                      obscure: true,
                    ),
                    const SizedBox(height: 16),
                    _buildButton(
                      label: _isLogin
                          ? context.tr('login_btn')
                          : context.tr('create_account'),
                      onPressed: _isLoading ? null : _submit,
                      loading: _isLoading,
                    ),
                    if (_isLogin) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _isLoading
                              ? null
                              : () {
                                  Navigator.of(context).push(
                                    kovaRoute(const ForgotPasswordScreen()),
                                  );
                                },
                          child: Text(
                            context.tr('forgot_password'),
                            style: GoogleFonts.geologica(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF7B61FF),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const Spacer(),

              Text(
                _isLogin
                    ? context.tr('no_account')
                    : context.tr('has_account'),
                style: GoogleFonts.geologica(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              _buildButton(
                label: _isLogin
                    ? context.tr('register_btn')
                    : context.tr('login_btn'),
                onPressed: _isLoading ? null : _toggleMode,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
