class Curso {
  final int id;
  final String uuid;
  final String nombre;
  final int codigo;
  final int duracion;
  final double costo;
  final String descripcion;

  Curso({
    required this.id,
    required this.uuid,
    required this.nombre,
    required this.codigo,
    required this.duracion,
    required this.costo,
    required this.descripcion,
  });

  factory Curso.fromJson(Map<String, dynamic> json) {
    return Curso(
      id: json["cur_id"] is int
          ? json["cur_id"]
          : int.parse(json["cur_id"]),
      uuid: json["cur_uuid"],
      nombre: json["cur_nombre"],
      codigo: (json["cur_codigo"]) is int
          ? json["cur_codigo"]
          : int.parse(json["cur_codigo"]),
      costo: json["cur_costo"] is double
          ? json["cur_costo"]
          : double.parse(json["cur_costo"]),
      duracion: (json["cur_duracion"]) is int
          ? json["cur_duracion"]
          : int.parse(json["cur_duracion"]),
      descripcion: json["cur_descripcion"],
    );
  }
}
