import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../crud/crud_configs.dart';
import 'ui_kit.dart';

/// Panel de navegación (se usa como Drawer en móvil y barra lateral en anchos).
class NavPanel extends StatelessWidget {
  final String current;
  final bool inDrawer;

  const NavPanel({super.key, required this.current, this.inDrawer = false});

  void _go(BuildContext context, String route) {
    final nav = Navigator.of(context);
    if (inDrawer) nav.pop();
    if (route != current) {
      nav.pushNamedAndRemoveUntil(route, (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF5AC8FA), Color(0xFF0A84FF)],
                    ),
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Administración', style: p.navTitle),
                      Text('Gestión académica', style: p.secondary),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              children: [
                _NavItem(
                  label: 'Principal',
                  icon: Icons.dashboard_rounded,
                  color: const Color(0xFF0A84FF),
                  selected: current == '/',
                  onTap: () => _go(context, '/'),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.only(left: 12, bottom: 6),
                  child: Text('CATEGORÍAS', style: p.label),
                ),
                for (final c in allConfigs)
                  _NavItem(
                    label: c.title,
                    icon: c.icon,
                    color: c.color,
                    selected: current == c.route,
                    onTap: () => _go(context, c.route),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Pressable(
        onTap: onTap,
        scale: 0.98,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? p.accent.withValues(alpha: 0.13)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.5,
                    letterSpacing: -0.2,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? p.accent : p.text,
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

/// Drawer con efecto vidrio para pantallas estrechas.
class ModelNavigationDrawer extends StatelessWidget {
  final String current;

  const ModelNavigationDrawer({super.key, this.current = '/'});

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      width: 304,
      child: ClipRRect(
        borderRadius: const BorderRadius.horizontal(right: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            color: p.bg.withValues(alpha: 0.82),
            child: NavPanel(current: current, inDrawer: true),
          ),
        ),
      ),
    );
  }
}
