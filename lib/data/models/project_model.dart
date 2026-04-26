import 'dart:convert';
import 'package:taskflow/domain/entities/project.dart';

class ProjectModel extends Project {
  const ProjectModel({
    required super.id,
    required super.title,
    super.description,
    required super.color,
    required super.ownerId,
    super.memberIds = const [],
    required super.createdAt,
    super.updatedAt,
  });

  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    List<String> members = [];
    if (map['member_ids'] != null && (map['member_ids'] as String).isNotEmpty) {
      members = List<String>.from(jsonDecode(map['member_ids'] as String));
    }
    return ProjectModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      color: map['color'] as int,
      ownerId: map['owner_id'] as String,
      memberIds: members,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'color': color,
      'owner_id': ownerId,
      'member_ids': jsonEncode(memberIds),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory ProjectModel.fromEntity(Project project) {
    return ProjectModel(
      id: project.id,
      title: project.title,
      description: project.description,
      color: project.color,
      ownerId: project.ownerId,
      memberIds: project.memberIds,
      createdAt: project.createdAt,
      updatedAt: project.updatedAt,
    );
  }
}