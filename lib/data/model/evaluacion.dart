import '../../core/utils/api_date.dart';

class Evaluacion {
  final int id;
  final String uuid;
  final String nombre;
  final int codigo;
  final double porcentaje;
  final String fecha;

  Evaluacion({
    required this.id,
    required this.uuid,
    required this.nombre,
    required this.codigo,
    required this.porcentaje,
    required this.fecha,
  });

  factory Evaluacion.fromJson(Map<String, dynamic> json) {
    return Evaluacion(
      id: json["eva_id"] is int
          ? json["eva_id"]
          : int.parse(json["eva_id"]),
      uuid: json["eva_uuid"],
      nombre: json["eva_nombre"],
      codigo: json["eva_codigo"] is int
          ? json["eva_codigo"]
          : int.parse(json["eva_codigo"]),
      porcentaje: json["eva_porcentaje"] is double
          ? json["eva_porcentaje"]
          : double.parse(json["eva_porcentaje"]),
      fecha: apiDateToInput(json["eva_fecha"]),
    );
  }
}
