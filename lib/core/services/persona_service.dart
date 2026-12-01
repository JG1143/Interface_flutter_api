import 'dart:convert';

import '../../core/config/ruta.dart';
import '../../core/services/api_service.dart';
import '../../data/model/persona.dart';

class personaService {
  static Future<List<Persona>> getPersonas() async {
    final r = await ApiService.get("${Ruta.baseUrl}personas");
    if (r.statusCode == 200) {
      final List data = json.decode(r.body);
      return data.map((e) => Persona.fromJson(e)).toList();
    } else {
      throw Exception("Error al cargar personas");
    }
  }

  static Future<String> registrar(Map data) async {
    final r = await ApiService.post("${Ruta.baseUrl}personas/", data);
    final res = json.decode(r.body);

    // print("STATUS: ${r.statusCode}");
    // print("RESPUESTA API: ${r.body}");
    // print("url: ${Ruta.baseUrl}personas");

    if (r.statusCode == 201) {
      return "Persona registrada correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al registrar persona";
    }
  }

  static Future<String> editar(String uuid, Map data) async {
    final r = await ApiService.put("${Ruta.baseUrl}personas/$uuid", data);
    final res = json.decode(r.body);
    if (r.statusCode == 200) {
      return res["mensaje"]?.toString() ?? "Persona actualizada correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al actualizar persona";
    }
  }

  static Future<String> eliminar(String uuid) async {
    final r = await ApiService.delete("${Ruta.baseUrl}personas/$uuid");
    final res = json.decode(r.body);
    return res["mensaje"]?.toString() ?? "Persona eliminada correctamente";
  }
}
