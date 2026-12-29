class Subject {
  final int? id;
  final String name;
  final int kkm;

  const Subject({this.id, required this.name, required this.kkm});

  Map<String, Object?> toMap() => {'id': id, 'name': name, 'kkm': kkm};

  factory Subject.fromMap(Map<String, Object?> map) => Subject(
    id: map['id'] as int?,
    name: map['name'] as String,
    kkm: map['kkm'] as int,
  );
}
