import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:kova_app/data/mock_store.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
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
      showKovaToast(context, context.tr('invalid_email'));
      return;
    }
    if (pass.length < 6) {
      showKovaToast(context, context.tr('enter_current_pass_6'));
      return;
    }

    setState(() => _savingEmail = true);
    try {
      await MockStore.instance.updateEmailRemote(newEmail, pass);
      if (!mounted) return;
      _emailPasswordController.clear();
      showKovaToast(context, context.tr('email_updated'));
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
      showKovaToast(context, context.tr('enter_current_pass'));
      return;
    }
    if (next.length < 6) {
      showKovaToast(context, context.tr('new_pass_min_6'));
      return;
    }
    if (next != conf) {
      showKovaToast(context, context.tr('passwords_mismatch'));
      return;
    }

    setState(() => _savingPass = true);
    try {
      await MockStore.instance.updatePasswordRemote(cur, next);
      if (!mounted) return;
      _currentPassController.clear();
      _newPassController.clear();
      _confirmPassController.clear();
      showKovaToast(context, context.tr('password_changed'));
    } catch (e) {
      if (mounted) showKovaToast(context, '$e');
    } finally {
      if (mounted) setState(() => _savingPass = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return Scaffold(
      backgroundColor: c.bg,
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
                        context.tr('email_pass_title'),
                        style: GoogleFonts.geologica(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                          color: c.text,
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
                        context.tr('change_email'),
                        style: GoogleFonts.geologica(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: c.text,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _SecurityField(
                        controller: _emailController,
                        hint: 'Email',
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 10),
                      _SecurityField(
                        controller: _emailPasswordController,
                        hint: context.tr('enter_password'),
                        obscure: true,
                      ),
                      const SizedBox(height: 12),
                      _PrimaryButton(
                        label: context.tr('update_email'),
                        loading: _savingEmail,
                        onPressed: _savingEmail ? null : _saveEmail,
                      ),
                      const SizedBox(height: 28),
                      Text(
                        context.tr('change_pass_section'),
                        style: GoogleFonts.geologica(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: c.text,
                        ),
                      ),
                      const SizedBox(height: 10),
                      _SecurityField(
                        controller: _currentPassController,
                        hint: context.tr('enter_password'),
                        obscure: true,
                      ),
                      const SizedBox(height: 10),
                      _SecurityField(
                        controller: _newPassController,
                        hint: context.tr('new_pass_hint'),
                        obscure: true,
                      ),
                      const SizedBox(height: 10),
                      _SecurityField(
                        controller: _confirmPassController,
                        hint: context.tr('new_pass_hint'),
                        obscure: true,
                      ),
                      const SizedBox(height: 12),
                      _PrimaryButton(
                        label: context.tr('update_pass'),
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
    final c = context.kova;
    return TextField(
      controller: controller,
      obscureText: obscure,
      enableSuggestions: !obscure,
      autocorrect: false,
      keyboardType: keyboardType,
      style: GoogleFonts.geologica(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: c.text,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.geologica(
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
          color: c.textMuted,
        ),
        filled: true,
        fillColor: c.inputBg,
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
    final c = context.kova;
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.primaryBtnBg,
          foregroundColor: c.primaryBtnFg,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: onPressed,
        child: loading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: c.primaryBtnFg,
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
