import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Fondo "ambientado": color base + manchas de luz muy suaves.
class AmbientBackground extends StatelessWidget {
  final Widget child;
  final Color tint;

  const AmbientBackground({
    super.key,
    required this.child,
    this.tint = const Color(0xFF0A84FF),
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: p.bg)),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: LayoutBuilder(
                builder: (context, box) {
                  final s = box.biggest;
                  final r = s.longestSide * 0.62;
                  final a = p.dark ? 0.22 : 0.16;
                  return Stack(
                    children: [
                      Positioned(
                        left: -r * 0.35,
                        top: -r * 0.45,
                        child: _Blob(color: tint, radius: r, alpha: a),
                      ),
                      Positioned(
                        right: -r * 0.5,
                        top: s.height * 0.28,
                        child: _Blob(
                          color: const Color(0xFFBF5AF2),
                          radius: r * 0.8,
                          alpha: p.dark ? 0.12 : 0.09,
                        ),
                      ),
                      Positioned(
                        left: s.width * 0.05,
                        bottom: -r * 0.55,
                        child: _Blob(
                          color: const Color(0xFF30B0C7),
                          radius: r * 0.9,
                          alpha: p.dark ? 0.13 : 0.10,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  final Color color;
  final double radius;
  final double alpha;

  const _Blob({required this.color, required this.radius, required this.alpha});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}
