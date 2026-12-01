import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Margen horizontal para centrar el contenido en pantallas anchas.
double contentPad(double width, double maxWidth) =>
    math.max(20.0, (width - maxWidth) / 2);

/// Centra un sliver con un ancho máximo.
class SliverCentered extends StatelessWidget {
  final double maxWidth;
  final Widget sliver;

  const SliverCentered({super.key, this.maxWidth = 720, required this.sliver});

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final pad = contentPad(constraints.crossAxisExtent, maxWidth);
        return SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          sliver: sliver,
        );
      },
    );
  }
}

/// Encabezado con efecto vidrio y título grande que se colapsa al desplazar.
class GlassHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String title;
  final String? subtitle;
  final double top;
  final Widget? leading;
  final List<Widget> actions;
  final double maxWidth;
  final Color? subtitleColor;

  GlassHeaderDelegate({
    required this.title,
    required this.top,
    this.subtitle,
    this.leading,
    this.actions = const [],
    this.maxWidth = 720,
    this.subtitleColor,
  });

  static const double _bar = 56;

  double get _large => subtitle == null ? 58 : 82;

  @override
  double get minExtent => top + _bar;

  @override
  double get maxExtent => top + _bar + _large;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final p = Pal.of(context);
    final range = maxExtent - minExtent;
    final t = (shrinkOffset / range).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, box) {
        final pad = contentPad(box.maxWidth, maxWidth);
        final edge = math.max(8.0, pad - 8);
        return ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: p.bg.withValues(alpha: 0.30 + 0.50 * t),
                border: Border(
                  bottom: BorderSide(
                    color: Color.lerp(Colors.transparent, p.line, t)!,
                    width: 0.5,
                  ),
                ),
              ),
              child: Stack(
                children: [
                  // Barra superior (botones + título pequeño)
                  Positioned(
                    top: top,
                    left: edge,
                    right: edge,
                    height: _bar,
                    child: Row(
                      children: [
                        SizedBox(
                          width: 48,
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: leading,
                          ),
                        ),
                        Expanded(
                          child: Opacity(
                            opacity: t,
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: p.navTitle,
                            ),
                          ),
                        ),
                        Row(mainAxisSize: MainAxisSize.min, children: actions),
                      ],
                    ),
                  ),
                  // Título grande
                  Positioned(
                    left: pad,
                    right: pad,
                    bottom: 8,
                    child: Opacity(
                      opacity: (1 - t * 1.6).clamp(0.0, 1.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (subtitle != null) ...[
                            Text(
                              subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: p.label.copyWith(
                                color: subtitleColor ?? p.text2,
                              ),
                            ),
                            const SizedBox(height: 4),
                          ],
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: p.largeTitle,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  bool shouldRebuild(covariant GlassHeaderDelegate oldDelegate) => true;
}
