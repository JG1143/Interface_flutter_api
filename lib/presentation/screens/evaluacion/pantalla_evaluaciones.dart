import 'package:flutter/material.dart';

import '../../../data/model/evaluacion.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_list_screen.dart';
import 'editar_evaluaciones.dart';

/// Lista de evaluaciones.
class PantallaEvaluaciones extends StatelessWidget {
  const PantallaEvaluaciones({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudListScreen<Evaluacion>(
      config: evaluacionConfig,
      editBuilder: (evaluacion) => EditarEvaluaciones(evaluacion: evaluacion),
    );
  }
}
