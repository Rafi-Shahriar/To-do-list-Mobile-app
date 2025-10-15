// lib/shared_widgets/password_prompt_dialog.dart

import 'package:flutter/material.dart';

// This is a stateful widget because we need to manage the text controller and loading state.
class PasswordPromptDialog extends StatefulWidget {
  const PasswordPromptDialog({super.key});

  @override
  State<PasswordPromptDialog> createState() => _PasswordPromptDialogState();
}

class _PasswordPromptDialogState extends State<PasswordPromptDialog> {
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  // This function is called when the user taps "Confirm".
  void _submit() {
    // Validate the form. If the password field is empty, do nothing.
    if (_formKey.currentState!.validate()) {
      // We "pop" the dialog and return the entered password as the result.
      // The screen that showed the dialog will receive this password.
      Navigator.of(context).pop(_passwordController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    // An AlertDialog is a standard material design dialog.
    return AlertDialog(
      title: const Text('Enter Current Password'),
      content: Form(
        key: _formKey,
        child: Column(
          // 'mainAxisSize: MainAxisSize.min' makes the dialog only as tall as its content.
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('For your security, please confirm your password to continue.'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: true, // Hides the password text.
              decoration: const InputDecoration(labelText: 'Password'),
              validator: (value) =>
                  value!.isEmpty ? 'Password cannot be empty' : null,
            ),
          ],
        ),
      ),
      actions: [
        // The "Cancel" button simply closes the dialog, returning 'null'.
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        // The "Confirm" button calls our _submit function.
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Confirm'),
        ),
      ],
    );
  }
}
