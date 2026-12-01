import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/api_date.dart';
import '../widgets/app_shell.dart';
import '../widgets/glass_header.dart';
import '../widgets/ui_kit.dart';
import 'crud_config.dart';
import 'lookups.dart';
import 'recent_activity.dart';

/// Formulario genérico para registrar, editar y eliminar.
/// Si [item] es null registra; si no, edita ese registro.
class CrudFormScreen<T> extends StatefulWidget {
  final CrudConfig<T> config;
  final T? item;

  const CrudFormScreen({super.key, required this.config, this.item});

  @override
  State<CrudFormScreen<T>> createState() => _CrudFormScreenState<T>();
}

class _CrudFormScreenState<T> extends State<CrudFormScreen<T>> {
  final Map<String, TextEditingController> _text = {};
  final Map<String, Object?> _values = {};
  final Map<String, String?> _errors = {};
  final Map<String, List<Option>> _options = {};

  bool _loading = false;
  bool _submitted = false;
  bool _optionsReady = false;

  CrudConfig<T> get cfg => widget.config;
  bool get _isEdit => widget.item != null;

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    for (final f in cfg.fields) {
      Object? initial = _isEdit
          ? f.initial?.call(widget.item as T)
          : f.defaultValue;
      if (initial == 'today') initial = _fmtDate(DateTime.now());

      if (f.type == FieldType.date) {
        final s = initial?.toString() ?? '';
        _values[f.key] = s.isEmpty ? null : apiDateToInput(s);
      } else if (f.type == FieldType.relation) {
        _values[f.key] = initial is int ? initial : null;
      } else if (f.type == FieldType.choice) {
        final s = initial?.toString() ?? '';
        _values[f.key] = s.isEmpty ? null : s;
      } else {
        var t = '';
        if (initial != null) {
          t = initial is double ? fmtNum(initial) : initial.toString();
        }
        _text[f.key] = TextEditingController(text: t);
      }
    }
    _loadOptions();
  }

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadOptions() async {
    final hasRelation = cfg.fields.any((f) => f.type == FieldType.relation);
    if (!hasRelation) {
      _optionsReady = true;
      return;
    }
    final ix = await Lookups.index();
    if (!mounted) return;
    setState(() {
      for (final f in cfg.fields) {
        if (f.type == FieldType.relation) _options[f.key] = f.options!(ix);
      }
      _optionsReady = true;
    });
  }

  // ------------------------------------------------------------------ lógica

  String? _check(FieldDef<T> f) {
    if (f.type == FieldType.text || f.type == FieldType.multiline) {
      final v = _text[f.key]!.text.trim();
      if (f.required && v.isEmpty) return 'Este campo es obligatorio';
      return null;
    }
    if (f.type == FieldType.integer || f.type == FieldType.decimal) {
      final v = _text[f.key]!.text.trim().replaceAll(',', '.');
      if (v.isEmpty) return f.required ? 'Este campo es obligatorio' : null;
      final n = f.type == FieldType.integer
          ? int.tryParse(v)
          : double.tryParse(v);
      if (n == null) {
        return f.type == FieldType.integer
            ? 'Ingresa un número entero'
            : 'Ingresa un número válido';
      }
      if (f.min != null && n < f.min!) {
        return 'Debe ser mayor o igual a ${fmtNum(f.min!)}';
      }
      if (f.max != null && n > f.max!) {
        return 'Debe ser menor o igual a ${fmtNum(f.max!)}';
      }
      return null;
    }
    if (f.required && _values[f.key] == null) {
      return f.type == FieldType.date
          ? 'Selecciona una fecha'
          : 'Selecciona una opción';
    }
    return null;
  }

  bool _validate() {
    var ok = true;
    setState(() {
      for (final f in cfg.fields) {
        final e = _check(f);
        _errors[f.key] = e;
        if (e != null) ok = false;
      }
    });
    return ok;
  }

  Map<String, dynamic> _payload() {
    final m = <String, dynamic>{};
    for (final f in cfg.fields) {
      if (f.type == FieldType.text || f.type == FieldType.multiline) {
        m[f.key] = _text[f.key]!.text.trim();
      } else if (f.type == FieldType.integer) {
        final v = _text[f.key]!.text.trim();
        if (v.isNotEmpty) m[f.key] = int.parse(v);
      } else if (f.type == FieldType.decimal) {
        final v = _text[f.key]!.text.trim().replaceAll(',', '.');
        if (v.isNotEmpty) m[f.key] = double.parse(v);
      } else {
        final v = _values[f.key];
        if (v != null) m[f.key] = v;
      }
    }
    return m;
  }

  String _activityTitle([Map<String, dynamic>? data]) {
    for (final f in cfg.fields) {
      if (f.type == FieldType.text || f.type == FieldType.multiline) {
        final value = data?[f.key]?.toString().trim();
        final text = value?.isNotEmpty == true
            ? value!
            : _text[f.key]?.text.trim();
        if (text?.isNotEmpty == true) return text!;
      }
    }
    for (final f in cfg.fields) {
      if (f.type == FieldType.relation) {
        final label = _relationLabel(f);
        if (label != null && label.isNotEmpty) return label;
      }
    }
    return cfg.singular;
  }

  void _leave() {
    FocusScope.of(context).unfocus();
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop(true);
    } else {
      nav.pushNamedAndRemoveUntil(cfg.route, (r) => false);
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    if (!_validate()) return;

    setState(() => _loading = true);
    String msg;
    final data = _payload();
    try {
      msg = _isEdit
          ? await cfg.update(cfg.uuid(widget.item as T), data)
          : await cfg.create(data);
    } catch (_) {
      msg = 'No se pudo completar la operación. Revisa tu conexión.';
      Lookups.clear();
      if (!mounted) return;
      setState(() => _loading = false);
      showToast(context, msg, ok: false);
      return;
    }
    Lookups.clear();
    if (!mounted) return;
    setState(() => _loading = false);
    final ok = looksLikeSuccess(msg);
    showToast(context, msg, ok: ok);
    if (ok) {
      RecentActivityStore.add(
        type: _isEdit ? RecentActivityType.changed : RecentActivityType.created,
        module: cfg.title,
        title: _activityTitle(data),
        icon: cfg.icon,
        color: cfg.color,
      );
      _leave();
    }
  }

  Future<void> _delete() async {
    final yes = await confirmDelete(
      context,
      title: '¿Eliminar ${cfg.singular}?',
      message:
          'Esta acción no se puede deshacer y también eliminará '
          'los registros que dependen de este.',
    );
    if (!yes || !mounted) return;
    setState(() => _loading = true);
    String msg;
    var ok = false;
    try {
      msg = await cfg.remove(cfg.uuid(widget.item as T));
      ok = looksLikeSuccess(msg);
    } catch (_) {
      msg = 'No se pudo eliminar. Intenta de nuevo.';
    }
    Lookups.clear();
    if (!mounted) return;
    setState(() => _loading = false);
    showToast(context, msg, ok: ok);
    if (ok) {
      RecentActivityStore.add(
        type: RecentActivityType.deleted,
        module: cfg.title,
        title: _activityTitle(),
        icon: cfg.icon,
        color: cfg.color,
      );
      _leave();
    }
  }

  // ----------------------------------------------------------------- pickers

  String? _relationLabel(FieldDef<T> f) {
    final id = _values[f.key];
    if (id == null) return null;
    for (final o in _options[f.key] ?? const <Option>[]) {
      if (o.id == id) return o.label;
    }
    return _optionsReady ? 'Registro #$id' : 'Cargando…';
  }

  String? _relationSub(FieldDef<T> f) {
    final id = _values[f.key];
    for (final o in _options[f.key] ?? const <Option>[]) {
      if (o.id == id) return o.sub;
    }
    return null;
  }

  Future<void> _pickRelation(FieldDef<T> f) async {
    FocusScope.of(context).unfocus();
    var opts = _options[f.key] ?? const <Option>[];
    if (opts.isEmpty) {
      Lookups.clear();
      final ix = await Lookups.index();
      if (!mounted) return;
      opts = f.options!(ix);
      setState(() => _options[f.key] = opts);
    }
    if (opts.isEmpty) {
      showToast(
        context,
        'No hay opciones disponibles. Registra primero los datos relacionados.',
        ok: false,
      );
      return;
    }
    final id = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => _OptionSheet(
        title: f.label,
        options: opts,
        selected: _values[f.key] as int?,
        color: cfg.color,
      ),
    );
    if (id != null && mounted) {
      setState(() {
        _values[f.key] = id;
        _errors[f.key] = null;
      });
    }
  }

  Future<void> _pickDate(FieldDef<T> f) async {
    FocusScope.of(context).unfocus();
    final current =
        DateTime.tryParse(_values[f.key]?.toString() ?? '') ?? DateTime.now();
    var temp = current;
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (ctx) {
        final p = Pal.of(ctx);
        return CupertinoTheme(
          data: CupertinoThemeData(
            brightness: p.dark ? Brightness.dark : Brightness.light,
          ),
          child: Container(
            padding: EdgeInsets.fromLTRB(
              16,
              10,
              16,
              16 + MediaQuery.paddingOf(ctx).bottom,
            ),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(28),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _Grabber(),
                Row(
                  children: [
                    Expanded(child: Text(f.label, style: p.navTitle)),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.of(ctx).pop(temp),
                      child: Text(
                        'Listo',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: cfg.color,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 216,
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: current,
                    minimumYear: 1900,
                    maximumYear: 2100,
                    onDateTimeChanged: (d) => temp = d,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _values[f.key] = _fmtDate(picked);
        _errors[f.key] = null;
      });
    }
  }

  // --------------------------------------------------------------------- UI

  void _live(FieldDef<T> f) {
    if (_submitted) setState(() => _errors[f.key] = _check(f));
  }

  Widget _input(FieldDef<T> f, Pal p) {
    final hint = f.hint ?? 'Escribe aquí';

    if (f.type == FieldType.date) {
      final v = _values[f.key]?.toString();
      return _PickerRow(
        text: v == null ? 'Seleccionar fecha' : formatDateInSpanish(v),
        placeholder: v == null,
        icon: Icons.calendar_today_rounded,
        onTap: () => _pickDate(f),
      );
    }

    if (f.type == FieldType.relation) {
      final label = _relationLabel(f);
      return _PickerRow(
        text: label ?? 'Seleccionar ${f.label.toLowerCase()}',
        sub: label == null ? null : _relationSub(f),
        placeholder: label == null,
        icon: Icons.unfold_more_rounded,
        onTap: () => _pickRelation(f),
      );
    }

    if (f.type == FieldType.choice) {
      final current = _values[f.key]?.toString();
      final list = [...f.choices];
      if (current != null && !list.contains(current)) list.add(current);
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final c in list)
            _ChoiceChip(
              label: c,
              selected: c == current,
              color: cfg.color,
              onTap: () => setState(() {
                _values[f.key] = c;
                _errors[f.key] = null;
              }),
            ),
        ],
      );
    }

    final isInt = f.type == FieldType.integer;
    final isDec = f.type == FieldType.decimal;
    final multi = f.type == FieldType.multiline;

    return TextField(
      controller: _text[f.key],
      enabled: !_loading,
      minLines: multi ? 3 : 1,
      maxLines: multi ? 6 : 1,
      keyboardType: multi
          ? TextInputType.multiline
          : isInt
          ? TextInputType.number
          : isDec
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      textCapitalization: multi
          ? TextCapitalization.sentences
          : TextCapitalization.words,
      inputFormatters: [
        if (isInt) FilteringTextInputFormatter.digitsOnly,
        if (isDec) FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
      ],
      cursorColor: cfg.color,
      style: p.body,
      onChanged: (_) => _live(f),
      decoration: InputDecoration(
        isDense: true,
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        hintText: hint,
        hintStyle: p.body.copyWith(color: p.text2.withValues(alpha: 0.6)),
        prefixText: f.prefix,
        suffixText: f.suffix,
        prefixStyle: p.body,
        suffixStyle: p.body.copyWith(color: p.text2),
      ),
    );
  }

  Widget _fieldRow(FieldDef<T> f, Pal p, bool last) {
    final err = _errors[f.key];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(f.label.toUpperCase(), style: p.label),
                  if (!f.required) ...[
                    const SizedBox(width: 6),
                    Text(
                      'OPCIONAL',
                      style: p.label.copyWith(
                        fontSize: 10.5,
                        color: p.text2.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 7),
              _input(f, p),
              if (err != null) ...[
                const SizedBox(height: 6),
                Text(err, style: TextStyle(fontSize: 12.5, color: p.danger)),
              ],
            ],
          ),
        ),
        if (!last)
          Divider(height: 0.5, thickness: 0.5, indent: 18, color: p.line),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(route: cfg.route, tint: cfg.color, builder: _body);
  }

  Widget _body(BuildContext context) {
    final p = Pal.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final fields = cfg.fields;

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: GlassHeaderDelegate(
            title: _isEdit ? cfg.editLabel : cfg.newLabel,
            subtitle: cfg.title.toUpperCase(),
            subtitleColor: cfg.color,
            top: top,
            maxWidth: 640,
            leading: navLeading(context, forceBack: true),
          ),
        ),
        SliverCentered(
          maxWidth: 640,
          sliver: SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 14, 0, 48),
              child: Appear(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SurfaceCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (var i = 0; i < fields.length; i++)
                            Appear(
                              index: i + 1,
                              child: _fieldRow(
                                fields[i],
                                p,
                                i == fields.length - 1,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: _isEdit ? 'Guardar cambios' : 'Registrar',
                      color: cfg.color,
                      loading: _loading,
                      onPressed: _save,
                    ),
                    if (_isEdit) ...[
                      const SizedBox(height: 12),
                      PrimaryButton(
                        label: 'Eliminar ${cfg.singular}',
                        tonal: true,
                        color: p.danger,
                        onPressed: _loading ? null : _delete,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Widgets internos del formulario
// ---------------------------------------------------------------------------

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Container(
      width: 38,
      height: 5,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: p.text2.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  final String text;
  final String? sub;
  final bool placeholder;
  final IconData icon;
  final VoidCallback onTap;

  const _PickerRow({
    required this.text,
    required this.placeholder,
    required this.icon,
    required this.onTap,
    this.sub,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Pressable(
      onTap: onTap,
      scale: 0.99,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: p.body.copyWith(
                    color: placeholder
                        ? p.text2.withValues(alpha: 0.6)
                        : p.text,
                  ),
                ),
                if (sub != null && sub!.isNotEmpty)
                  Text(sub!, style: p.secondary),
              ],
            ),
          ),
          Icon(icon, size: 19, color: p.text2),
        ],
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Pressable(
      onTap: onTap,
      scale: 0.95,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? color : p.fill,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : p.text,
          ),
        ),
      ),
    );
  }
}

