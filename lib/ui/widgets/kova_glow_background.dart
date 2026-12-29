import 'package:flutter/material.dart';
import 'package:kova_app/providers/theme_provider.dart';

class KovaGlowBackground extends StatelessWidget {
  final Widget child;

  const KovaGlowBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final c = context.kova;
    final topGlow = c.isDark ? const Color(0xFF231D3D) : const Color(0xFFDCD3FF);
    final bottomGlow = c.isDark ? const Color(0xFF1D1833) : const Color(0xFFE6DCFF);
    final transparentBg = c.bg.withValues(alpha: 0);

    return Container(
      decoration: BoxDecoration(
        color: c.bg,
        gradient: RadialGradient(
          center: const Alignment(-0.85, -0.9),
          radius: 0.9,
          colors: [topGlow, transparentBg],
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.85, 0.95),
            radius: 0.95,
            colors: [bottomGlow, transparentBg],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
