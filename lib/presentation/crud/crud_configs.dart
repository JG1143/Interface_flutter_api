import 'package:flutter/material.dart';

import '../../core/services/aprendiz_service.dart';
import '../../core/services/curso_service.dart';
import '../../core/services/evaluacion_service.dart';
import '../../core/services/impartes_services.dart';
import '../../core/services/instructor_service.dart';
import '../../core/services/matEva_service.dart';
import '../../core/services/matricula_service.dart';
import '../../core/services/persona_service.dart';
import '../../core/utils/api_date.dart';
import '../../data/model/aprendiz.dart';
import '../../data/model/curso.dart';
import '../../data/model/evaluacion.dart';
import '../../data/model/imparte.dart';
import '../../data/model/instructor.dart';
import '../../data/model/matEva.dart';
import '../../data/model/matricula.dart';
import '../../data/model/persona.dart';
import '../widgets/ui_kit.dart';
import 'crud_config.dart';

// ---------------------------------------------------------------------------
// Utilidades de presentación
// ---------------------------------------------------------------------------

String _initials(String a, [String b = '']) {
  String f(String s) => s.trim().isEmpty ? '' : s.trim()[0].toUpperCase();
  if (b.trim().isEmpty) {
    // Un solo texto: usar las iniciales de las dos primeras palabras.
    final w = a.trim().split(RegExp(r'\s+')).where((x) => x.isNotEmpty).toList();
    final r = w.take(2).map(f).join();
    return r.isEmpty ? '?' : r;
  }
  final r = '${f(a)}${f(b)}';
  return r.isEmpty ? '?' : r;
}

const _months = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

String _shortDate(String value) {
  final d = DateTime.tryParse(value);
  if (d == null) return formatDateInSpanish(value);
  return '${d.day} ${_months[d.month - 1]} ${d.year}';
}

int? _age(String value) {
  final d = DateTime.tryParse(value);
  if (d == null) return null;
  final now = DateTime.now();
  var a = now.year - d.year;
  if (now.month < d.month || (now.month == d.month && now.day < d.day)) a--;
  return a < 0 ? null : a;
}

String _join(List<String?> parts) =>
    parts.where((s) => s != null && s.trim().isNotEmpty).join(' ');

Color _estadoColor(String estado) {
  final e = estado.toLowerCase();
  if (e.contains('activ') || e.contains('aprob')) return const Color(0xFF34C759);
  if (e.contains('pend') || e.contains('proceso')) return const Color(0xFFFF9F0A);
  if (e.contains('final') || e.contains('complet')) return const Color(0xFF0A84FF);
  if (e.contains('cancel') || e.contains('retir') || e.contains('desert')) {
    return const Color(0xFFFF453A);
  }
  return const Color(0xFF8E8E93);
}

// ---------------------------------------------------------------------------
// 1) PERSONAS  ->  /personas
// ---------------------------------------------------------------------------
final personaConfig = CrudConfig<Persona>(
  title: 'Personas',
  newLabel: 'Nueva persona',
  editLabel: 'Editar persona',
  singular: 'persona',
  icon: Icons.people_alt_rounded,
  color: const Color(0xFF0A84FF),
  route: '/personas',
  registerRoute: '/personas/registro',
  emptyMessage: 'Aún no hay personas registradas.',
  load: personaService.getPersonas,
  uuid: (p) => p.uuid,
  row: (p, ix) => RowData(
    title: _join([p.nombre, p.snombre, p.apellido, p.sapellido]),
    subtitle: 'Documento ${p.documento}',
    leadingText: _initials(p.nombre, p.apellido),
  ),
  fields: [
    FieldDef<Persona>(
      key: 'pri_nombre',
      label: 'Primer nombre',
      type: FieldType.text,
      initial: (p) => p.nombre,
    ),
    FieldDef<Persona>(
      key: 'seg_nombre',
      label: 'Segundo nombre',
      type: FieldType.text,
      required: false,
      hint: 'Opcional',
      initial: (p) => p.snombre,
    ),
    FieldDef<Persona>(
      key: 'pri_apellido',
      label: 'Primer apellido',
      type: FieldType.text,
      initial: (p) => p.apellido,
    ),
    FieldDef<Persona>(
      key: 'seg_apellido',
      label: 'Segundo apellido',
      type: FieldType.text,
      required: false,
      hint: 'Opcional',
      initial: (p) => p.sapellido,
    ),
    FieldDef<Persona>(
      key: 'documento',
      label: 'Documento',
      type: FieldType.integer,
      hint: 'Número de documento',
      initial: (p) => p.documento,
    ),
  ],
  create: personaService.registrar,
  update: personaService.editar,
  remove: personaService.eliminar,
);

