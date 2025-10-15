// lib/features/account/screens/account_screen.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../data/models/user_model.dart';
import '../../../shared_widgets/app_drawer.dart';
import 'account_edit_screen.dart';
import '../../../shared_widgets/password_prompt_dialog.dart';
import '../../auth/screens/login_screen.dart'; // To navigate after deletion.

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  UserModel? _userModel;
  bool _isLoading = true;
  // A loading flag specifically for the delete operation.
  bool _isDeleting = false; 

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    // This function remains the same.
    setState(() { _isLoading = true; });
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (userDoc.exists) {
          setState(() {
            _userModel = UserModel.fromJson(userDoc.data()!);
          });
        }
      }
    } catch (e) {
      // ... error handling ...
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  // --- NEW FUNCTION TO HANDLE ACCOUNT DELETION ---
  Future<void> _deleteAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !mounted) return;

    // First, show a confirmation dialog to prevent accidental deletion.
    final confirmDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account?'),
        content: const Text('This action is permanent and cannot be undone. All your tasks and data will be deleted.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    // If the user did not confirm, do nothing.
    if (confirmDelete != true) return;

    // Prompt for password to re-authenticate.
    final password = await showDialog<String>(
      context: context,
      builder: (context) => const PasswordPromptDialog(),
    );

    if (password == null || password.isEmpty) return;

    setState(() { _isDeleting = true; });

    try {
      // Re-authenticate the user.
      AuthCredential credential = EmailAuthProvider.credential(email: user.email!, password: password);
      await user.reauthenticateWithCredential(credential);

      // --- DELETION LOGIC ---
      // Step 1: Delete user data from Firestore. This is crucial.
      // We first delete all tasks created by this user.
      final tasksQuery = await FirebaseFirestore.instance.collection('tasks').where('userId', isEqualTo: user.uid).get();
      // A "batch write" is an efficient way to perform multiple deletions at once.
      final WriteBatch batch = FirebaseFirestore.instance.batch();
      for (var doc in tasksQuery.docs) {
        batch.delete(doc.reference);
      }
      // We also delete the user's own profile document.
      batch.delete(FirebaseFirestore.instance.collection('users').doc(user.uid));
      // Commit all the deletions to the database.
      await batch.commit();

      // Step 2: Delete the user from Firebase Authentication.
      await user.delete();

      // If successful, navigate back to the login screen.
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account deleted successfully.'), backgroundColor: Colors.green),
        );
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (Route<dynamic> route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.message}'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An unexpected error occurred.'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() { _isDeleting = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    // We wrap the body in a Stack to show a loading overlay during deletion.
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('My Account')),
      body: Stack(
        children: [
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _userModel != null
                  ? Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Name', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(_userModel!.name, style: const TextStyle(fontSize: 20)),
                          const SizedBox(height: 24),
                          const Text('Email', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(_userModel!.email, style: const TextStyle(fontSize: 20)),
                          const Spacer(),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => AccountEditScreen(userModel: _userModel!)),
                                    ).then((_) => _fetchUserData());
                                  },
                                  child: const Text('Edit Account'),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                                  // Connect the button to our new delete function.
                                  onPressed: _deleteAccount,
                                  child: const Text('Delete Account'),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    )
                  : const Center(child: Text('Could not load user data.')),
          // This is the loading overlay that appears only when deleting.
          if (_isDeleting)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 20),
                    Text('Deleting Account...', style: TextStyle(color: Colors.white, fontSize: 16)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
