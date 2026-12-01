import 'package:flutter/material.dart';

import '../../../data/model/matEva.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para editar o eliminar un registro de matevas.
class EditarMatEvas extends StatelessWidget {
  final MatEva matEva;

  const EditarMatEvas({super.key, required this.matEva});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<MatEva>(config: matEvaConfig, item: matEva);
  }
}
