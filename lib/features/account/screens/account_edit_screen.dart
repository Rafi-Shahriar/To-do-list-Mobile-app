// lib/features/account/screens/account_edit_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../data/models/user_model.dart';
import '../../../shared_widgets/password_prompt_dialog.dart'; // Import the dialog

class AccountEditScreen extends StatefulWidget {
  final UserModel userModel;
  const AccountEditScreen({super.key, required this.userModel});

  @override
  State<AccountEditScreen> createState() => _AccountEditScreenState();
}

class _AccountEditScreenState extends State<AccountEditScreen> {
  late TextEditingController _nameController;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userModel.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    // ... (This function remains the same as before)
    if (!_formKey.currentState!.validate()) return;
    setState(() { _isLoading = true; });
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("User not found");
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'name': _nameController.text.trim(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Name updated successfully!'), backgroundColor: Colors.green),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update name: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) { setState(() { _isLoading = false; }); }
    }
  }

  // --- NEW FUNCTION TO HANDLE PASSWORD CHANGE ---
  Future<void> _changePassword() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Step 1: Prompt for the CURRENT password.
    final currentPassword = await showDialog<String>(
      context: context,
      builder: (context) => const PasswordPromptDialog(),
    );

    // If the user cancelled the dialog, do nothing.
    if (currentPassword == null || currentPassword.isEmpty) return;

    // --- Start loading indicator ---
    setState(() { _isLoading = true; });

    try {
      // Step 2: Re-authenticate with the current password.
      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);

      // If re-authentication is successful, proceed.
      // Step 3: Prompt for the NEW password.
      if (mounted) {
        final newPassword = await _showNewPasswordDialog();
        if (newPassword != null && newPassword.isNotEmpty) {
          // Step 4: Update the password in Firebase Auth.
          await user.updatePassword(newPassword);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Password changed successfully!'), backgroundColor: Colors.green),
            );
          }
        }
      }
    } on FirebaseAuthException catch (e) {
      // Handle errors like 'wrong-password'.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.message}'), backgroundColor: Colors.red),
        );
      }
    } finally {
      // --- Stop loading indicator ---
      if (mounted) { setState(() { _isLoading = false; }); }
    }
  }

  // Helper dialog to get the new password from the user.
  Future<String?> _showNewPasswordDialog() {
    final newPasswordController = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Enter New Password'),
          content: TextField(
            controller: newPasswordController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'New Password'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(newPasswordController.text),
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Account'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (value) => value!.isEmpty ? 'Name cannot be empty' : null,
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                initialValue: widget.userModel.email,
                decoration: const InputDecoration(labelText: 'Email'),
                enabled: false,
              ),
              const SizedBox(height: 24.0),
              
              // --- Connect the button to our new function ---
              OutlinedButton.icon(
                icon: const Icon(Icons.lock),
                label: const Text('Change Password'),
                onPressed: _isLoading ? null : _changePassword, // Disable while loading
              ),
              
              const SizedBox(height: 40.0),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _saveChanges,
                      child: const Text('Save Name'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

