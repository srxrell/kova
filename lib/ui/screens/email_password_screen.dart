import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/ui/widgets/kova_common.dart';

class EmailPasswordScreen extends StatefulWidget {
  const EmailPasswordScreen({super.key});

  @override
  State<EmailPasswordScreen> createState() => _EmailPasswordScreenState();
}

class _EmailPasswordScreenState extends State<EmailPasswordScreen> {
  late final TextEditingController _emailController;
  final TextEditingController _emailPasswordController = TextEditingController();

  final TextEditingController _currentPassController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  bool _savingEmail = false;
  bool _savingPass = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: MockStore.instance.email);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _emailPasswordController.dispose();
    _currentPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _saveEmail() async {
    final newEmail = _emailController.text.trim();
    final pass = _emailPasswordController.text;
    if (!newEmail.contains('@') || !newEmail.contains('.')) {
      showKovaToast(context, 'Введите корректный адрес почты');
      return;
    }
    if (pass.length < 6) {
      showKovaToast(context, 'Введите текущий пароль (от 6 символов)');
      return;
    }

    setState(() => _savingEmail = true);
    try {
      await MockStore.instance.updateEmailRemote(newEmail, pass);
      if (!mounted) return;
      _emailPasswordController.clear();
      showKovaToast(context, 'Почта обновлена');
    } catch (e) {
      if (mounted) showKovaToast(context, '$e');
    } finally {
      if (mounted) setState(() => _savingEmail = false);
    }
  }

  Future<void> _savePassword() async {
    final cur = _currentPassController.text;
    final next = _newPassController.text;
    final conf = _confirmPassController.text;
    if (cur.length < 6) {
      showKovaToast(context, 'Введите текущий пароль');
      return;
    }
    if (next.length < 6) {
      showKovaToast(context, 'Новый пароль должен быть от 6 символов');
      return;
    }
    if (next != conf) {
      showKovaToast(context, 'Пароли не совпадают');
      return;
    }

    setState(() => _savingPass = true);
    try {
      await MockStore.instance.updatePasswordRemote(cur, next);
      if (!mounted) return;
      _currentPassController.clear();
      _newPassController.clear();
      _confirmPassController.clear();
      showKovaToast(context, 'Пароль успешно изменён');
    } catch (e) {
      if (mounted) showKovaToast(context, '$e');
    } finally {
      if (mounted) setState(() => _savingPass = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: Row(
                    children: [
                      KovaCircleIconButton(
                        icon: Iconsax.arrow_left_2_copy,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'ПОЧТА И ПАРОЛЬ',
                        style: GoogleFonts.geologica(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: [
                      Text(
                        'Смена почты',
                        style: GoogleFonts.geologica(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _SecurityField(
                        controller: _emailController,
                        hint: 'Новая почта',
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 10),
                      _SecurityField(
                        controller: _emailPasswordController,
                        hint: 'Текущий пароль для подтверждения',
                        obscure: true,
                      ),
                      const SizedBox(height: 12),
                      _PrimaryButton(
                        label: 'Обновить почту',
                        loading: _savingEmail,
                        onPressed: _savingEmail ? null : _saveEmail,
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Смена пароля',
                        style: GoogleFonts.geologica(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _SecurityField(
                        controller: _currentPassController,
                        hint: 'Текущий пароль',
                        obscure: true,
                      ),
                      const SizedBox(height: 10),
                      _SecurityField(
                        controller: _newPassController,
                        hint: 'Новый пароль (от 6 символов)',
                        obscure: true,
                      ),
                      const SizedBox(height: 10),
                      _SecurityField(
                        controller: _confirmPassController,
                        hint: 'Повторите новый пароль',
                        obscure: true,
                      ),
                      const SizedBox(height: 12),
                      _PrimaryButton(
                        label: 'Изменить пароль',
                        loading: _savingPass,
                        onPressed: _savingPass ? null : _savePassword,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SecurityField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final TextInputType keyboardType;

  const _SecurityField({
    required this.controller,
    required this.hint,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      enableSuggestions: !obscure,
      autocorrect: false,
      keyboardType: keyboardType,
      style: GoogleFonts.geologica(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: Colors.black,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.geologica(
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF9E9EA8),
        ),
        filled: true,
        fillColor: const Color(0xFFF3F3F6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: onPressed,
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: GoogleFonts.geologica(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
