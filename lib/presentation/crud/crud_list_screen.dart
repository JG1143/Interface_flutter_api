import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/glass_header.dart';
import '../widgets/ui_kit.dart';
import 'crud_config.dart';
import 'lookups.dart';
import 'recent_activity.dart';

/// Pantalla de lista genérica (una por tabla).
class CrudListScreen<T> extends StatefulWidget {
  final CrudConfig<T> config;
  final Widget Function(T item) editBuilder;

  const CrudListScreen({
    super.key,
    required this.config,
    required this.editBuilder,
  });

  @override
  State<CrudListScreen<T>> createState() => _CrudListScreenState<T>();
}

class _CrudListScreenState<T> extends State<CrudListScreen<T>> {
  final _search = TextEditingController();
  List<T> _items = [];
  NameIndex? _ix;
  bool _loading = true;
  String? _error;
  String _q = '';

  CrudConfig<T> get cfg => widget.config;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({bool force = false}) async {
    if (force) Lookups.clear();
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final f1 = cfg.load();
      final f2 = Lookups.index();
      final items = await f1;
      final ix = await f2;
      if (!mounted) return;
      setState(() {
        _items = items;
        _ix = ix;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error =
            'No se pudo cargar ${cfg.title.toLowerCase()}. '
            'Revisa tu conexión; el servidor puede tardar unos segundos en responder.';
        _loading = false;
      });
    }
  }

  Future<void> _add() async {
    await Navigator.pushNamed(context, cfg.registerRoute);
    if (mounted) _load();
  }

  Future<void> _edit(T item) async {
    await Navigator.of(context).push(
      PageRouteBuilder<bool>(
        transitionDuration: const Duration(milliseconds: 360),
        reverseTransitionDuration: const Duration(milliseconds: 280),
        pageBuilder: (_, animation, secondaryAnimation) =>
            widget.editBuilder(item),
        transitionsBuilder: (_, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.018, 0),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
    if (mounted) _load();
  }

  Future<bool> _confirmDelete(T item) async {
    final ok = await confirmDelete(
      context,
      title: '¿Eliminar ${cfg.singular}?',
      message:
          'Esta acción no se puede deshacer y también eliminará '
          'los registros que dependen de este.',
    );
    if (!ok || !mounted) return false;
    String msg;
    try {
      msg = await cfg.remove(cfg.uuid(item));
    } catch (_) {
      if (mounted) {
        showToast(context, 'No se pudo eliminar. Intenta de nuevo.', ok: false);
      }
      return false;
    }
    Lookups.clear();
    final success = looksLikeSuccess(msg);
    if (success && _ix != null) {
      final title = cfg.row(item, _ix!).title;
      RecentActivityStore.add(
        type: RecentActivityType.deleted,
        module: cfg.title,
        title: title,
        icon: cfg.icon,
        color: cfg.color,
      );
    }
    if (mounted) showToast(context, msg, ok: success);
    return success;
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(route: cfg.route, tint: cfg.color, builder: _body);
  }

  Widget _body(BuildContext context) {
    final p = Pal.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final ix = _ix;

    // Filas visibles (aplicando la búsqueda).
    final rows = <MapEntry<T, RowData>>[];
    if (ix != null) {
      final q = _q.trim().toLowerCase();
      for (final item in _items) {
        final r = cfg.row(item, ix);
        if (q.isEmpty ||
            '${r.title} ${r.subtitle} ${r.badge ?? ''}'.toLowerCase().contains(
              q,
            )) {
          rows.add(MapEntry(item, r));
        }
      }
    }

    final showSkeleton = _loading && _items.isEmpty;
    final showError = _error != null && _items.isEmpty;

    Widget content;
    if (showSkeleton) {
      content = SliverList(
        delegate: SliverChildBuilderDelegate(
          (_, _) => const SkeletonRow(),
          childCount: 6,
        ),
      );
    } else if (showError) {
      content = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: Icons.wifi_off_rounded,
          title: 'Sin conexión',
          message: _error!,
          actionLabel: 'Reintentar',
          onAction: () => _load(force: true),
          color: p.warning,
        ),
      );
    } else if (rows.isEmpty) {
      final searching = _q.trim().isNotEmpty;
      content = SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyState(
          icon: searching ? Icons.search_off_rounded : cfg.icon,
          title: searching ? 'Sin resultados' : 'Todo está vacío',
          message: searching
              ? 'No encontramos coincidencias para “${_q.trim()}”.'
              : cfg.emptyMessage,
          actionLabel: searching ? null : cfg.newLabel,
          onAction: searching ? null : _add,
          color: cfg.color,
        ),
      );
    } else {
      content = SliverList(
        delegate: SliverChildBuilderDelegate((context, i) {
          final e = rows[i];
          return _RowCard<T>(
            key: ValueKey(cfg.uuid(e.key)),
            index: i,
            id: cfg.uuid(e.key),
            config: cfg,
            row: e.value,
            onTap: () => _edit(e.key),
            confirmDelete: () => _confirmDelete(e.key),
            onDeleted: () {
              setState(() => _items.remove(e.key));
              _load();
            },
          );
        }, childCount: rows.length),
      );
    }

    final count = _items.length;

    return RefreshIndicator(
      edgeOffset: top + 56,
      onRefresh: () => _load(force: true),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: GlassHeaderDelegate(
              title: cfg.title,
              subtitle: _loading && _items.isEmpty
                  ? 'CARGANDO…'
                  : '$count ${count == 1 ? 'REGISTRO' : 'REGISTROS'}',
              subtitleColor: cfg.color,
              top: top,
              leading: navLeading(context),
              actions: [
                GlassIconButton(
                  icon: Icons.refresh_rounded,
                  tooltip: 'Actualizar',
                  onPressed: () => _load(force: true),
                ),
                GlassIconButton(
                  icon: Icons.add_rounded,
                  tooltip: cfg.newLabel,
                  filled: true,
                  color: cfg.color,
                  onPressed: _add,
                ),
              ],
            ),
          ),
          SliverCentered(
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 12, 0, 16),
                child: SearchField(
                  controller: _search,
                  hint: 'Buscar en ${cfg.title.toLowerCase()}',
                  onChanged: (v) => setState(() => _q = v),
                ),
              ),
            ),
          ),
          SliverCentered(sliver: content),
          const SliverToBoxAdapter(child: SizedBox(height: 60)),
        ],
      ),
    );
  }
}

