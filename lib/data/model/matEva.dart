class MatEva {
  final int id;
  final String uuid;
  final double nota;
  final int evaId;
  final int matId;

  MatEva({
    required this.id,
    required this.uuid,
    required this.nota,
    required this.evaId,
    required this.matId,
  });

  factory MatEva.fromJson(Map<String, dynamic> json) {
    return MatEva(
      id: json["mate_id"] is int
          ? json["mate_id"]
          : int.parse(json["mate_id"]),
      uuid: json["mate_uuid"],
      nota: json["mate_nota"] is double
          ? json["mate_nota"]
          : double.parse(json["mate_nota"]),
      evaId: json["mate_eva_id"] is int
          ? json["mate_eva_id"]
          : int.parse(json["mate_eva_id"]),
      matId: json["mate_mat_id"] is int
          ? json["mate_mat_id"]
          : int.parse(json["mate_mat_id"]),
    );
  }
}
