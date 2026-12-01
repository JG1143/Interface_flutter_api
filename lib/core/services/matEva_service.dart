import 'dart:convert';

import '../../core/config/ruta.dart';
import '../../core/services/api_service.dart';
import '../../data/model/matEva.dart';

class matEvaService {
  static Future<List<MatEva>> getMatEvas() async {
    final r = await ApiService.get("${Ruta.baseUrl}mat_evas");
    if (r.statusCode == 200) {
      final List data = json.decode(r.body);
      return data.map((e) => MatEva.fromJson(e)).toList();
    } else {
      throw Exception("Error al cargar matEvas");
    }
  }

  static Future<String> registrar(Map data) async {
    final r = await ApiService.post("${Ruta.baseUrl}mat_evas", data);
    final res = json.decode(r.body);
    if (r.statusCode == 201) {
      return "Matricula de evaluacion registrada correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al registrar matricula de evaluacion";
    }
  }

  static Future<String> editar(String uuid, Map data) async {
    final r = await ApiService.put("${Ruta.baseUrl}mat_evas/$uuid", data);
    final res = json.decode(r.body);
    if (r.statusCode == 200) {
      return res["mensaje"]?.toString() ?? "Matricula de evaluacion actualizada correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al actualizar matricula de evaluacion";
    }
  }

  static Future<String> eliminar(String uuid) async {
    final r = await ApiService.delete("${Ruta.baseUrl}mat_evas/$uuid");
    final res = json.decode(r.body);
    if (r.statusCode == 200) {
      return res["mensaje"]?.toString() ?? "Matricula de evaluacion eliminada correctamente";
    } else {
      return res["mensaje"]?.toString() ?? "Error al eliminar matricula de evaluacion";
    }
  }
}

