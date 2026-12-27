import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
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
      showKovaToast(context, 'Введите корректную почту');
      return;
    }
    setState(() => _loading = true);
    try {
      await MockStore.instance.forgotPasswordRemote(email);
      if (!mounted) return;
      setState(() => _codeSent = true);
      showKovaToast(context, 'Код отправлен на почту');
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
      showKovaToast(context, 'Введите 6-значный код и новый пароль от 6 символов');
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
      showKovaToast(context, 'Пароль обновлён, теперь войдите');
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
                    'СБРОС ПАРОЛЯ',
                    style: GoogleFonts.geologica(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              _input(
                controller: _emailController,
                hint: 'Введите почту',
                keyboardType: TextInputType.emailAddress,
              ),
              if (_codeSent) ...[
                const SizedBox(height: 12),
                _input(
                  controller: _codeController,
                  hint: 'Код из письма (6 цифр)',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _input(
                  controller: _newPassController,
                  hint: 'Новый пароль (от 6 символов)',
                  obscure: true,
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: _loading
                      ? null
                      : (_codeSent ? _resetPassword : _sendCode),
                  child: _loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _codeSent ? 'Сменить пароль' : 'Отправить код',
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
        color: Colors.black,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.geologica(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF9E9EA8),
        ),
        filled: true,
        fillColor: const Color(0xFFF3F3F6),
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
