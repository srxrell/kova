import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kova_app/l10n/kova_l10n.dart';
import 'package:kova_app/providers/theme_provider.dart';
import 'package:kova_app/ui/widgets/kova_glow_background.dart';

class WelcomeScreen extends StatelessWidget {
  final VoidCallback onStart;

  const WelcomeScreen({super.key, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    return Scaffold(
      body: KovaGlowBackground(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            children: [
              const Spacer(),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: GoogleFonts.geologica(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: c.text,
                    height: 1.25,
                    letterSpacing: -0.5,
                  ),
                  children: [
                    TextSpan(text: context.tr('welcome_prefix')),
                    TextSpan(
                      text: 'KOVA',
                      style: TextStyle(color: c.accent),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: c.primaryBtnBg,
                    foregroundColor: c.primaryBtnFg,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: onStart,
                  child: Text(
                    context.tr('start'),
                    style: const TextStyle(
                      fontSize: 16,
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
