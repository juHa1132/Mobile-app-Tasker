import 'package:tasker_ai/models/task.dart';

class ProjectRoom {
  final String id;
  final String title;
  final String? description;
  final List<Task> tasks;
  final String adminId;
  final List<String>invitedUsersId;
  final List<String> acceptedInvitationUsersId;
  final bool isTemplate;

  ProjectRoom({
    required this.id,
    required this.title,
    this.description,
    required this.tasks,
    required this.adminId,
    required this.invitedUsersId,
    required this.acceptedInvitationUsersId,
    required this.isTemplate,
  });

  // Conversion from JSON
  factory ProjectRoom.fromJson(Map<String, dynamic> json) {
    return ProjectRoom(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      tasks: (json['tasks'] as List?)
          ?.map((task) => Task.fromJson(task))
          .toList() ?? [],
      adminId: json['adminId'],
      invitedUsersId: List<String>.from(json['invitedUsersId'] ?? []),
      acceptedInvitationUsersId: List<String>.from(json['acceptedInvitationUsersId'] ?? []),
      isTemplate: json['isTemplate'] ?? false,
    );
  }

  // Conversion to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'tasks': tasks.map((task) => task.toJson()).toList(),
      'adminId': adminId,
      'invitedUsersId': invitedUsersId,
      'acceptedInvitationUsersId': acceptedInvitationUsersId,
      'isTemplate': isTemplate,
    };
  }

  ProjectRoom copyWith({
    String? id,
    String? title,
    String? description,
    List<Task>? tasks,
    String? adminId,
    List<String>? invitedUsersId,
    List<String>? acceptedInvitationUsersId,
    bool? isTemplate,
  }) {
    return ProjectRoom(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      tasks: tasks ?? this.tasks,
      adminId: adminId ?? this.adminId,
      invitedUsersId: invitedUsersId ?? this.invitedUsersId,
      acceptedInvitationUsersId: acceptedInvitationUsersId ?? this.acceptedInvitationUsersId,
      isTemplate: isTemplate ?? this.isTemplate,
    );
  }

}