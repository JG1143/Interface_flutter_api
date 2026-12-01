import 'package:flutter/material.dart';

import '../../../data/model/curso.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para registrar cursos.
class RegistroCursos extends StatelessWidget {
  const RegistroCursos({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Curso>(config: cursoConfig);
  }
}
