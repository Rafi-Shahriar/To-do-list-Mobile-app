// lib/data/models/task_model.dart

// Import this to get access to the Timestamp class.
import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String id;
  final String userId;
  final String title;
  final String description;
  final bool isEverydayTask;
  
  // --- This is the key field for our reset logic ---
  // It's nullable because a task might have never been completed.
  final Timestamp? lastCompleted;
  
  // This field is still useful for 'Other' tasks.
  final bool isCompleted;

  // This is only for 'Other' tasks.
  final int? priority;

  TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.isEverydayTask,
    this.lastCompleted,
    this.isCompleted = false,
    this.priority,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'isEverydayTask': isEverydayTask,
      'lastCompleted': lastCompleted,
      'isCompleted': isCompleted,
      'priority': priority,
    };
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'],
      userId: json['userId'],
      title: json['title'],
      description: json['description'],
      isEverydayTask: json['isEverydayTask'],
      // Read the timestamp from Firestore.
      lastCompleted: json['lastCompleted'] as Timestamp?,
      isCompleted: json['isCompleted'],
      priority: json['priority'],
    );
  }
}
