import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),   // BACK BUTTON
        ),
      ),

      body: ListView(
        children: [

          // DARK MODE SWITCH
          SwitchListTile(
            title: const Text("Dark Mode"),
            value: theme.isDark,
            onChanged: (v) => theme.toggleTheme(),
            secondary: const Icon(Icons.dark_mode),
          ),

          const Divider(),

          // ABOUT APP
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text("About App"),
            subtitle: const Text("CashWise v1.0.0,"
                " helps you track your money management."
                "for any querries or concerns call or whatsApp: 0978982313"),
          ),

          const Divider(),

          // LOGOUT BUTTON
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout"),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text("Logout"),
                  content: const Text("Are you sure you want to logout?"),
                  actions: [
                    TextButton(
                      child: const Text("Cancel"),
                      onPressed: () => Navigator.pop(c, false),
                    ),
                    TextButton(
                      child: const Text("Logout", style: TextStyle(color: Colors.red)),
                      onPressed: () => Navigator.pop(c, true),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await FirebaseAuth.instance.signOut();
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                      (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
