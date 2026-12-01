import 'package:flutter/material.dart';

enum RecentActivityType { created, changed, deleted }

class RecentActivity {
  final RecentActivityType type;
  final String module;
  final String title;
  final DateTime at;
  final IconData icon;
  final Color color;

  const RecentActivity({
    required this.type,
    required this.module,
    required this.title,
    required this.at,
    required this.icon,
    required this.color,
  });
}

class RecentActivityStore {
  static final List<RecentActivity> _items = [];

  static List<RecentActivity> forType(RecentActivityType type) =>
      _items.where((item) => item.type == type).take(5).toList();

  static void add({
    required RecentActivityType type,
    required String module,
    required String title,
    required IconData icon,
    required Color color,
  }) {
    _items.insert(
      0,
      RecentActivity(
        type: type,
        module: module,
        title: title,
        at: DateTime.now(),
        icon: icon,
        color: color,
      ),
    );
    if (_items.length > 30) _items.removeRange(30, _items.length);
  }

  static void clear() => _items.clear();
}
