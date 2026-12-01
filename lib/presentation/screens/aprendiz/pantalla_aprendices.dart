import 'package:flutter/material.dart';

import '../../../data/model/aprendiz.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_list_screen.dart';
import 'editar_aprendices.dart';

/// Lista de aprendices.
class PantallaAprendices extends StatelessWidget {
  const PantallaAprendices({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudListScreen<Aprendiz>(
      config: aprendizConfig,
      editBuilder: (aprendiz) => EditarAprendices(aprendiz: aprendiz),
    );
  }
}
