class Project {
  final int? id;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? previewPath;

  Project({
    this.id,
    required this.name,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.previewPath,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
    'preview_path': previewPath,
  };

  factory Project.fromMap(Map<String, dynamic> map) => Project(
    id: map['id'] as int?,
    name: map['name'] as String,
    createdAt: DateTime.parse(map['created_at'] as String),
    updatedAt: DateTime.parse(map['updated_at'] as String),
    previewPath: map['preview_path'] as String?,
  );

  Project copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? previewPath,
  }) =>
      Project(
        id: id ?? this.id,
        name: name ?? this.name,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        previewPath: previewPath ?? this.previewPath,
      );
}