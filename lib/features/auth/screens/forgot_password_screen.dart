// // lib/features/auth/screens/forgot_password_screen.dart

// import 'package:flutter/material.dart';
// // Import Firestore to query the database.
// import 'package:cloud_firestore/cloud_firestore.dart';
// // Import the screen we will navigate to.
// import 'reset_password_screen.dart';

// class ForgotPasswordScreen extends StatefulWidget {
//   const ForgotPasswordScreen({super.key});

//   @override
//   State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
// }

// class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
//   final _emailController = TextEditingController();
//   final _formKey = GlobalKey<FormState>();
//   bool _isLoading = false;

//   @override
//   void dispose() {
//     _emailController.dispose();
//     super.dispose();
//   }

//   // This is the new function to find the user's email in Firestore.
//   Future<void> _findEmail() async {
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }
//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       final enteredEmail = _emailController.text.trim();

//       // --- This is the core Firestore query ---
//       // 1. We get a reference to our 'users' collection.
//       // 2. We use the 'where' clause to find documents where the 'email' field
//       //    is exactly equal to the email the user entered.
//       // 3. We use 'limit(1)' because we only need to know if at least one
//       //    such user exists. This is a small optimization.
//       // 4. We call 'get()' to execute the query and get the results.
//       final querySnapshot = await FirebaseFirestore.instance
//           .collection('users')
//           .where('email', isEqualTo: enteredEmail)
//           .limit(1)
//           .get();

//       if (mounted) {
//         // We check if the query returned any documents.
//         if (querySnapshot.docs.isNotEmpty) {
//           // If a user was found, navigate to the ResetPasswordScreen.
//           // We pass the email along so the next screen knows which user to update.
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => ResetPasswordScreen(email: enteredEmail),
//             ),
//           );
//         } else {
//           // If no documents were found, show an error message.
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('No account found with that email address.'),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//       }
//     } catch (e) {
//       // Catch any unexpected errors during the database query.
//       print('Error finding email: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('An error occurred. Please try again.'),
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
//         title: const Text('Forgot Password'),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               const Text(
//                 'Enter your email address and we will help you reset your password.',
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 24.0),
//               TextFormField(
//                 controller: _emailController,
//                 decoration: const InputDecoration(labelText: 'Email'),
//                 keyboardType: TextInputType.emailAddress,
//                 validator: (value) => value!.isEmpty || !value.contains('@')
//                     ? 'Please enter a valid email'
//                     : null,
//               ),
//               const SizedBox(height: 24.0),
//               _isLoading
//                   ? const Center(child: CircularProgressIndicator())
//                   : ElevatedButton(
//                       onPressed: _findEmail,
//                       child: const Text('Find Account'),
//                     ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
