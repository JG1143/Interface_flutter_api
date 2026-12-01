import 'package:flutter/material.dart';

import '../../../data/model/persona.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para registrar personas.
class RegistroPersonas extends StatelessWidget {
  const RegistroPersonas({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Persona>(config: personaConfig);
  }
}
