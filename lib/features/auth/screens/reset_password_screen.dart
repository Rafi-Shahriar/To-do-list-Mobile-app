// // lib/features/auth/screens/reset_password_screen.dart

// import 'package:flutter/material.dart';
// // Import Firebase packages for our function call.
// import 'package:cloud_functions/cloud_functions.dart';
// // Import the login screen for navigation after success.
// import 'login_screen.dart';

// class ResetPasswordScreen extends StatefulWidget {
//   // We receive the user's email from the ForgotPasswordScreen.
//   final String email;

//   const ResetPasswordScreen({super.key, required this.email});

//   @override
//   State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
// }

// class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
//   final _newPasswordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();
//   final _formKey = GlobalKey<FormState>();
//   bool _isLoading = false;

//   @override
//   void dispose() {
//     _newPasswordController.dispose();
//     _confirmPasswordController.dispose();
//     super.dispose();
//   }

//   // This function calls our Cloud Function to update the password.
//   Future<void> _updatePassword() async {
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }
//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       // --- This is the core Cloud Function call ---
//       // 1. We get an instance of Cloud Functions.
//       // 2. We use 'httpsCallable' to call the function named 'updateUserPassword'.
//       // 3. We pass a map containing the user's email and the new password.
//       final HttpsCallable callable = FirebaseFunctions.instance.httpsCallable('updateUserPassword');
//       final result = await callable.call(<String, dynamic>{
//         'email': widget.email,
//         'newPassword': _newPasswordController.text,
//       });

//       // The function will either succeed or throw an error which is caught below.
//       print('Cloud function result: ${result.data}');

//       if (mounted) {
//         // Show a success message.
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Password updated successfully! Please sign in.'),
//             backgroundColor: Colors.green,
//           ),
//         );
//         // Navigate the user back to the login screen.
//         Navigator.of(context).pushAndRemoveUntil(
//           MaterialPageRoute(builder: (context) => const LoginScreen()),
//           (Route<dynamic> route) => false,
//         );
//       }
//     } on FirebaseFunctionsException catch (e) {
//       // Catch errors specifically from the Cloud Function.
//       print('Cloud function error: ${e.code} - ${e.message}');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(e.message ?? 'Failed to update password.'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } catch (e) {
//       // Catch any other unexpected errors.
//       print('Unexpected error: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('An unexpected error occurred. Please try again.'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Reset Password'),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               Text(
//                 'Enter a new password for ${widget.email}',
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 24.0),
//               TextFormField(
//                 controller: _newPasswordController,
//                 decoration: const InputDecoration(labelText: 'New Password'),
//                 obscureText: true,
//                 validator: (value) => value!.length < 6
//                     ? 'Password must be at least 6 characters'
//                     : null,
//               ),
//               const SizedBox(height: 16.0),
//               TextFormField(
//                 controller: _confirmPasswordController,
//                 decoration: const InputDecoration(labelText: 'Confirm New Password'),
//                 obscureText: true,
//                 // Validator to ensure the two passwords match.
//                 validator: (value) {
//                   if (value != _newPasswordController.text) {
//                     return 'Passwords do not match';
//                   }
//                   return null;
//                 },
//               ),
//               const SizedBox(height: 24.0),
//               _isLoading
//                   ? const Center(child: CircularProgressIndicator())
//                   : ElevatedButton(
//                       onPressed: _updatePassword,
//                       child: const Text('Update Password'),
//                     ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
