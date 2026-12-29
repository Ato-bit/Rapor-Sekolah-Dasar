import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/student.dart';
import '../providers/rapor_provider.dart';
import '../widgets/empty_state.dart';

class StudentsScreen extends StatelessWidget {
  const StudentsScreen({super.key});
  Future<void> _form(BuildContext context, [Student? student]) async {
    final formKey = GlobalKey<FormState>();
    final nis = TextEditingController(text: student?.nis ?? '');
    final name = TextEditingController(text: student?.name ?? '');
    final cls = TextEditingController(text: student?.className ?? '4A');
    await showDialog(context: context, builder: (dialogContext) => AlertDialog(
      title: Text(student == null ? 'Tambah Siswa' : 'Edit Siswa'),
      content: Form(key: formKey, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(controller: nis, decoration: const InputDecoration(labelText: 'NIS'), validator: (v) => v == null || v.trim().isEmpty ? 'NIS wajib diisi' : null),
        const SizedBox(height: 12),
        TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Nama siswa'), validator: (v) => v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null),
        const SizedBox(height: 12),
        TextFormField(controller: cls, decoration: const InputDecoration(labelText: 'Kelas'), validator: (v) => v == null || v.trim().isEmpty ? 'Kelas wajib diisi' : null),
      ]))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
        FilledButton(onPressed: () async {
          if (!formKey.currentState!.validate()) return;
          try {
            await context.read<RaporProvider>().saveStudent(Student(id: student?.id, nis: nis.text.trim(), name: name.text.trim(), className: cls.text.trim()));
            if (dialogContext.mounted) Navigator.pop(dialogContext);
          } catch (_) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('NIS sudah digunakan atau data tidak valid.')));
          }
        }, child: const Text('Simpan')),
      ],
    ));
    nis.dispose(); name.dispose(); cls.dispose();
  }
  @override Widget build(BuildContext context) {
    final p = context.watch<RaporProvider>();
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _form(context), icon: const Icon(Icons.add), label: const Text('Siswa')),
      body: p.students.isEmpty ? const EmptyState('Belum ada siswa. Tekan tombol Siswa untuk menambahkan data.') : ListView.builder(
        padding: const EdgeInsets.only(bottom: 90),
        itemCount: p.students.length,
        itemBuilder: (context, i) {
          final s = p.students[i];
          return Card(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5), child: ListTile(
            leading: CircleAvatar(child: Text(s.name.isNotEmpty ? s.name[0].toUpperCase() : '?')),
            title: Text(s.name), subtitle: Text('NIS ${s.nis} • Kelas ${s.className}'),
            trailing: PopupMenuButton<String>(onSelected: (v) {
              if (v == 'edit') _form(context, s);
              if (v == 'delete') _confirmDelete(context, s);
            }, itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Hapus')),
            ]),
          ));
        },
      ),
    );
  }
  void _confirmDelete(BuildContext context, Student s) {
    showDialog(context: context, builder: (d) => AlertDialog(
      title: const Text('Hapus siswa?'), content: Text('Data nilai ${s.name} juga akan dihapus.'),
      actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('Batal')),
        FilledButton(onPressed: () { context.read<RaporProvider>().deleteStudent(s.id!); Navigator.pop(d); }, child: const Text('Hapus'))],
    ));
  }
}
