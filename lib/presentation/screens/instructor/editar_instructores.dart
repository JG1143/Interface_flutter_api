import 'package:flutter/material.dart';

import '../../../data/model/instructor.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para editar o eliminar un registro de instructores.
class EditarInstructores extends StatelessWidget {
  final Instructor instructor;

  const EditarInstructores({super.key, required this.instructor});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Instructor>(config: instructorConfig, item: instructor);
  }
}
