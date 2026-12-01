class Persona {
  final int id;
  final String uuid;
  final String nombre;
  final String? snombre;
  final String apellido;
  final String? sapellido;
  final int documento;

  Persona({
    required this.id,
    required this.uuid,
    required this.nombre,
    this.snombre,
    required this.apellido,
    this.sapellido,
    required this.documento,
  });

  factory Persona.fromJson(Map<String, dynamic> json) {
    return Persona(
      id: json["per_id"] is int ? json["per_id"] : int.parse(json["per_id"]),
      uuid: json["per_uuid"],
      nombre: json["per_pri_nombre"],
      snombre: (json["per_seg_nombre"]) ?? "",
      apellido: json["per_pri_apellido"],
      sapellido: (json["per_seg_apellido"]) ?? "",
      documento: json["per_documento"] is int
          ? json["per_documento"]
          : int.parse(json["per_documento"]),
    );
  }
}

// class Usuario{
//   final int id_usuario;
//   final String primer_nombre;
//   final String segundo_nombre;
//   final String primer_apellido;
//   final String segundo_apellido;
//   final int identificacion;
//   final String correo;
//   final String rol;

//   Usuario({
//     required this.id_usuario,
//     required this.primer_nombre,
//     required this.segundo_nombre,
//     required this.primer_apellido,
//     required this.segundo_apellido,
//     required this.identificacion,
//     required this.correo,
//     required this.rol
//   });

//   factory Usuario.fromJson(Map<String, dynamic> json) {
//     return Usuario(
//       id_usuario: json["id_usuario"] is int  ? json["id_usuario"]: int.parse(json["id_usuario"]),
//       primer_nombre: json["Primer_nombre"],
//       segundo_nombre: json["Segundo_nombre"],
//       primer_apellido: json["Primer_apellido"],
//       segundo_apellido: json["Segundo_apellido"],
//       identificacion: json["Identificacion"] is int ? json["Identificacion"] : int.parse(json["Identificacion"]),
//       correo: json["Correo"],
//       rol: "admin"
//     );
//   }

// }

// class Usuario {
//   final int id;
//   final String fecha_inicio;
//   final String fecha_cierre;
//   final String estado;
//   final double saldo_inicial;

//   Usuario({
//     required this.id,
//     required this.fecha_inicio,
//     required this.fecha_cierre,
//     required this.estado,
//     required this.saldo_inicial,
//   });

//   factory Usuario.fromJson(Map<String, dynamic> json) {
//     return Usuario(
//       id: json["id"] is int ? json["id"] : int.parse(json["id"]),
//       fecha_inicio: "",
//       fecha_cierre: "",
//       estado: json["estado"],
//       saldo_inicial: json["saldo_inicial"] is double
//           ? json["saldo_inicial"]
//           : double.parse(json["saldo_inicial"]),
//     );
//   }

// }
