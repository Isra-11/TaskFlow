class Project {
  final String id;
  final String title;
  final String? description;
  final int color; // stored as int (Color.value)
  final String ownerId;
  final List<String> memberIds;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Project({
    required this.id,
    required this.title,
    this.description,
    required this.color,
    required this.ownerId,
    this.memberIds = const [],
    required this.createdAt,
    this.updatedAt,
  });

  Project copyWith({
    String? id,
    String? title,
    String? description,
    int? color,
    String? ownerId,
    List<String>? memberIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Project(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      color: color ?? this.color,
      ownerId: ownerId ?? this.ownerId,
      memberIds: memberIds ?? this.memberIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Project && other.id == id;

  @override
  int get hashCode => id.hashCode;
}