import 'package:flutter/material.dart';

import '../../../data/model/instructor.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para registrar instructores.
class RegistroInstructores extends StatelessWidget {
  const RegistroInstructores({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Instructor>(config: instructorConfig);
  }
}
