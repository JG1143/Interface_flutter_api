import 'package:flutter/material.dart';

import '../../../data/model/imparte.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para editar o eliminar un registro de impartes.
class EditarImpartes extends StatelessWidget {
  final Imparte imparte;

  const EditarImpartes({super.key, required this.imparte});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Imparte>(config: imparteConfig, item: imparte);
  }
}
