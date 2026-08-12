class ScanSession {
  final int? id;
  final String name;
  final DateTime createdAt;

  const ScanSession({this.id, required this.name, required this.createdAt});

  ScanSession copyWith({int? id, String? name, DateTime? createdAt}) {
    return ScanSession(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory ScanSession.fromMap(Map<String, Object?> map) {
    return ScanSession(
      id: map['id'] as int?,
      name: map['name'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
