// lib/shared_widgets/app_drawer.dart

// Import the material library.
import 'package:flutter/material.dart';

// We need to import the LoginScreen so we can navigate back to it on logout.
// The path goes up two levels from 'shared_widgets' to 'lib', then down into 'features'.
import '../features/auth/screens/login_screen.dart';


// Import Firebase Auth to handle sign-out.
import 'package:firebase_auth/firebase_auth.dart';

// We will create OtherTasksScreen later, so we import it here.
// This allows us to navigate to it when the user taps the "Other Tasks" menu item
import '../features/tasks/screens/other_tasks_screen.dart';


// We also import EverydayTasksScreen for the same reason.
// This allows us to navigate to it when the user taps the "Everyday Tasks" menu item.
import '../features/tasks/screens/everyday_tasks_screen.dart';


// We will create AccountScreen later, so we import it here.
// This allows us to navigate to it when the user taps the "Account" menu item.
import '../features/account/screens/account_screen.dart';




// This is a StatelessWidget because the drawer itself doesn't change.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    // The Drawer is a special widget that provides the slide-out navigation panel.
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // The DrawerHeader provides a styled container for the top of the drawer.
          DrawerHeader(
            decoration: BoxDecoration(
              // Use the cyan color from your theme.
              color: Theme.of(context).colorScheme.primary,
            ),
            child: const Text(
              'To-Do App Menu',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
              ),
            ),
          ),
          
          // ListTile is a widget designed for rows in a list.
          
          // Menu Item 1: Everyday Tasks
          ListTile(
            // The icon that appears at the beginning of the tile.
            leading: const Icon(Icons.today),
            // The main text for the menu item.
            title: const Text('Everyday Tasks'),
            // The function that runs when the user taps on this item.
            onTap: () {
              // First, we close the drawer so it slides back out of view.
              Navigator.pop(context);

              // --- THIS IS THE UPDATED NAVIGATION LOGIC ---
              
              // We use Navigator.pushReplacement to navigate to the EverydayTasksScreen.
              // 'pushReplacement' is better than 'push' here because it replaces the
              // current screen in the navigation stack instead of just adding a new one
              // on top. This prevents the user from building up a long history of
              // pages by tapping back and forth between menu items.
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const EverydayTasksScreen()),
              );
            },
          ),


          // Menu Item 2: Other Tasks
          ListTile(
            leading: const Icon(Icons.list_alt),
            title: const Text('Other Tasks'),
            onTap: () {
              Navigator.pop(context);
              // Use pushReplacement to swap the current screen with the new one.
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const OtherTasksScreen()),
              );
            },
          ),

          // Menu Item 3: Account
          ListTile(
            leading: const Icon(Icons.account_circle),
            title: const Text('Account'),
            onTap: () {
              Navigator.pop(context);
              // Use pushReplacement to navigate to the Account screen.
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const AccountScreen()),
              );
            },
          ),
          
          // A visual separator line.
          const Divider(),

          // The Logout button.
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign Out'),
            // Make the onTap function 'async' because sign-out is an asynchronous operation.
            onTap: () async {
              try {
                // This is the Firebase command to sign the current user out.
                await FirebaseAuth.instance.signOut();
                
                // The 'mounted' check is a best practice to ensure the widget is still
                // in the widget tree before attempting to navigate.
                if (context.mounted) {
                  // After signing out, we navigate the user back to the LoginScreen.
                  // We use 'pushAndRemoveUntil' to clear the navigation history, so the
                  // user cannot press the back button to get back into the app.
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (Route<dynamic> route) => false,
                  );
                }
              } catch (e) {
                // If there's an error during sign-out, print it.
                print('Failed to sign out: $e');
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to sign out. Please try again.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
