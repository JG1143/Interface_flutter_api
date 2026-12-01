import '../../core/utils/api_date.dart';

class Aprendiz {
  final int id;
  final String uuid;
  final String fechaNacimento;
  final int perId;

  Aprendiz({
    required this.id,
    required this.uuid,
    required this.fechaNacimento,
    required this.perId,
  });

  factory Aprendiz.fromJson(Map<String, dynamic> json) {
    return Aprendiz(
      id: json["apr_id"] is int
          ? json["apr_id"]
          : int.parse(json["apr_id"]),
      uuid: json["apr_uuid"],
      fechaNacimento: apiDateToInput(json["apr_fecha_nac"]),
      perId: json["apr_per_id"] is int
          ? json["apr_per_id"]
          : int.parse(json["apr_per_id"]),
    );
  }
}
