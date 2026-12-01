import 'package:flutter/material.dart';

import '../../../data/model/evaluacion.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para editar o eliminar un registro de evaluaciones.
class EditarEvaluaciones extends StatelessWidget {
  final Evaluacion evaluacion;

  const EditarEvaluaciones({super.key, required this.evaluacion});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Evaluacion>(config: evaluacionConfig, item: evaluacion);
  }
}
