
class Instructor {
  final int id;
  final String uuid;
  final String especialidad;
  final int perId;

  Instructor({
    required this.id,
    required this.uuid,
    required this.especialidad,
    required this.perId,
  });

  factory Instructor.fromJson(Map<String, dynamic> json) {
    return Instructor(
      id: json["ins_id"] is int
          ? json["ins_id"]
          : int.parse(json["ins_id"]),
      uuid: json["ins_uuid"],
      especialidad: json["ins_especialidad"],
      perId: json["ins_per_id"] is int
          ? json["ins_per_id"]
          : int.parse(json["ins_per_id"]),
    );
  }
}
