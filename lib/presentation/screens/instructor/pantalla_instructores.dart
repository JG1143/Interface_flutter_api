import 'package:flutter/material.dart';

import '../../../data/model/instructor.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_list_screen.dart';
import 'editar_instructores.dart';

/// Lista de instructores.
class PantallaInstructores extends StatelessWidget {
  const PantallaInstructores({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudListScreen<Instructor>(
      config: instructorConfig,
      editBuilder: (instructor) => EditarInstructores(instructor: instructor),
    );
  }
}
