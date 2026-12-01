import 'package:flutter/material.dart';

import '../../../data/model/matricula.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_list_screen.dart';
import 'editar_matriculas.dart';

/// Lista de matriculas.
class PantallaMatriculas extends StatelessWidget {
  const PantallaMatriculas({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudListScreen<Matricula>(
      config: matriculaConfig,
      editBuilder: (matricula) => EditarMatriculas(matricula: matricula),
    );
  }
}
