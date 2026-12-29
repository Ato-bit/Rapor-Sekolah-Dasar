import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/student.dart';
import '../models/subject.dart';
import '../models/grade.dart';

class DatabaseService {
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final pathDb = join(await getDatabasesPath(), 'rapor_sd.db');
    _db = await openDatabase(pathDb, version: 1, onCreate: (db, version) async {
      await db.execute('CREATE TABLE students (id INTEGER PRIMARY KEY AUTOINCREMENT, nis TEXT NOT NULL UNIQUE, name TEXT NOT NULL, class_name TEXT NOT NULL)');
      await db.execute('CREATE TABLE subjects (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE, kkm INTEGER NOT NULL)');
      await db.execute('''CREATE TABLE grades (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        student_id INTEGER NOT NULL,
        subject_id INTEGER NOT NULL,
        task1 REAL NOT NULL, task2 REAL NOT NULL, task3 REAL NOT NULL,
        uts REAL NOT NULL, uas REAL NOT NULL,
        UNIQUE(student_id, subject_id),
        FOREIGN KEY(student_id) REFERENCES students(id) ON DELETE CASCADE,
        FOREIGN KEY(subject_id) REFERENCES subjects(id) ON DELETE CASCADE
      )''');
    });
    return _db!;
  }

  Future<List<Student>> getStudents() async {
    final rows = await (await database).query('students', orderBy: 'name COLLATE NOCASE');
    return rows.map(Student.fromMap).toList();
  }
  Future<int> saveStudent(Student s) async {
    final db = await database;
    if (s.id == null) return db.insert('students', s.toMap()..remove('id'));
    return db.update('students', s.toMap()..remove('id'), where: 'id = ?', whereArgs: [s.id]);
  }
  Future<void> deleteStudent(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('grades', where: 'student_id = ?', whereArgs: [id]);
      await txn.delete('students', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<List<Subject>> getSubjects() async {
    final rows = await (await database).query('subjects', orderBy: 'name COLLATE NOCASE');
    return rows.map(Subject.fromMap).toList();
  }
  Future<int> saveSubject(Subject s) async {
    final db = await database;
    if (s.id == null) return db.insert('subjects', s.toMap()..remove('id'));
    return db.update('subjects', s.toMap()..remove('id'), where: 'id = ?', whereArgs: [s.id]);
  }
  Future<void> deleteSubject(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('grades', where: 'subject_id = ?', whereArgs: [id]);
      await txn.delete('subjects', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<List<Grade>> getGrades() async {
    final rows = await (await database).query('grades');
    return rows.map(Grade.fromMap).toList();
  }
  Future<void> saveGrade(Grade g) async {
    final db = await database;
    final values = g.toMap()..remove('id');
    await db.insert('grades', values, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
