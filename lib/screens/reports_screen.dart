import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/rapor_provider.dart';
import '../models/student.dart';
import '../models/grade.dart';
import '../logic/grade_rules.dart';
import '../widgets/empty_state.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});
  double _average(Student s, RaporProvider p) {
    final own = p.grades.where((g) => g.studentId == s.id).toList();
    if (own.isEmpty) return 0;
    return own.map((g) => GradeRules.calculate(task1: g.task1, task2: g.task2, task3: g.task3, uts: g.uts, uas: g.uas).finalScore).reduce((a, b) => a + b) / own.length;
  }
  double _uas(Student s, RaporProvider p) {
    final own = p.grades.where((g) => g.studentId == s.id).toList();
    if (own.isEmpty) return 0;
    return own.map((g) => g.uas).reduce((a, b) => a + b) / own.length;
  }
  @override Widget build(BuildContext context) {
    final p = context.watch<RaporProvider>();
    if (p.students.isEmpty) return const EmptyState('Belum ada data siswa untuk ditampilkan pada rapor.');
    final ranked = GradeRules.rank<Student>(items: p.students, averageFinal: (s) => _average(s, p), averageUas: (s) => _uas(s, p));
    return ListView(padding: const EdgeInsets.all(12), children: [
      Text('Ranking Kelas', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      ...ranked.asMap().entries.map((e) => Card(child: ListTile(
        leading: CircleAvatar(child: Text('${e.key + 1}')),
        title: Text(e.value.name), subtitle: Text('Kelas ${e.value.className}'),
        trailing: Text(_average(e.value, p).toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ))),
      const SizedBox(height: 18),
      Text('Rapor Per Siswa', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      ...p.students.map((s) => _StudentReport(student: s, grades: p.grades.where((g) => g.studentId == s.id).toList(), subjects: p.subjects)),
    ]);
  }
}

class _StudentReport extends StatelessWidget {
  final Student student; final List<Grade> grades; final List<dynamic> subjects;
  const _StudentReport({required this.student, required this.grades, required this.subjects});
  @override Widget build(BuildContext context) {
    return Card(child: ExpansionTile(
      title: Text(student.name), subtitle: Text('NIS ${student.nis} • Kelas ${student.className}'),
      children: [
        if (grades.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('Belum ada nilai untuk siswa ini.')),
        ...grades.map((g) {
          final subject = subjects.where((s) => s.id == g.subjectId).firstOrNull;
          if (subject == null) return const SizedBox.shrink();
          final r = GradeRules.calculate(task1: g.task1, task2: g.task2, task3: g.task3, uts: g.uts, uas: g.uas, kkm: subject.kkm);
          return ListTile(
            title: Text(subject.name),
            subtitle: Text('Tugas: ${g.task1.toStringAsFixed(0)}, ${g.task2.toStringAsFixed(0)}, ${g.task3.toStringAsFixed(0)} | UTS: ${g.uts.toStringAsFixed(0)} | UAS: ${g.uas.toStringAsFixed(0)}\nKKM ${subject.kkm} • ${r.passed ? 'Tuntas' : 'Belum tuntas'}'),
            isThreeLine: true,
            trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text('${r.finalScore}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text('Predikat ${r.predicate}'),
            ]),
          );
        }),
      ],
    ));
  }
}
