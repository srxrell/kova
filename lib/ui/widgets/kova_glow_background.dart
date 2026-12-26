import 'package:flutter/material.dart';

class KovaGlowBackground extends StatelessWidget {
  final Widget child;

  const KovaGlowBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        gradient: RadialGradient(
          center: Alignment(-0.85, -0.9),
          radius: 0.9,
          colors: [Color(0xFFDCD3FF), Color(0x00FFFFFF)],
        ),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.85, 0.95),
            radius: 0.95,
            colors: [Color(0xFFE6DCFF), Color(0x00FFFFFF)],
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
