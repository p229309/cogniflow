// lib/models/task.dart
import 'package:flutter/material.dart';

enum CognitiveWeight { light, medium, heavy }
enum TaskStatus { pending, inProgress, done }

class Task {
  final String id;
  String title;
  String? description;
  CognitiveWeight weight;
  TaskStatus status;
  DateTime createdAt;
  DateTime? completedAt;
  List<String> tags;

  Task({
    required this.id,
    required this.title,
    this.description,
    this.weight = CognitiveWeight.medium,
    this.status = TaskStatus.pending,
    required this.createdAt,
    this.completedAt,
    this.tags = const [],
  });

  Color get weightColor {
    switch (weight) {
      case CognitiveWeight.light:
        return const Color(0xFF6EE7B7); // mint green
      case CognitiveWeight.medium:
        return const Color(0xFF93C5FD); // soft blue
      case CognitiveWeight.heavy:
        return const Color(0xFFF9A8D4); // rose pink
    }
  }

  String get weightLabel {
    switch (weight) {
      case CognitiveWeight.light:
        return 'Light';
      case CognitiveWeight.medium:
        return 'Medium';
      case CognitiveWeight.heavy:
        return 'Heavy';
    }
  }

  IconData get weightIcon {
    switch (weight) {
      case CognitiveWeight.light:
        return Icons.eco;
      case CognitiveWeight.medium:
        return Icons.brightness_medium;
      case CognitiveWeight.heavy:
        return Icons.psychology;
    }
  }

  Task copyWith({
    String? title,
    String? description,
    CognitiveWeight? weight,
    TaskStatus? status,
    DateTime? completedAt,
    List<String>? tags,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      weight: weight ?? this.weight,
      status: status ?? this.status,
      createdAt: createdAt,
      completedAt: completedAt ?? this.completedAt,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'weight': weight.index,
        'status': status.index,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'tags': tags,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'],
        title: json['title'],
        description: json['description'],
        weight: CognitiveWeight.values[json['weight']],
        status: TaskStatus.values[json['status']],
        createdAt: DateTime.parse(json['createdAt']),
        completedAt: json['completedAt'] != null
            ? DateTime.parse(json['completedAt'])
            : null,
        tags: List<String>.from(json['tags'] ?? []),
      );
}
