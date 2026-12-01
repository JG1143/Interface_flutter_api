import 'package:flutter/material.dart';

import '../presentation/screens/aprendiz/pantalla_aprendices.dart';
import '../presentation/screens/aprendiz/registro_aprendices.dart';
import '../presentation/screens/cursos/pantalla_cursos.dart';
import '../presentation/screens/cursos/registro_cursos.dart';
import '../presentation/screens/dashboard/pantalla_dashboard.dart';
import '../presentation/screens/evaluacion/pantalla_evaluaciones.dart';
import '../presentation/screens/evaluacion/registro_evaluaciones.dart';
import '../presentation/screens/imparte/pantalla_impartes.dart';
import '../presentation/screens/imparte/registro_impartes.dart';
import '../presentation/screens/instructor/pantalla_instructores.dart';
import '../presentation/screens/instructor/registro_instructores.dart';
import '../presentation/screens/mat_eva/pantalla_mat_evas.dart';
import '../presentation/screens/mat_eva/registro_mat_evas.dart';
import '../presentation/screens/matricula/pantalla_matriculas.dart';
import '../presentation/screens/matricula/registro_matriculas.dart';
import '../presentation/screens/persona/pantalla_personas.dart';
import '../presentation/screens/persona/registro_personas.dart';

class AppRoutes {
  static const home = '/'; 
  static const pantallaPersonas = '/personas';
  static const registroPersonas = '/personas/registro';
  static const pantallaCursos = '/cursos';
  static const registroCursos = '/cursos/registro';
  static const pantallaAprendices = '/aprendices';
  static const registroAprendices = '/aprendices/registro';
  static const pantallaInstructores = '/instructores';
  static const registroInstructores = '/instructores/registro';
  static const pantallaEvaluaciones = '/evaluaciones';
  static const registroEvaluaciones = '/evaluaciones/registro';
  static const pantallaImpartes = '/impartes';
  static const registroImpartes = '/impartes/registro';
  static const pantallaMatriculas = '/matriculas';
  static const registroMatriculas = '/matriculas/registro';
  static const pantallaMatEvas = '/matevas';
  static const registroMatEvas = '/matevas/registro';

  static Map<String, WidgetBuilder> routes = {
    home: (_) => const PantallaDashboard(),
    pantallaPersonas: (_) => const PantallaPersonas(),
    registroPersonas: (_) => const RegistroPersonas(),
    pantallaCursos: (_) => const PantallaCursos(),
    registroCursos: (_) => const RegistroCursos(),
    pantallaAprendices: (_) => const PantallaAprendices(),
    registroAprendices: (_) => const RegistroAprendices(),
    pantallaInstructores: (_) => const PantallaInstructores(),
    registroInstructores: (_) => const RegistroInstructores(),
    pantallaEvaluaciones: (_) => const PantallaEvaluaciones(),
    registroEvaluaciones: (_) => const RegistroEvaluaciones(),
    pantallaImpartes: (_) => const PantallaImpartes(),
    registroImpartes: (_) => const RegistroImpartes(),
    pantallaMatriculas: (_) => const PantallaMatriculas(),
    registroMatriculas: (_) => const RegistroMatriculas(),
    pantallaMatEvas: (_) => const PantallaMatEvas(),
    registroMatEvas: (_) => const RegistroMatEvas(),
  };
}
