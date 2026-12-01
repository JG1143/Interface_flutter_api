import '../../core/utils/api_date.dart';

class Matricula {
  final int id;
  final String uuid;
  final String estado;
  final String fechaInscripcion;
  final int aprId;
  final int curId;

  Matricula({
    required this.id,
    required this.uuid,
    required this.estado,
    required this.fechaInscripcion,
    required this.aprId,
    required this.curId,
  });

  factory Matricula.fromJson(Map<String, dynamic> json) {
    return Matricula(
      id: json["mat_id"] is int
          ? json["mat_id"]
          : int.parse(json["mat_id"]),
      uuid: json["mat_uuid"],
      estado: json["mat_estado"],
      fechaInscripcion: apiDateToInput(json["mat_fecha_inscripcion"]),
      aprId: json["mat_apr_id"] is int
          ? json["mat_apr_id"]
          : int.parse(json["mat_apr_id"]),
      curId: json["mat_cur_id"] is int
          ? json["mat_cur_id"]
          : int.parse(json["mat_cur_id"]),
    );
  }
}
