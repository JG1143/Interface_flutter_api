import 'dart:convert';

import '../../core/config/ruta.dart';
import '../../core/services/api_service.dart';
import '../../data/model/matricula.dart';

class matriculaService {
  static Future<List<Matricula>> getMatricula() async {
    final r = await ApiService.get("${Ruta.baseUrl}matriculas");
    if (r.statusCode == 200) {
      final List data = json.decode(r.body);
      return data.map((e) => Matricula.fromJson(e)).toList();
    } else {
      throw Exception("Error al cargar matriculas");
    }
  }

  static Future<String> registrar(Map data) async {
    final r = await ApiService.post("${Ruta.baseUrl}matriculas", data);
    final res = json.decode(r.body);
    if (r.statusCode == 201) {
      return "Matricula registrada correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al registrar matricula";
    }
  }

  static Future<String> editar(String uuid, Map data) async {
    final r = await ApiService.put("${Ruta.baseUrl}matriculas/$uuid", data);
    final res = json.decode(r.body);
    if (r.statusCode == 200) {
      return res["mensaje"]?.toString() ?? "Matricula actualizada correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al actualizar matricula";
    }
  }

  static Future<String> eliminar(String uuid) async {
    final r = await ApiService.delete("${Ruta.baseUrl}matriculas/$uuid");
    final res = json.decode(r.body);
    if (r.statusCode == 200) {
      return res["mensaje"]?.toString() ?? "Matricula eliminada correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al eliminar matricula";
    }
  }
}

