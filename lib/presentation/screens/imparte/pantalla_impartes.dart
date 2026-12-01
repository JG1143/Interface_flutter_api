import 'package:flutter/material.dart';

import '../../../data/model/imparte.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_list_screen.dart';
import 'editar_impartes.dart';

/// Lista de impartes.
class PantallaImpartes extends StatelessWidget {
  const PantallaImpartes({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudListScreen<Imparte>(
      config: imparteConfig,
      editBuilder: (imparte) => EditarImpartes(imparte: imparte),
    );
  }
}
