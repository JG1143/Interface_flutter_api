import 'package:flutter/material.dart';

import '../../../data/model/aprendiz.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para registrar aprendices.
class RegistroAprendices extends StatelessWidget {
  const RegistroAprendices({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Aprendiz>(config: aprendizConfig);
  }
}
