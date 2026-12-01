import 'dart:convert';

import '../../core/config/ruta.dart';
import '../../core/services/api_service.dart';
import '../../data/model/evaluacion.dart';

class evaluacionService {
  static Future<List<Evaluacion>> getEvaluaciones() async {
    final r = await ApiService.get("${Ruta.baseUrl}evaluaciones");
    if (r.statusCode == 200) {
      final List data = json.decode(r.body);
      return data.map((e) => Evaluacion.fromJson(e)).toList();
    } else {
      throw Exception("Error al cargar evaluaciones");
    }
  }

  static Future<String> registrar(Map data) async {
    final r = await ApiService.post("${Ruta.baseUrl}evaluaciones", data);
    final res = json.decode(r.body);
    if (r.statusCode == 201) {
      return "Evaluacion registrada correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al registrar evaluacion";
    }
  }

  static Future<String> editar(String uuid, Map data) async {
    final r = await ApiService.put("${Ruta.baseUrl}evaluaciones/$uuid", data);
    final res = json.decode(r.body);
    if (r.statusCode == 200) {
      return res["mensaje"]?.toString() ?? "Evaluacion actualizada correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al actualizar evaluacion";
    }
  }

  static Future<String> eliminar(String uuid) async {
    final r = await ApiService.delete("${Ruta.baseUrl}evaluaciones/$uuid");
    final res = json.decode(r.body);
    if (r.statusCode == 200) {
      return res["mensaje"]?.toString() ?? "Evaluacion eliminada correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al eliminar evaluacion";
    }
  }
}
