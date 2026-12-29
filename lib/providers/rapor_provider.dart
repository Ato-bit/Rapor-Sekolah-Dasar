import 'package:flutter/foundation.dart';
import '../models/student.dart';
import '../models/subject.dart';
import '../models/grade.dart';
import '../services/database_service.dart';

class RaporProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  List<Student> students = [];
  List<Subject> subjects = [];
  List<Grade> grades = [];
  bool loading = true;
  String? error;

  Future<void> initialize() async {
    loading = true; error = null; notifyListeners();
    try {
      await refresh();
    } catch (e) {
      error = 'Gagal memuat data: $e';
    } finally {
      loading = false; notifyListeners();
    }
  }

  Future<void> refresh() async {
    students = await _db.getStudents();
    subjects = await _db.getSubjects();
    grades = await _db.getGrades();
    notifyListeners();
  }

  Future<void> saveStudent(Student s) async { await _db.saveStudent(s); await refresh(); }
  Future<void> deleteStudent(int id) async { await _db.deleteStudent(id); await refresh(); }
  Future<void> saveSubject(Subject s) async { await _db.saveSubject(s); await refresh(); }
  Future<void> deleteSubject(int id) async { await _db.deleteSubject(id); await refresh(); }
  Future<void> saveGrade(Grade g) async { await _db.saveGrade(g); await refresh(); }
}
