// lib/features/auth/screens/login_screen.dart

import 'package:flutter/material.dart';
// Import the Firebase Authentication package.
import 'package:firebase_auth/firebase_auth.dart';
// Import the screens we need to navigate to.
import 'signup_screen.dart';
// import 'forgot_password_screen.dart';
import '../../tasks/screens/everyday_tasks_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // A state variable to track the loading process.
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // This is the new, fully functional sign-in method.
  Future<void> _signIn() async {
    // Validate the form fields.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Show the loading indicator.
    setState(() {
      _isLoading = true;
    });

    try {
      // This is the core Firebase command to sign in an existing user.
      // It sends the email and password to Firebase for verification.
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // If sign-in is successful and the screen is still visible, navigate.
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const EverydayTasksScreen()),
          (Route<dynamic> route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      // This catches specific Firebase sign-in errors.
      // Examples: user-not-found, wrong-password.
      print('Failed to sign in: ${e.message}');
      if (mounted) {
        // Show a user-friendly error message.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? 'An unknown error occurred.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      // This catches any other unexpected errors.
      print('An unexpected error occurred: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('An unexpected error occurred. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      // This always runs, ensuring the loading indicator is hidden
      // whether the sign-in succeeds or fails.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _navigateToSignUp() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignUpScreen()),
    );
  }

  // void _navigateToForgotPassword() {
  //   Navigator.push(
  //     context,
  //     MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign In'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => value!.isEmpty ? 'Please enter your email' : null,
                ),
                const SizedBox(height: 16.0),
                TextFormField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: (value) => value!.isEmpty ? 'Please enter your password' : null,
                ),
                const SizedBox(height: 24.0),

                // This widget conditionally shows either the button or a loading spinner.
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _signIn,
                        child: const Text('Sign In'),
                      ),
                
                const SizedBox(height: 16.0),
                // TextButton(
                //   onPressed: _navigateToForgotPassword,
                //   child: const Text('Forgot Password?'),
                // ),
                const SizedBox(height: 24.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account?"),
                    TextButton(
                      onPressed: _navigateToSignUp,
                      child: const Text('Sign Up'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
