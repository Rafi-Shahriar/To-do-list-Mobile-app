// lib/features/tasks/screens/task_edit_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../data/models/task_model.dart';

class TaskEditScreen extends StatefulWidget {
  final TaskModel? initialTask;
  final bool isEverydayTask;

  const TaskEditScreen({super.key, this.initialTask, required this.isEverydayTask});

  @override
  State<TaskEditScreen> createState() => _TaskEditScreenState();
}

class _TaskEditScreenState extends State<TaskEditScreen> {
  // The typo is corrected here.
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  int? _selectedPriority;
  bool _isLoading = false;

  bool get _isEditMode => widget.initialTask != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTask?.title ?? '');
    _descriptionController = TextEditingController(text: widget.initialTask?.description ?? '');
    _selectedPriority = widget.initialTask?.priority ?? 1;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; });

    try {
      if (_isEditMode) {
        final taskToUpdate = widget.initialTask!;
        await FirebaseFirestore.instance.collection('tasks').doc(taskToUpdate.id).update({
          'title': _titleController.text.trim(),
          'description': _descriptionController.text.trim(),
          'priority': taskToUpdate.isEverydayTask ? null : _selectedPriority,
        });
      } else {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) throw Exception('You must be logged in.');
        
        final newDocRef = FirebaseFirestore.instance.collection('tasks').doc();
        final newTask = TaskModel(
          id: newDocRef.id,
          userId: user.uid,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          isEverydayTask: widget.isEverydayTask,
          lastCompleted: null,
          isCompleted: false,
          priority: widget.isEverydayTask ? null : _selectedPriority,
        );
        await newDocRef.set(newTask.toJson());
      }

      if (mounted) {
        final message = _isEditMode ? 'Task updated successfully!' : 'Task saved successfully!';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.green),
        );
        Navigator.of(context).pop();
        if (_isEditMode) Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save task: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Task' : (widget.isEverydayTask ? 'Add Everyday Task' : 'Add Other Task')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) => value!.isEmpty ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
              const SizedBox(height: 16.0),
              // Only show the priority dropdown if we are editing an 'Other' task.
              if (!widget.isEverydayTask)
                DropdownButtonFormField<int>(
                  value: _selectedPriority,
                  decoration: const InputDecoration(labelText: 'Priority'),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Low')),
                    DropdownMenuItem(value: 1, child: Text('Medium')),
                    DropdownMenuItem(value: 2, child: Text('Urgent')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedPriority = value;
                    });
                  },
                ),
              const SizedBox(height: 24.0),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _saveTask,
                      child: Text(_isEditMode ? 'Save Changes' : 'Create Task'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
