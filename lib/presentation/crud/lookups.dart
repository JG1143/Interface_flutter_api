import '../../core/services/aprendiz_service.dart';
import '../../core/services/curso_service.dart';
import '../../core/services/evaluacion_service.dart';
import '../../core/services/instructor_service.dart';
import '../../core/services/matricula_service.dart';
import '../../core/services/persona_service.dart';
import '../../data/model/aprendiz.dart';
import '../../data/model/curso.dart';
import '../../data/model/evaluacion.dart';
import '../../data/model/instructor.dart';
import '../../data/model/matricula.dart';
import '../../data/model/persona.dart';

/// Opción de un selector de relación (clave foránea).
class Option {
  final int id;
  final String label;
  final String? sub;

  const Option(this.id, this.label, [this.sub]);
}

/// Índice para convertir ids en nombres legibles.
class NameIndex {
  final Map<int, Persona> personas;
  final Map<int, Aprendiz> aprendices;
  final Map<int, Instructor> instructores;
  final Map<int, Curso> cursos;
  final Map<int, Evaluacion> evaluaciones;
  final Map<int, Matricula> matriculas;

  NameIndex({
    required this.personas,
    required this.aprendices,
    required this.instructores,
    required this.cursos,
    required this.evaluaciones,
    required this.matriculas,
  });

  String persona(int id) {
    final x = personas[id];
    if (x == null) return 'Persona #$id';
    final name = '${x.nombre} ${x.apellido}'.trim();
    return name.isEmpty ? 'Persona #$id' : name;
  }

  String aprendiz(int id) {
    final x = aprendices[id];
    return x == null ? 'Aprendiz #$id' : persona(x.perId);
  }

  String instructor(int id) {
    final x = instructores[id];
    return x == null ? 'Instructor #$id' : persona(x.perId);
  }

  String curso(int id) => cursos[id]?.nombre ?? 'Curso #$id';

  String evaluacion(int id) => evaluaciones[id]?.nombre ?? 'Evaluación #$id';

  String matricula(int id) {
    final m = matriculas[id];
    if (m == null) return 'Matrícula #$id';
    return '${aprendiz(m.aprId)} · ${curso(m.curId)}';
  }

  // ---- Opciones para los selectores ----
  List<Option> _sorted(List<Option> l) {
    l.sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    return l;
  }

  List<Option> personaOptions() => _sorted([
        for (final p in personas.values)
          Option(p.id, persona(p.id), 'Documento ${p.documento}'),
      ]);

  List<Option> cursoOptions() => _sorted([
        for (final c in cursos.values) Option(c.id, c.nombre, 'Cód. ${c.codigo}'),
      ]);

  List<Option> instructorOptions() => _sorted([
        for (final i in instructores.values)
          Option(i.id, persona(i.perId), i.especialidad),
      ]);

  List<Option> aprendizOptions() => _sorted([
        for (final a in aprendices.values)
          Option(a.id, persona(a.perId), 'Aprendiz #${a.id}'),
      ]);

  List<Option> evaluacionOptions() => _sorted([
        for (final e in evaluaciones.values)
          Option(e.id, e.nombre, 'Cód. ${e.codigo}'),
      ]);

  List<Option> matriculaOptions() => _sorted([
        for (final m in matriculas.values)
          Option(m.id, aprendiz(m.aprId), curso(m.curId)),
      ]);
}

/// Carga (y cachea) las listas necesarias para resolver relaciones.
class Lookups {
  static Future<NameIndex>? _index;

  static Future<NameIndex> index() => _index ??= _load();

  /// Invalida la caché (llamar tras crear, editar o eliminar).
  static void clear() => _index = null;

  static Future<NameIndex> _load() async {
    var failed = false;

    Future<List<T>> safe<T>(Future<List<T>> f) async {
      try {
        return await f;
      } catch (_) {
        failed = true;
        return <T>[];
      }
    }

    // Se lanzan todas a la vez.
    final fp = safe(personaService.getPersonas());
    final fa = safe(aprendizService.getAprendiz());
    final fi = safe(instructorService.getInstructores());
    final fc = safe(cursoService.getCursos());
    final fe = safe(evaluacionService.getEvaluaciones());
    final fm = safe(matriculaService.getMatricula());

    final personas = await fp;
    final aprendices = await fa;
    final instructores = await fi;
    final cursos = await fc;
    final evaluaciones = await fe;
    final matriculas = await fm;

    // Si algo falló, no se guarda en caché para reintentar la próxima vez.
    if (failed) _index = null;

    return NameIndex(
      personas: {for (final x in personas) x.id: x},
      aprendices: {for (final x in aprendices) x.id: x},
      instructores: {for (final x in instructores) x.id: x},
      cursos: {for (final x in cursos) x.id: x},
      evaluaciones: {for (final x in evaluaciones) x.id: x},
      matriculas: {for (final x in matriculas) x.id: x},
    );
  }
}