class _RowCard<T> extends StatelessWidget {
  final int index;
  final String id;
  final CrudConfig<T> config;
  final RowData row;
  final VoidCallback onTap;
  final Future<bool> Function() confirmDelete;
  final VoidCallback onDeleted;

  const _RowCard({
    super.key,
    required this.index,
    required this.id,
    required this.config,
    required this.row,
    required this.onTap,
    required this.confirmDelete,
    required this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final color = config.color;

    final leading = Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: row.leadingText != null
          ? Text(
              row.leadingText!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: row.leadingText!.length > 2 ? 13 : 15,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            )
          : Icon(config.icon, size: 22, color: color),
    );

    final trailing = <Widget>[
      if (row.badge != null && row.badge!.trim().isNotEmpty)
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 120),
          child: StatusChip(label: row.badge!, color: row.badgeColor ?? color),
        ),
      if (row.trailing != null) ...[
        const SizedBox(height: 4),
        Text(
          row.trailing!,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: p.text,
          ),
        ),
      ],
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Appear(
        index: index,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Dismissible(
            key: ValueKey('dismiss-$id'),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) => confirmDelete(),
            onDismissed: (_) => onDeleted(),
            background: Container(
              color: p.danger,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 26),
              child: const Icon(Icons.delete_rounded, color: Colors.white),
            ),
            child: Pressable(
              onTap: onTap,
              scale: 0.985,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surface,
                  border: p.dark ? Border.all(color: p.line, width: 0.5) : null,
                ),
                child: Row(
                  children: [
                    leading,
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            row.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: p.rowTitle,
                          ),
                          if (row.subtitle.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              row.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: p.secondary,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (trailing.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: trailing,
                      ),
                    ],
                    const SizedBox(width: 6),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 22,
                      color: p.text2.withValues(alpha: 0.6),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
