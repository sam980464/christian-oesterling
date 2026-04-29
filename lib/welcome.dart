import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:music_swap/core/di/service_locator.dart';
import 'package:music_swap/domain/repositories/i_auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WelcomePage extends StatefulWidget {

  WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final IAuthRepository _authRepo = sl<IAuthRepository>();

Future<void> _deleteAccount(BuildContext context) async {
  try {
final password = await _showPasswordDialog(context);

 if (!mounted) return;

  if (password == null) return;


  await _authRepo.reauthenticateAndDelete(password);
  if (!mounted) return;


    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account deleted successfully.")),
      );
      context.go('/login');
    }
  } on FirebaseAuthException catch (e) {
    if (e.code == 'requires-recent-login') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please log in again before deleting your account."),
        ),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Something went wrong.")),
    );
  }
}

Future<String?> _showPasswordDialog(BuildContext context) async {
  final controller = TextEditingController();

  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Confirm Password"),
      content: TextField(
        controller: controller,
        obscureText: true,
        decoration: const InputDecoration(
          hintText: "Enter your password",
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: () =>
              Navigator.pop(ctx, controller.text.trim()),
          child: const Text("Delete"),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final user = _authRepo.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      appBar: AppBar(
        title: const Text("Welcome", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.purple,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      // 🔹 Sidebar Drawer
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(user?.email?.split('@').first ?? "Guest"),
              accountEmail: Text(user?.email ?? "Not logged in"),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 40, color: Colors.purple),
              ),
              decoration: const BoxDecoration(color: Colors.purple),
            ),
            // ListTile(
            //   leading: const Icon(Icons.home),
            //   title: const Text("Home"),
            //   onTap: () {
            //     context.go('/');
            //   },
            // ),
ListTile(
  leading: const Icon(Icons.delete, color: Colors.red),
  title: const Text(
    "Delete My Account",
    style: TextStyle(color: Colors.red),
  ),
  onTap: () async {
    Navigator.pop(context); // 👈 CLOSE DRAWER FIRST

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Account"),
        content: const Text(
          "Are you sure you want to permanently delete your account? This action cannot be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
 Navigator.pop(context); // close the drawer
  final password = await _showPasswordDialog(context);
  if (password == null || password.isEmpty) return;
  await _authRepo.reauthenticateAndDelete(password);
  if (!mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Account deleted successfully.")),
  );
  context.go('/login');    }
  },
),

            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: () async {
                await _authRepo.logout();
                if (context.mounted) context.go('/login');
              },
            ),
          ],
        ),
      ),

      body: Center(
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.music_note, size: 80, color: Colors.purple),
                const SizedBox(height: 16),
                const Text(
                  "Welcome to MusicMarket 🎶",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  user != null ? "Hello, ${user.email}" : "Hello, Guest",
                  style: const TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: () async {
                    await _authRepo.logout();
                    if (context.mounted) context.go('/login');
                  },
                  child: const Text("Logout"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
