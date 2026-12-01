import 'package:flutter/material.dart';

import 'lookups.dart';

enum FieldType { text, multiline, integer, decimal, date, relation, choice }

/// Definición de un campo de formulario.
class FieldDef<T> {
  /// Clave que se envía a la API (ej. 'pri_nombre').
  final String key;
  final String label;
  final FieldType type;
  final bool required;
  final String? hint;
  final String? prefix;
  final String? suffix;
  final num? min;
  final num? max;

  /// Valor inicial tomado del modelo al editar.
  final Object? Function(T item)? initial;

  /// Valor por defecto al registrar (para fechas: 'today').
  final Object? defaultValue;

  /// Opciones para campos de tipo relación.
  final List<Option> Function(NameIndex ix)? options;

  /// Opciones para campos de tipo choice.
  final List<String> choices;

  FieldDef({
    required this.key,
    required this.label,
    required this.type,
    this.required = true,
    this.hint,
    this.prefix,
    this.suffix,
    this.min,
    this.max,
    this.initial,
    this.defaultValue,
    this.options,
    this.choices = const [],
  });
}

/// Datos para pintar una fila de la lista.
class RowData {
  final String title;
  final String subtitle;
  final String? badge;
  final Color? badgeColor;
  final String? trailing;
  final String? leadingText;

  const RowData({
    required this.title,
    this.subtitle = '',
    this.badge,
    this.badgeColor,
    this.trailing,
    this.leadingText,
  });
}

/// Configuración declarativa de una tabla: lista + formulario + API.
class CrudConfig<T> {
  final String title; // "Cursos"
  final String newLabel; // "Nuevo curso"
  final String editLabel; // "Editar curso"
  final String singular; // "curso"
  final IconData icon;
  final Color color;
  final String route;
  final String registerRoute;
  final String emptyMessage;

  final Future<List<T>> Function() load;
  final String Function(T item) uuid;
  final RowData Function(T item, NameIndex ix) row;
  final List<FieldDef<T>> fields;

  final Future<String> Function(Map data) create;
  final Future<String> Function(String uuid, Map data) update;
  final Future<String> Function(String uuid) remove;

  CrudConfig({
    required this.title,
    required this.newLabel,
    required this.editLabel,
    required this.singular,
    required this.icon,
    required this.color,
    required this.route,
    required this.registerRoute,
    required this.emptyMessage,
    required this.load,
    required this.uuid,
    required this.row,
    required this.fields,
    required this.create,
    required this.update,
    required this.remove,
  });
}
