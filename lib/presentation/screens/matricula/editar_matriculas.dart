import 'package:flutter/material.dart';

import '../../../data/model/matricula.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para editar o eliminar un registro de matriculas.
class EditarMatriculas extends StatelessWidget {
  final Matricula matricula;

  const EditarMatriculas({super.key, required this.matricula});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Matricula>(config: matriculaConfig, item: matricula);
  }
}