// ---------------------------------------------------------------------------
// 2) APRENDICES  ->  /aprendices
// ---------------------------------------------------------------------------
final aprendizConfig = CrudConfig<Aprendiz>(
  title: 'Aprendices',
  newLabel: 'Nuevo aprendiz',
  editLabel: 'Editar aprendiz',
  singular: 'aprendiz',
  icon: Icons.school_rounded,
  color: const Color(0xFF30B0C7),
  route: '/aprendices',
  registerRoute: '/aprendices/registro',
  emptyMessage: 'Aún no hay aprendices registrados.',
  load: aprendizService.getAprendiz,
  uuid: (a) => a.uuid,
  row: (a, ix) {
    final age = _age(a.fechaNacimento);
    return RowData(
      title: ix.persona(a.perId),
      subtitle: 'Nació el ${_shortDate(a.fechaNacimento)}',
      badge: age == null ? null : '$age años',
      badgeColor: const Color(0xFF30B0C7),
      leadingText: _initials(ix.persona(a.perId)),
    );
  },
  fields: [
    FieldDef<Aprendiz>(
      key: 'fecha_nac',
      label: 'Fecha de nacimiento',
      type: FieldType.date,
      initial: (a) => a.fechaNacimento,
    ),
    FieldDef<Aprendiz>(
      key: 'per_id',
      label: 'Persona',
      type: FieldType.relation,
      options: (ix) => ix.personaOptions(),
      initial: (a) => a.perId,
    ),
  ],
  create: aprendizService.registrar,
  update: aprendizService.editar,
  remove: aprendizService.eliminar,
);

// ---------------------------------------------------------------------------
// 3) INSTRUCTORES  ->  /instructores
// ---------------------------------------------------------------------------
final instructorConfig = CrudConfig<Instructor>(
  title: 'Instructores',
  newLabel: 'Nuevo instructor',
  editLabel: 'Editar instructor',
  singular: 'instructor',
  icon: Icons.badge_rounded,
  color: const Color(0xFF5E5CE6),
  route: '/instructores',
  registerRoute: '/instructores/registro',
  emptyMessage: 'Aún no hay instructores registrados.',
  load: instructorService.getInstructores,
  uuid: (i) => i.uuid,
  row: (i, ix) => RowData(
    title: ix.persona(i.perId),
    subtitle: i.especialidad,
    leadingText: _initials(ix.persona(i.perId)),
  ),
  fields: [
    FieldDef<Instructor>(
      key: 'especialidad',
      label: 'Especialidad',
      type: FieldType.text,
      initial: (i) => i.especialidad,
    ),
    FieldDef<Instructor>(
      key: 'per_id',
      label: 'Persona',
      type: FieldType.relation,
      options: (ix) => ix.personaOptions(),
      initial: (i) => i.perId,
    ),
  ],
  create: instructorService.registrar,
  update: instructorService.editar,
  remove: instructorService.eliminar,
);

// ---------------------------------------------------------------------------
// 4) CURSOS  ->  /cursos
// ---------------------------------------------------------------------------
final cursoConfig = CrudConfig<Curso>(
  title: 'Cursos',
  newLabel: 'Nuevo curso',
  editLabel: 'Editar curso',
  singular: 'curso',
  icon: Icons.menu_book_rounded,
  color: const Color(0xFFFF9F0A),
  route: '/cursos',
  registerRoute: '/cursos/registro',
  emptyMessage: 'Aún no hay cursos registrados.',
  load: cursoService.getCursos,
  uuid: (c) => c.uuid,
  row: (c, ix) => RowData(
    title: c.nombre,
    subtitle: c.descripcion,
    badge: 'Duración ${c.duracion}',
    badgeColor: const Color(0xFFFF9F0A),
    trailing: fmtMoney(c.costo),
  ),
  fields: [
    FieldDef<Curso>(
      key: 'nombre',
      label: 'Nombre del curso',
      type: FieldType.text,
      initial: (c) => c.nombre,
    ),
    FieldDef<Curso>(
      key: 'codigo',
      label: 'Código',
      type: FieldType.integer,
      initial: (c) => c.codigo,
    ),
    FieldDef<Curso>(
      key: 'duracion',
      label: 'Duración',
      type: FieldType.integer,
      initial: (c) => c.duracion,
    ),
    FieldDef<Curso>(
      key: 'costo',
      label: 'Costo',
      type: FieldType.decimal,
      prefix: '\$ ',
      min: 0,
      initial: (c) => c.costo,
    ),
    FieldDef<Curso>(
      key: 'descripcion',
      label: 'Descripción',
      type: FieldType.multiline,
      initial: (c) => c.descripcion,
    ),
  ],
  create: cursoService.registrar,
  update: cursoService.editar,
  remove: cursoService.eliminar,
);

