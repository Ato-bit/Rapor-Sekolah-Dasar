import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/subject.dart';
import '../providers/rapor_provider.dart';
import '../widgets/empty_state.dart';

class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});
  Future<void> _form(BuildContext context, [Subject? subject]) async {
    final key = GlobalKey<FormState>();
    final name = TextEditingController(text: subject?.name ?? '');
    final kkm = TextEditingController(text: (subject?.kkm ?? 75).toString());
    await showDialog(context: context, builder: (d) => AlertDialog(
      title: Text(subject == null ? 'Tambah Mata Pelajaran' : 'Edit Mata Pelajaran'),
      content: Form(key: key, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(controller: name, decoration: const InputDecoration(labelText: 'Nama mata pelajaran'), validator: (v) => v == null || v.trim().isEmpty ? 'Nama mapel wajib diisi' : null),
        const SizedBox(height: 12),
        TextFormField(controller: kkm, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'KKM (0–100)'), validator: (v) {
          final n = int.tryParse(v ?? '');
          return n == null || n < 0 || n > 100 ? 'KKM harus berupa angka 0–100' : null;
        }),
      ])),
      actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('Batal')),
        FilledButton(onPressed: () async {
          if (!key.currentState!.validate()) return;
          try {
            await context.read<RaporProvider>().saveSubject(Subject(id: subject?.id, name: name.text.trim(), kkm: int.parse(kkm.text)));
            if (d.mounted) Navigator.pop(d);
          } catch (_) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nama mata pelajaran sudah ada.')));
          }
        }, child: const Text('Simpan'))],
    ));
    name.dispose(); kkm.dispose();
  }
  @override Widget build(BuildContext context) {
    final p = context.watch<RaporProvider>();
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(onPressed: () => _form(context), icon: const Icon(Icons.add), label: const Text('Mapel')),
      body: p.subjects.isEmpty ? const EmptyState('Belum ada mata pelajaran. Tambahkan mapel beserta KKM.') : ListView.builder(
        padding: const EdgeInsets.only(bottom: 90), itemCount: p.subjects.length,
        itemBuilder: (context, i) {
          final s = p.subjects[i];
          return Card(margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5), child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.menu_book)),
            title: Text(s.name), subtitle: Text('KKM: ${s.kkm}'),
            trailing: PopupMenuButton<String>(onSelected: (v) {
              if (v == 'edit') _form(context, s);
              if (v == 'delete') showDialog(context: context, builder: (d) => AlertDialog(
                title: const Text('Hapus mata pelajaran?'), content: Text('Nilai ${s.name} juga akan dihapus.'),
                actions: [TextButton(onPressed: () => Navigator.pop(d), child: const Text('Batal')),
                  FilledButton(onPressed: () { context.read<RaporProvider>().deleteSubject(s.id!); Navigator.pop(d); }, child: const Text('Hapus'))],
              ));
            }, itemBuilder: (_) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Hapus'))]),
          ));
        },
      ),
    );
  }
}
