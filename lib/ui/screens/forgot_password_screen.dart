import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';
import 'package:kova_app/ui/widgets/kova_glow_background.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _newPassController = TextEditingController();
  bool _codeSent = false;
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _newPassController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final email = _emailController.text.trim();
    if (!email.contains('@')) {
      showKovaToast(context, context.tr('enter_valid_email'));
      return;
    }
    setState(() => _loading = true);
    try {
      await MockStore.instance.forgotPasswordRemote(email);
      if (!mounted) return;
      setState(() => _codeSent = true);
      showKovaToast(context, context.tr('code_sent_toast'));
    } catch (e) {
      if (mounted) showKovaToast(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    final code = _codeController.text.trim();
    final newPass = _newPassController.text;
    if (code.length != 6 || newPass.length < 6) {
      showKovaToast(context, context.tr('enter_code_and_pass'));
      return;
    }
    setState(() => _loading = true);
    try {
      await MockStore.instance.resetPasswordRemote(
        emailInput: email,
        code: code,
        newPassword: newPass,
      );
      if (!mounted) return;
      showKovaToast(context, context.tr('password_reset_done'));
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showKovaToast(context, '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
                  KovaCircleIconButton(
                    icon: Iconsax.arrow_left_2_copy,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    context.tr('reset_password_title'),
                    style: GoogleFonts.geologica(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: context.kova.text,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              _input(
                controller: _emailController,
                hint: context.tr('enter_email'),
                keyboardType: TextInputType.emailAddress,
              ),
              if (_codeSent) ...[
                const SizedBox(height: 12),
                _input(
                  controller: _codeController,
                  hint: context.tr('code_hint'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _input(
                  controller: _newPassController,
                  hint: context.tr('new_pass_hint'),
                  obscure: true,
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.kova.primaryBtnBg,
                    foregroundColor: context.kova.primaryBtnFg,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: _loading
                      ? null
                      : (_codeSent ? _resetPassword : _sendCode),
                  child: _loading
                      ? SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: context.kova.primaryBtnFg,
                          ),
                        )
                      : Text(
                          _codeSent
                              ? context.tr('change_password')
                              : context.tr('send_code'),
                          style: GoogleFonts.geologica(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _input({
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
        fontSize: 17,
        fontWeight: FontWeight.w500,
        color: context.kova.text,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.geologica(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: context.kova.textMuted,
        ),
        filled: true,
        fillColor: context.kova.inputBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
