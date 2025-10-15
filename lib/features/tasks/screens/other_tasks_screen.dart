// lib/features/tasks/screens/other_tasks_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'task_edit_screen.dart';
import '../../../shared_widgets/app_drawer.dart';
import '../widgets/task_list_widget.dart';

class OtherTasksScreen extends StatefulWidget {
  const OtherTasksScreen({super.key});

  @override
  State<OtherTasksScreen> createState() => _OtherTasksScreenState();
}

class _OtherTasksScreenState extends State<OtherTasksScreen> {
  void _navigateToAddTask() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const TaskEditScreen(isEverydayTask: false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;

    final otherTasksQuery = FirebaseFirestore.instance
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .where('isEverydayTask', isEqualTo: false)
        .where('isCompleted', isEqualTo: false)
        .orderBy('priority', descending: true);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Other Tasks'),
      ),
      // --- FIX: Moved the add button to a FloatingActionButton ---
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToAddTask,
        child: const Icon(Icons.add),
      ),
      body: userId == null
          ? const Center(child: Text("Please log in to see your tasks."))
          // --- FIX: Pass the required 'isEverydayList' parameter ---
          : TaskListWidget(query: otherTasksQuery, isEverydayList: false),
    );
  }
}
