import 'package:flutter/material.dart';

import '../../../data/model/persona.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_list_screen.dart';
import 'editar_personas.dart';

/// Lista de personas.
class PantallaPersonas extends StatelessWidget {
  const PantallaPersonas({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudListScreen<Persona>(
      config: personaConfig,
      editBuilder: (persona) => EditarPersonas(persona: persona),
    );
  }
}
