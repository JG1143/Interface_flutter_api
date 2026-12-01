import 'package:flutter/material.dart';

import '../../../data/model/evaluacion.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para registrar evaluaciones.
class RegistroEvaluaciones extends StatelessWidget {
  const RegistroEvaluaciones({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Evaluacion>(config: evaluacionConfig);
  }
}