/// Hoja inferior con búsqueda para elegir una relación.
class _OptionSheet extends StatefulWidget {
  final String title;
  final List<Option> options;
  final int? selected;
  final Color color;

  const _OptionSheet({
    required this.title,
    required this.options,
    required this.selected,
    required this.color,
  });

  @override
  State<_OptionSheet> createState() => _OptionSheetState();
}

class _OptionSheetState extends State<_OptionSheet> {
  final _search = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    final size = MediaQuery.sizeOf(context);
    final q = _q.trim().toLowerCase();
    final list = q.isEmpty
        ? widget.options
        : widget.options
              .where(
                (o) => '${o.label} ${o.sub ?? ''}'.toLowerCase().contains(q),
              )
              .toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: size.height * 0.72),
        padding: EdgeInsets.fromLTRB(
          16,
          10,
          16,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: _Grabber()),
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Text(widget.title, style: p.title),
            ),
            if (widget.options.length > 6) ...[
              SearchField(
                controller: _search,
                hint: 'Buscar',
                onChanged: (v) => setState(() => _q = v),
              ),
              const SizedBox(height: 8),
            ],
            Flexible(
              child: list.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(28),
                      child: Center(
                        child: Text('Sin resultados', style: p.secondary),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final o = list[i];
                        final sel = o.id == widget.selected;
                        return Pressable(
                          onTap: () => Navigator.of(context).pop(o.id),
                          scale: 0.99,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              color: sel
                                  ? widget.color.withValues(alpha: 0.12)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        o.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: p.rowTitle,
                                      ),
                                      if (o.sub != null && o.sub!.isNotEmpty)
                                        Text(
                                          o.sub!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: p.secondary,
                                        ),
                                    ],
                                  ),
                                ),
                                if (sel)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: widget.color,
                                    size: 22,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
