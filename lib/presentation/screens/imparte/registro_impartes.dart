import 'package:flutter/material.dart';

import '../../../data/model/imparte.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para registrar impartes.
class RegistroImpartes extends StatelessWidget {
  const RegistroImpartes({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Imparte>(config: imparteConfig);
  }
}
