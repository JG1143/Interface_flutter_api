import 'dart:convert';

import '../../core/config/ruta.dart';
import '../../core/services/api_service.dart';
import '../../data/model/imparte.dart';

class imparteService {
  static Future<List<Imparte>> getImpartes() async {
    final r = await ApiService.get("${Ruta.baseUrl}impartes");
    if (r.statusCode == 200) {
      final List data = json.decode(r.body);
      return data.map((e) => Imparte.fromJson(e)).toList();
    } else {
      throw Exception("Error al cargar impartes");
    }
  }

  static Future<String> registrar(Map data) async {
    final r = await ApiService.post("${Ruta.baseUrl}impartes", data);
    final res = json.decode(r.body);
    if (r.statusCode == 201) {
      return "Imparte registrado correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al registrar imparte";
    }
  }

  static Future<String> editar(String uuid, Map data) async {
    final r = await ApiService.put("${Ruta.baseUrl}impartes/$uuid", data);
    final res = json.decode(r.body);
    if (r.statusCode == 200) {
      return res["mensaje"]?.toString() ?? "Imparte actualizado correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al actualizar imparte";
    }
  }

  static Future<String> eliminar(String uuid) async {
    final r = await ApiService.delete("${Ruta.baseUrl}impartes/$uuid");
    final res = json.decode(r.body);
    if (r.statusCode == 200) {
      return res["mensaje"]?.toString() ?? "Imparte eliminado correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al eliminar imparte";
    }
  }
}

