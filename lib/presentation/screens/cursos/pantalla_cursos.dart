import 'package:flutter/material.dart';

import '../../../data/model/curso.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_list_screen.dart';
import 'editar_cursos.dart';

/// Lista de cursos.
class PantallaCursos extends StatelessWidget {
  const PantallaCursos({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudListScreen<Curso>(
      config: cursoConfig,
      editBuilder: (curso) => EditarCursos(curso: curso),
    );
  }
}
