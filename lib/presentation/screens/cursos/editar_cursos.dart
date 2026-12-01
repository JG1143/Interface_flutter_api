import 'package:flutter/material.dart';

import '../../../data/model/curso.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para editar o eliminar un registro de cursos.
class EditarCursos extends StatelessWidget {
  final Curso curso;

  const EditarCursos({super.key, required this.curso});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Curso>(config: cursoConfig, item: curso);
  }
}
