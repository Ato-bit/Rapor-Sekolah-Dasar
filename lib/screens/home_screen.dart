import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/rapor_provider.dart';
import 'students_screen.dart';
import 'subjects_screen.dart';
import 'grades_screen.dart';
import 'reports_screen.dart';
import '../widgets/empty_state.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  int index = 0;
  final pages = const [DashboardTab(), StudentsScreen(), SubjectsScreen(), GradesScreen(), ReportsScreen()];
  @override
  Widget build(BuildContext context) {
    final p = context.watch<RaporProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Rapor Sekolah Dasar'), actions: [
        IconButton(onPressed: p.initialize, icon: const Icon(Icons.refresh), tooltip: 'Muat ulang'),
      ]),
      body: p.loading
        ? const Center(child: CircularProgressIndicator())
        : p.error != null
          ? EmptyState(p.error!)
          : IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.people_outline), label: 'Siswa'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'Mapel'),
          NavigationDestination(icon: Icon(Icons.edit_note), label: 'Nilai'),
          NavigationDestination(icon: Icon(Icons.assessment_outlined), label: 'Rapor'),
        ],
      ),
    );
  }
}

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});
  @override Widget build(BuildContext context) {
    final p = context.watch<RaporProvider>();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Selamat datang, Wali Kelas!', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Kelola data siswa, mata pelajaran, nilai, dan rapor dalam satu aplikasi.'),
      ]))),
      const SizedBox(height: 12),
      Row(children: [
        _StatCard(label: 'Siswa', value: p.students.length.toString(), icon: Icons.people),
        const SizedBox(width: 10),
        _StatCard(label: 'Mapel', value: p.subjects.length.toString(), icon: Icons.menu_book),
      ]),
      const SizedBox(height: 10),
      _StatCard(label: 'Nilai tersimpan', value: p.grades.length.toString(), icon: Icons.fact_check),
      const SizedBox(height: 18),
      const Text('Alur penggunaan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const ListTile(leading: Icon(Icons.looks_one), title: Text('Tambahkan data siswa')),
      const ListTile(leading: Icon(Icons.looks_two), title: Text('Tambahkan mata pelajaran dan KKM')),
      const ListTile(leading: Icon(Icons.looks_3), title: Text('Masukkan nilai tugas, UTS, dan UAS')),
      const ListTile(leading: Icon(Icons.looks_4), title: Text('Lihat rapor dan ranking kelas')),
    ]);
  }
}
class _StatCard extends StatelessWidget {
  final String label, value; final IconData icon;
  const _StatCard({required this.label, required this.value, required this.icon});
  @override Widget build(BuildContext context) => Expanded(child: Card(child: Padding(
    padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary), const SizedBox(height: 8),
      Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      Text(label),
    ]),
  )));
}
