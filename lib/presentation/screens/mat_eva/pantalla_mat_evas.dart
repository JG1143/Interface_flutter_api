import 'package:flutter/material.dart';

import '../../../data/model/matEva.dart';
import '../../crud/crud_configs.dart';
import '../../crud/crud_list_screen.dart';
import 'editar_mat_evas.dart';

/// Lista de matevas.
class PantallaMatEvas extends StatelessWidget {
  const PantallaMatEvas({super.key});

  @override
  Widget build(BuildContext context) {
    return CrudListScreen<MatEva>(
      config: matEvaConfig,
      editBuilder: (matEva) => EditarMatEvas(matEva: matEva),
    );
  }
}
