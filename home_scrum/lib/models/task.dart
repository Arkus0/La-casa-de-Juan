import 'dart:convert';

class Task {
  final String id;
  final String name;
  final int points;
  bool isDone;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.name,
    required this.points,
    this.isDone = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'points': points,
      'isDone': isDone,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      name: json['name'],
      points: json['points'],
      isDone: json['isDone'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
