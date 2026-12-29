class Grade {
  final int? id;
  final int studentId;
  final int subjectId;
  final double task1;
  final double task2;
  final double task3;
  final double uts;
  final double uas;

  const Grade({
    this.id, required this.studentId, required this.subjectId,
    required this.task1, required this.task2, required this.task3,
    required this.uts, required this.uas,
  });

  Map<String, Object?> toMap() => {
    'id': id, 'student_id': studentId, 'subject_id': subjectId,
    'task1': task1, 'task2': task2, 'task3': task3, 'uts': uts, 'uas': uas,
  };

  factory Grade.fromMap(Map<String, Object?> map) => Grade(
    id: map['id'] as int?,
    studentId: map['student_id'] as int,
    subjectId: map['subject_id'] as int,
    task1: (map['task1'] as num).toDouble(),
    task2: (map['task2'] as num).toDouble(),
    task3: (map['task3'] as num).toDouble(),
    uts: (map['uts'] as num).toDouble(),
    uas: (map['uas'] as num).toDouble(),
  );

  double get taskAverage => (task1 + task2 + task3) / 3;
}
