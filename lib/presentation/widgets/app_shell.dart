import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'ambient_background.dart';
import 'model_navigation_drawer.dart';
import 'ui_kit.dart';

/// Estructura común: fondo ambientado + navegación adaptable
/// (barra lateral en pantallas anchas, Drawer en móvil).
class AppShell extends StatelessWidget {
  final String route;
  final Color tint;
  final WidgetBuilder builder;

  static const double wideBreakpoint = 900;

  const AppShell({
    super.key,
    required this.route,
    required this.builder,
    this.tint = const Color(0xFF0A84FF),
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= wideBreakpoint;
        final p = Pal.of(context);
        return Scaffold(
          drawer: wide ? null : ModelNavigationDrawer(current: route),
          body: AmbientBackground(
            tint: tint,
            child: Row(
              children: [
                if (wide)
                  Container(
                    width: 280,
                    decoration: BoxDecoration(
                      color: p.surface.withValues(alpha: p.dark ? 0.55 : 0.6),
                      border: Border(
                        right: BorderSide(color: p.line, width: 0.5),
                      ),
                    ),
                    child: NavPanel(current: route),
                  ),
                Expanded(child: Builder(builder: builder)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Botón izquierdo de la cabecera: "atrás" si hay historial,
/// o el menú si la pantalla tiene Drawer.
Widget? navLeading(BuildContext context, {bool forceBack = false}) {
  final canPop = Navigator.of(context).canPop();
  if (forceBack || canPop) {
    return GlassIconButton(
      icon: Icons.arrow_back_ios_new_rounded,
      tooltip: 'Atrás',
      onPressed: () => Navigator.of(context).maybePop(),
    );
  }
  final scaffold = Scaffold.maybeOf(context);
  if (scaffold != null && scaffold.hasDrawer) {
    return GlassIconButton(
      icon: Icons.menu_rounded,
      tooltip: 'Menú',
      onPressed: scaffold.openDrawer,
    );
  }
  return null;
}
