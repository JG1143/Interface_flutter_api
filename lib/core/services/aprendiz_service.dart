import 'dart:convert';

import '../../core/config/ruta.dart';
import '../../core/services/api_service.dart';
import '../../data/model/aprendiz.dart';

class aprendizService {
  static Future<List<Aprendiz>> getAprendiz() async {
    final r = await ApiService.get("${Ruta.baseUrl}aprendices");
    if (r.statusCode == 200) {
      final List data = json.decode(r.body);
      return data.map((e) => Aprendiz.fromJson(e)).toList();
    } else {
      throw Exception("Error al cargar aprendices");
    }
  }

  static Future<String> registrar(Map data) async {
    final r = await ApiService.post("${Ruta.baseUrl}aprendices", data);
    final res = json.decode(r.body);
    if (r.statusCode == 201) {
      return "Aprendiz registrado correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al registrar aprendiz";
    }
  }

  static Future<String> editar(String uuid, Map data) async {
    final r = await ApiService.put("${Ruta.baseUrl}aprendices/$uuid", data);
    final res = json.decode(r.body);
    if (r.statusCode == 200) {
      return res["mensaje"]?.toString() ?? "Aprendiz actualizado correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al actualizar aprendiz";
    }
  }

  static Future<String> eliminar(String uuid) async {
    final r = await ApiService.delete("${Ruta.baseUrl}aprendices/$uuid");
    final res = json.decode(r.body);
    if (r.statusCode == 200) {
      return res["mensaje"]?.toString() ?? "Aprendiz eliminado correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al eliminar aprendiz";
    }
  }
}
