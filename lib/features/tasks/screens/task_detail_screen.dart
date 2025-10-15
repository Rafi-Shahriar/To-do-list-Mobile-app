// lib/features/tasks/screens/task_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../data/models/task_model.dart';
import 'task_edit_screen.dart';

class TaskDetailScreen extends StatelessWidget {
  final TaskModel task;

  const TaskDetailScreen({super.key, required this.task});

  // This method now ONLY performs the database action. Navigation is handled by the caller.
  Future<void> _performDelete(BuildContext context) async {
    try {
      await FirebaseFirestore.instance.collection('tasks').doc(task.id).delete();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete task: ${e.toString()}')),
        );
      }
      // Re-throw the error so the caller knows something went wrong.
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(task.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(task.description.isEmpty ? 'No description provided.' : task.description, style: const TextStyle(fontSize: 16)),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Complete'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: () async {
                      try {
                        if (task.isEverydayTask) {
                          await FirebaseFirestore.instance.collection('tasks').doc(task.id).update({
                            'lastCompleted': FieldValue.serverTimestamp(),
                          });
                        } else {
                          // For other tasks, completion means deletion.
                          await _performDelete(context);
                        }
                        // --- FIX: Navigation is now handled here, after success. ---
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Task completed!')));
                          Navigator.of(context).pop();
                        }
                      } catch (e) {
                        // Error is already shown by the helper method.
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () async {
                      try {
                        await _performDelete(context);
                        // --- FIX: Navigation is now handled here, after success. ---
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Task deleted.')));
                          Navigator.of(context).pop();
                        }
                      } catch (e) {
                        // Error is already shown by the helper method.
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Task'),
                onPressed: () {
                   Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TaskEditScreen(
                        initialTask: task,
                        isEverydayTask: task.isEverydayTask,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
