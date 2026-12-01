import '../../core/utils/api_date.dart';

class Imparte {
  final int id;
  final String uuid;
  final String rol;
  final String fechaAsignacion;
  final int curId;
  final int insId;

  Imparte({
    required this.id,
    required this.uuid,
    required this.rol,
    required this.fechaAsignacion,
    required this.curId,
    required this.insId,
  });

  factory Imparte.fromJson(Map<String, dynamic> json) {
    return Imparte(
      id: json["imp_id"] is int
          ? json["imp_id"]
          : int.parse(json["imp_id"]),
      uuid: json["imp_uuid"],
      rol: json["imp_rol"],
      fechaAsignacion: apiDateToInput(json["imp_fecha_asignacion"]),
      curId: json["imp_cur_id"] is int
          ? json["imp_cur_id"]
          : int.parse(json["imp_cur_id"]),
      insId: json["imp_ins_id"] is int
          ? json["imp_ins_id"]
          : int.parse(json["imp_ins_id"]),
    );
  }
}
