import 'package:flutter/material.dart';

import '../../../data/model/matEva.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para registrar matevas.
class RegistroMatEvas extends StatelessWidget {
  const RegistroMatEvas({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<MatEva>(config: matEvaConfig);
  }
}
