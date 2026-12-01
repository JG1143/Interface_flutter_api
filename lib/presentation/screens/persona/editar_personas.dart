import 'package:flutter/material.dart';

import '../../../data/model/persona.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_form_screen.dart';

/// Formulario para editar o eliminar un registro de personas.
class EditarPersonas extends StatelessWidget {
  final Persona persona;

  const EditarPersonas({super.key, required this.persona});

  @override
  Widget build(BuildContext context) {
    return CrudFormScreen<Persona>(config: personaConfig, item: persona);
  }
}