// ---------------------------------------------------------------------------
// 5) EVALUACIONES  ->  /evaluaciones
// ---------------------------------------------------------------------------
final evaluacionConfig = CrudConfig<Evaluacion>(
  title: 'Evaluaciones',
  newLabel: 'Nueva evaluación',
  editLabel: 'Editar evaluación',
  singular: 'evaluación',
  icon: Icons.assignment_rounded,
  color: const Color(0xFFBF5AF2),
  route: '/evaluaciones',
  registerRoute: '/evaluaciones/registro',
  emptyMessage: 'Aún no hay evaluaciones registradas.',
  load: evaluacionService.getEvaluaciones,
  uuid: (e) => e.uuid,
  row: (e, ix) => RowData(
    title: e.nombre,
    subtitle: 'Cód. ${e.codigo} · ${_shortDate(e.fecha)}',
    badge: '${fmtNum(e.porcentaje)}%',
    badgeColor: const Color(0xFFBF5AF2),
  ),
  fields: [
    FieldDef<Evaluacion>(
      key: 'nombre',
      label: 'Nombre',
      type: FieldType.text,
      initial: (e) => e.nombre,
    ),
    FieldDef<Evaluacion>(
      key: 'codigo',
      label: 'Código',
      type: FieldType.integer,
      initial: (e) => e.codigo,
    ),
    FieldDef<Evaluacion>(
      key: 'porcentaje',
      label: 'Porcentaje',
      type: FieldType.integer,
      suffix: ' %',
      min: 0,
      max: 100,
      initial: (e) => e.porcentaje.toInt(),
    ),
    FieldDef<Evaluacion>(
      key: 'fecha',
      label: 'Fecha',
      type: FieldType.date,
      defaultValue: 'today',
      initial: (e) => e.fecha,
    ),
  ],
  create: evaluacionService.registrar,
  update: evaluacionService.editar,
  remove: evaluacionService.eliminar,
);

// ---------------------------------------------------------------------------
// 6) IMPARTES  ->  /impartes
// ---------------------------------------------------------------------------
final imparteConfig = CrudConfig<Imparte>(
  title: 'Impartes',
  newLabel: 'Nueva asignación',
  editLabel: 'Editar asignación',
  singular: 'asignación',
  icon: Icons.cast_for_education_rounded,
  color: const Color(0xFF34C759),
  route: '/impartes',
  registerRoute: '/impartes/registro',
  emptyMessage: 'Aún no hay instructores asignados a cursos.',
  load: imparteService.getImpartes,
  uuid: (i) => i.uuid,
  row: (i, ix) => RowData(
    title: ix.instructor(i.insId),
    subtitle: '${ix.curso(i.curId)} · ${_shortDate(i.fechaAsignacion)}',
    badge: i.rol,
    badgeColor: const Color(0xFF34C759),
  ),
  fields: [
    FieldDef<Imparte>(
      key: 'rol',
      label: 'Rol',
      type: FieldType.text,
      hint: 'Ej. Instructor líder',
      initial: (i) => i.rol,
    ),
    FieldDef<Imparte>(
      key: 'fecha_asignacion',
      label: 'Fecha de asignación',
      type: FieldType.date,
      defaultValue: 'today',
      initial: (i) => i.fechaAsignacion,
    ),
    FieldDef<Imparte>(
      key: 'cur_id',
      label: 'Curso',
      type: FieldType.relation,
      options: (ix) => ix.cursoOptions(),
      initial: (i) => i.curId,
    ),
    FieldDef<Imparte>(
      key: 'ins_id',
      label: 'Instructor',
      type: FieldType.relation,
      options: (ix) => ix.instructorOptions(),
      initial: (i) => i.insId,
    ),
  ],
  create: imparteService.registrar,
  update: imparteService.editar,
  remove: imparteService.eliminar,
);

