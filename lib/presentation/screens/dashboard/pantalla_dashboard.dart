import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/api_date.dart';
import '../../crud/crud_config.dart';
import '../../crud/crud_configs.dart';
import '../../widgets/app_shell.dart';
import '../../widgets/glass_header.dart';
import '../../widgets/ui_kit.dart';
import '../../crud/recent_activity.dart';

/// Pantalla inicial: resumen con una tarjeta por categoría.
class PantallaDashboard extends StatefulWidget {
  const PantallaDashboard({super.key});

  @override
  State<PantallaDashboard> createState() => _PantallaDashboardState();
}

class _PantallaDashboardState extends State<PantallaDashboard> {
  late Map<String, Future<int>> _counts = _buildCounts();

  Map<String, Future<int>> _buildCounts() => {
    for (final c in allConfigs) c.route: _count(c),
  };

  Future<int> _count(CrudConfig<dynamic> c) async => (await c.load()).length;

  String _today() {
    final n = DateTime.now();
    final iso =
        '${n.year}-${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
    return formatDateInSpanish(iso).toUpperCase();
  }

  Future<void> _open(String route) async {
    await Navigator.pushNamed(context, route);
    if (mounted) setState(() => _counts = _buildCounts());
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(route: '/', builder: _body);
  }

  Widget _body(BuildContext context) {
    final p = Pal.of(context);
    final top = MediaQuery.paddingOf(context).top;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: GlassHeaderDelegate(
            title: 'Inicio',
            subtitle: _today(),
            top: top,
            maxWidth: 960,
            leading: navLeading(context),
          ),
        ),
        SliverCentered(
          maxWidth: 960,
          sliver: SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 14, 0, 22),
              child: Appear(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Administración académica', style: p.title),
                    const SizedBox(height: 6),
                    Text(
                      'Gestiona personas, cursos, matrículas y evaluaciones '
                      'desde un solo lugar.',
                      style: p.secondary.copyWith(fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverCentered(
          maxWidth: 960,
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.12,
            ),
            delegate: SliverChildBuilderDelegate((context, i) {
              final c = allConfigs[i];
              return Appear(
                index: i,
                child: _StatCard(
                  config: c,
                  count: _counts[c.route]!,
                  onTap: () => _open(c.route),
                ),
              );
            }, childCount: allConfigs.length),
          ),
        ),
        SliverCentered(
          maxWidth: 960,
          sliver: SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 34, bottom: 10),
              child: Text(
                'Actividad reciente',
                style: p.title.copyWith(fontSize: 21),
              ),
            ),
          ),
        ),
        SliverCentered(
          maxWidth: 960,
          sliver: SliverToBoxAdapter(
            child: SizedBox(
              height: 260,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                padding: EdgeInsets.zero,
                children: [
                  SizedBox(
                    width: 280,
                    child: _RecentCard(
                      title: 'Cambios recientes',
                      icon: Icons.edit_rounded,
                      color: const Color(0xFF0A84FF),
                      items: RecentActivityStore.forType(
                        RecentActivityType.changed,
                      ),
                      emptyText: 'Sin cambios recientes',
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 280,
                    child: _RecentCard(
                      title: 'Eliminaciones recientes',
                      icon: Icons.delete_outline_rounded,
                      color: const Color(0xFFFF453A),
                      items: RecentActivityStore.forType(
                        RecentActivityType.deleted,
                      ),
                      emptyText: 'Sin eliminaciones recientes',
                    ),
                  ),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 280,
                    child: _RecentCard(
                      title: 'Registrados recientes',
                      icon: Icons.person_add_alt_rounded,
                      color: const Color(0xFF34C759),
                      items: RecentActivityStore.forType(
                        RecentActivityType.created,
                      ),
                      emptyText: 'Sin registros recientes',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 60)),
      ],
    );
  }
}

class _RecentCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<RecentActivity> items;
  final String emptyText;

  const _RecentCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
    required this.emptyText,
  });

  String _timeAgo(DateTime at) {
    final difference = DateTime.now().difference(at);
    if (difference.inMinutes < 1) return 'Ahora';
    if (difference.inHours < 1) return 'Hace ${difference.inMinutes} min';
    if (difference.inHours < 24) return 'Hace ${difference.inHours} h';
    return 'Hace ${difference.inDays} d';
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return SurfaceCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: p.rowTitle.copyWith(fontSize: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      emptyText,
                      textAlign: TextAlign.center,
                      style: p.secondary,
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        Divider(height: 12, thickness: 0.5, color: p.line),
                    itemBuilder: (context, i) {
                      final item = items[i];
                      return Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: item.color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(item.icon, color: item.color, size: 17),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: p.rowTitle.copyWith(fontSize: 13),
                                ),
                                Text(
                                  '${item.module} · ${_timeAgo(item.at)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: p.secondary.copyWith(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final CrudConfig<dynamic> config;
  final Future<int> count;
  final VoidCallback onTap;

  const _StatCard({
    required this.config,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final color = config.color;
    return SurfaceCard(
      onTap: onTap,
      radius: 26,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(config.icon, color: Colors.white, size: 22),
              ),
              Icon(
                Icons.arrow_outward_rounded,
                size: 18,
                color: p.text2.withValues(alpha: 0.7),
              ),
            ],
          ),
          const Spacer(),
          FutureBuilder<int>(
            future: count,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Skeleton(width: 56, height: 28, radius: 8),
                );
              }
              return snap.hasError
                  ? Text(
                      '—',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1,
                        height: 1.1,
                        color: p.text,
                      ),
                    )
                  : TweenAnimationBuilder<int>(
                      tween: IntTween(begin: 0, end: snap.data ?? 0),
                      duration: const Duration(milliseconds: 650),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, _) => Text(
                        '$value',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                          height: 1.1,
                          color: p.text,
                        ),
                      ),
                    );
            },
          ),
          const SizedBox(height: 2),
          Text(
            config.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: p.secondary.copyWith(
              fontSize: 14.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
