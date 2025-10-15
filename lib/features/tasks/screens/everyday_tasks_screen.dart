// lib/features/tasks/screens/everyday_tasks_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// --- FIX: Removed unused import for TaskModel ---
import 'task_edit_screen.dart';
import '../../../shared_widgets/app_drawer.dart';
import '../widgets/task_list_widget.dart';

class EverydayTasksScreen extends StatefulWidget {
  const EverydayTasksScreen({super.key});

  @override
  State<EverydayTasksScreen> createState() => _EverydayTasksScreenState();
}

class _EverydayTasksScreenState extends State<EverydayTasksScreen> {
  void _navigateToAddTask() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const TaskEditScreen(isEverydayTask: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    final everydayTasksQuery = FirebaseFirestore.instance
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .where('isEverydayTask', isEqualTo: true);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Everyday Tasks'),
        // --- FIX: Removed the IconButton from here ---
      ),
      // --- FIX: Moved the add button to a FloatingActionButton ---
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddTask,
        child: const Icon(Icons.add),
      ),
      body: userId == null
          ? const Center(child: Text("Please log in to see your tasks."))
          // --- FIX: Pass the required 'isEverydayList' parameter ---
          : TaskListWidget(query: everydayTasksQuery, isEverydayList: true),
    );
  }
}