// ---------------------------------------------------------------------------
// 7) MATRÍCULAS (t_matricula)  ->  /matriculas
// ---------------------------------------------------------------------------
final matriculaConfig = CrudConfig<Matricula>(
  title: 'Matrículas',
  newLabel: 'Nueva matrícula',
  editLabel: 'Editar matrícula',
  singular: 'matrícula',
  icon: Icons.fact_check_rounded,
  color: const Color(0xFFFF6482),
  route: '/matriculas',
  registerRoute: '/matriculas/registro',
  emptyMessage: 'Aún no hay matrículas registradas.',
  load: matriculaService.getMatricula,
  uuid: (m) => m.uuid,
  row: (m, ix) => RowData(
    title: ix.aprendiz(m.aprId),
    subtitle: '${ix.curso(m.curId)} · ${_shortDate(m.fechaInscripcion)}',
    badge: m.estado,
    badgeColor: _estadoColor(m.estado),
  ),
  fields: [
    FieldDef<Matricula>(
      key: 'estado',
      label: 'Estado',
      type: FieldType.choice,
      choices: const ['Activa', 'Pendiente', 'Finalizada', 'Cancelada'],
      defaultValue: 'Activa',
      initial: (m) => m.estado,
    ),
    FieldDef<Matricula>(
      key: 'fecha_inscripcion',
      label: 'Fecha de inscripción',
      type: FieldType.date,
      defaultValue: 'today',
      initial: (m) => m.fechaInscripcion,
    ),
    FieldDef<Matricula>(
      key: 'apr_id',
      label: 'Aprendiz',
      type: FieldType.relation,
      options: (ix) => ix.aprendizOptions(),
      initial: (m) => m.aprId,
    ),
    FieldDef<Matricula>(
      key: 'cur_id',
      label: 'Curso',
      type: FieldType.relation,
      options: (ix) => ix.cursoOptions(),
      initial: (m) => m.curId,
    ),
  ],
  create: matriculaService.registrar,
  update: matriculaService.editar,
  remove: matriculaService.eliminar,
);

// ---------------------------------------------------------------------------
// 8) NOTAS DE MATRÍCULA (mat_eva)  ->  /matevas
// ---------------------------------------------------------------------------
final matEvaConfig = CrudConfig<MatEva>(
  title: 'Notas de matrícula',
  newLabel: 'Nueva nota',
  editLabel: 'Editar nota',
  singular: 'nota',
  icon: Icons.grade_rounded,
  color: const Color(0xFFE0A526),
  route: '/matevas',
  registerRoute: '/matevas/registro',
  emptyMessage: 'Aún no hay notas registradas.',
  load: matEvaService.getMatEvas,
  uuid: (n) => n.uuid,
  row: (n, ix) => RowData(
    title: ix.evaluacion(n.evaId),
    subtitle: ix.matricula(n.matId),
    leadingText: fmtNum(n.nota),
  ),
  fields: [
    FieldDef<MatEva>(
      key: 'nota',
      label: 'Nota',
      type: FieldType.decimal,
      min: 0,
      hint: 'Ej. 4.5',
      initial: (n) => n.nota,
    ),
    FieldDef<MatEva>(
      key: 'eva_id',
      label: 'Evaluación',
      type: FieldType.relation,
      options: (ix) => ix.evaluacionOptions(),
      initial: (n) => n.evaId,
    ),
    FieldDef<MatEva>(
      key: 'mat_id',
      label: 'Matrícula',
      type: FieldType.relation,
      options: (ix) => ix.matriculaOptions(),
      initial: (n) => n.matId,
    ),
  ],
  create: matEvaService.registrar,
  update: matEvaService.editar,
  remove: matEvaService.eliminar,
);

/// Orden en el que aparecen en el dashboard y el menú.
final List<CrudConfig<dynamic>> allConfigs = [
  personaConfig,
  aprendizConfig,
  instructorConfig,
  cursoConfig,
  evaluacionConfig,
  imparteConfig,
  matriculaConfig,
  matEvaConfig,
];
