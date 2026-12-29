import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/grade.dart';
import '../providers/rapor_provider.dart';
import '../logic/grade_rules.dart';
import '../widgets/empty_state.dart';

class GradesScreen extends StatelessWidget {
  const GradesScreen({super.key});
  Future<void> _edit(BuildContext context, int studentId, int subjectId, [Grade? old]) async {
    final key = GlobalKey<FormState>();
    final ctrls = [
      TextEditingController(text: old?.task1.toString() ?? ''),
      TextEditingController(text: old?.task2.toString() ?? ''),
      TextEditingController(text: old?.task3.toString() ?? ''),
      TextEditingController(text: old?.uts.toString() ?? ''),
      TextEditingController(text: old?.uas.toString() ?? ''),
    ];
    const labels = ['Tugas 1', 'Tugas 2', 'Tugas 3', 'UTS', 'UAS'];
    await showDialog(context: context, builder: (d) => AlertDialog(
      title: const Text('Input Nilai'),
      content: Form(key: key, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: List.generate(5, (i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextFormField(controller: ctrls[i], keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: labels[i]), validator: (v) {
          final n = double.tryParse((v ?? '').replaceAll(',', '.'));
          return n == null || n < 0 || n > 100 ? 'Masukkan angka 0 sampai 100' : null;
        }),
      ))))),
      actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('Batal')),
        FilledButton(onPressed: () async {
          if (!key.currentState!.validate()) return;
          final values = ctrls.map((c) => double.parse(c.text.replaceAll(',', '.'))).toList();
          try {
            for (final v in values) { GradeRules.validateScore(v); }
            await context.read<RaporProvider>().saveGrade(Grade(studentId: studentId, subjectId: subjectId, task1: values[0], task2: values[1], task3: values[2], uts: values[3], uas: values[4]));
            if (d.mounted) Navigator.pop(d);
          } catch (e) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
          }
        }, child: const Text('Simpan'))],
    ));
    for (final c in ctrls) { c.dispose(); }
  }
  @override Widget build(BuildContext context) {
    final p = context.watch<RaporProvider>();
    if (p.students.isEmpty || p.subjects.isEmpty) return const EmptyState('Tambahkan minimal satu siswa dan satu mata pelajaran sebelum input nilai.');
    return ListView(padding: const EdgeInsets.all(12), children: [
      const Padding(padding: EdgeInsets.all(8), child: Text('Pilih siswa dan mata pelajaran untuk memasukkan atau memperbarui nilai.', style: TextStyle(fontWeight: FontWeight.w500))),
      ...p.students.map((student) => Card(child: ExpansionTile(
        leading: const CircleAvatar(child: Icon(Icons.person)),
        title: Text(student.name), subtitle: Text('Kelas ${student.className}'),
        children: p.subjects.map((subject) {
          final matches = p.grades.where((g) => g.studentId == student.id && g.subjectId == subject.id);
          final grade = matches.isEmpty ? null : matches.first;
          final result = grade == null ? null : GradeRules.calculate(task1: grade.task1, task2: grade.task2, task3: grade.task3, uts: grade.uts, uas: grade.uas, kkm: subject.kkm);
          return ListTile(
            title: Text(subject.name), subtitle: Text(grade == null ? 'Belum ada nilai' : 'Nilai akhir ${result!.finalScore} • ${result.predicate} • ${result.passed ? 'Tuntas' : 'Belum tuntas'}'),
            trailing: IconButton(icon: Icon(grade == null ? Icons.add_circle_outline : Icons.edit_outlined), onPressed: () => _edit(context, student.id!, subject.id!, grade)),
          );
        }).toList(),
      ))),
    ]);
  }
}
