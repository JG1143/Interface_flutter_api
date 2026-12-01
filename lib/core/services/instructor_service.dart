import 'dart:convert';

import '../../core/config/ruta.dart';
import '../../core/services/api_service.dart';
import '../../data/model/instructor.dart';

class instructorService {
  static Future<List<Instructor>> getInstructores() async {
    final r = await ApiService.get("${Ruta.baseUrl}instructores");
    if (r.statusCode == 200) {
      final List data = json.decode(r.body);
      return data.map((e) => Instructor.fromJson(e)).toList();
    } else {
      throw Exception("Error al cargar instructores");
    }
  }

  static Future<String> registrar(Map data) async {
    final r = await ApiService.post("${Ruta.baseUrl}instructores", data);
    final res = json.decode(r.body);
    if (r.statusCode == 201) {
      return "Instructor registrado correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al registrar instructor";
    }
  }

  static Future<String> editar(String uuid, Map data) async {
    final r = await ApiService.put("${Ruta.baseUrl}instructores/$uuid", data);
    final res = json.decode(r.body);
    if (r.statusCode == 200) {
      return res["mensaje"]?.toString() ?? "Instructor actualizado correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al actualizar instructor";
    }
  }

  static Future<String> eliminar(String uuid) async {
    final r = await ApiService.delete("${Ruta.baseUrl}instructores/$uuid");
    final res = json.decode(r.body);
    if (r.statusCode == 200) {
      return res["mensaje"]?.toString() ?? "Instructor eliminado correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al eliminar instructor";
    }
  }
}
