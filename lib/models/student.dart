class Student {
  final int? id;
  final String nis;
  final String name;
  final String className;

  const Student({this.id, required this.nis, required this.name, required this.className});

  Map<String, Object?> toMap() => {
    'id': id, 'nis': nis, 'name': name, 'class_name': className,
  };

  factory Student.fromMap(Map<String, Object?> map) => Student(
    id: map['id'] as int?,
    nis: map['nis'] as String,
    name: map['name'] as String,
    className: map['class_name'] as String,
  );
}
