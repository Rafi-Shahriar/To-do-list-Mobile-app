// lib/features/tasks/widgets/task_list_widget.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../data/models/task_model.dart';
import '../screens/task_detail_screen.dart';

class TaskListWidget extends StatelessWidget {
  final Query query;
  final bool isEverydayList;

  const TaskListWidget({
    super.key,
    required this.query,
    required this.isEverydayList,
  });

  // --- THIS METHOD IS NOW FULLY IMPLEMENTED ---
  Future<void> _handleCompletion(BuildContext context, TaskModel task) async {
    try {
      if (task.isEverydayTask) {
        // For Everyday Tasks, we set the 'lastCompleted' timestamp.
        await FirebaseFirestore.instance.collection('tasks').doc(task.id).update({
          'lastCompleted': FieldValue.serverTimestamp(),
        });
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Task completed for today!'), backgroundColor: Colors.green),
          );
        }
      } else {
        // For Other Tasks, completing them is the same as deleting them.
        await _deleteTask(context, task, isCompletedAction: true);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to complete task: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // --- THIS METHOD IS NOW FULLY IMPLEMENTED ---
  Future<void> _deleteTask(BuildContext context, TaskModel task, {bool isCompletedAction = false}) async {
    try {
      await FirebaseFirestore.instance.collection('tasks').doc(task.id).delete();
      if (context.mounted) {
        final message = isCompletedAction ? 'Task completed and removed.' : 'Task permanently deleted.';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: isCompletedAction ? Colors.green : Colors.orange),
        );
      }
    } catch (e) {
       if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete task: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    // ... (The StreamBuilder and filtering logic remain the same) ...
    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No tasks found.'));
        }

        var tasks = snapshot.data!.docs.map((doc) {
          return TaskModel.fromJson(doc.data() as Map<String, dynamic>);
        }).toList();

        if (isEverydayList) {
          final startOfToday = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
          tasks = tasks.where((task) {
            if (task.lastCompleted == null) return true;
            return task.lastCompleted!.toDate().isBefore(startOfToday);
          }).toList();
        }
        
        if (tasks.isEmpty) {
            return const Center(child: Text('All tasks are complete. Great job!'));
        }

        return ListView.builder(
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TaskDetailScreen(task: task)),
                );
              },
              title: Text(task.title),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    onPressed: () => _handleCompletion(context, task),
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    onPressed: () => _deleteTask(context, task),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
