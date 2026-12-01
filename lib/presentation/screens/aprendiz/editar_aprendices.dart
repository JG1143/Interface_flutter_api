import 'package:flutter/material.dart';

import '../../../data/model/aprendiz.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para editar o eliminar un registro de aprendices.
class EditarAprendices extends StatelessWidget {
  final Aprendiz aprendiz;

  const EditarAprendices({super.key, required this.aprendiz});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Aprendiz>(config: aprendizConfig, item: aprendiz);
  }
}
