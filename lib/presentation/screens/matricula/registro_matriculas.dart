import 'package:flutter/material.dart';

import '../../../data/model/matricula.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para registrar matriculas.
class RegistroMatriculas extends StatelessWidget {
  const RegistroMatriculas({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Matricula>(config: matriculaConfig);
  }
}
