import 'dart:convert';

import '../../core/config/ruta.dart';
import '../../core/services/api_service.dart';
import '../../data/model/curso.dart';

class cursoService {
  static Future<List<Curso>> getCursos() async {
    final r = await ApiService.get("${Ruta.baseUrl}cursos");

    if (r.statusCode == 200) {
      final List data = json.decode(r.body);
      return data.map((e) => Curso.fromJson(e)).toList();
    } else {
      throw Exception("Error al cargar cursos");
    }
  }

  static Future<String> registrar(Map data) async {
    final r = await ApiService.post("${Ruta.baseUrl}cursos/", data);

    // print("STATUS: ${r.statusCode}");
    // print("RESPUESTA API: ${r.body}");

    final res = json.decode(r.body);
    if (r.statusCode == 201) {
      return "Curso registrado correctamente. ";
    } else {
      return res["mensaje"]?.toString() ?? "Error al registrar curso";
    }
  }

  static Future<String> editar(String uuid, Map data) async {
    final r = await ApiService.put("${Ruta.baseUrl}cursos/$uuid", data);
    // print("URL DE ACTUALIZACIÓN: ${Ruta.baseUrl}cursos/$uuid");
    // print("STATUS: ${r.statusCode}");
    // print("RESPUESTA API: ${r.body}");

    final res = json.decode(r.body);
    return res["mensaje"]?.toString() ?? "Edición realizada";
  }

  static Future<String> eliminar(String uuid) async {
    final r = await ApiService.delete("${Ruta.baseUrl}cursos/$uuid");
    final res = json.decode(r.body);
    return res["mensaje"]?.toString() ?? "Eliminacion realizada";
  }
}
