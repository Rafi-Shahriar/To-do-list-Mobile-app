// lib/data/models/priority.dart

// Import the material library to get access to the Color class.
import 'package:flutter/material.dart';

// An enum to represent the different priority levels for a task.
// Using an enum helps prevent errors from typos (e.g., "Urget" vs "Urgent").
enum Priority {
  urgent,
  important,
  notImportant,
}

// We can create an extension on our enum to add extra functionality to it,
// like associating a color with each priority level.
extension PriorityExtension on Priority {
  // A getter to return the corresponding color for each priority.
  Color get color {
    switch (this) {
      case Priority.urgent:
        return Colors.red;
      case Priority.important:
        return Colors.blue;
      case Priority.notImportant:
        return Colors.green;
      default:
        return Colors.grey; // A fallback color.
    }
  }

  // A getter to return a user-friendly string representation.
  String get displayName {
    switch (this) {
      case Priority.urgent:
        return 'Urgent';
      case Priority.important:
        return 'Important';
      case Priority.notImportant:
        return 'Not Important';
      default:
        return '';
    }
  }
}
