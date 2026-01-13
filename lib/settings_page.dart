import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import 'account_page.dart';
import 'habits_controller.dart';

Widget settingsTile({
  required BuildContext context,
  required IconData icon,
  required String title,
  String? subtitle,
  Widget? trailing,
  VoidCallback? onTap,
}) {
  final theme = Theme.of(context);
  final textColor = theme.primaryColor;
  final cardColor = theme.cardColor;

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          leading: Icon(icon, size: 30, color: textColor),
          title: Text(
              title,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)
          ),
          subtitle: subtitle != null
              ? Text(subtitle, style: const TextStyle(fontSize: 14, color: Colors.grey))
              : null,
          trailing: trailing ??
              const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
        ),
      ),
    ),
  );
}

Widget settingsSwitchTile({
  required BuildContext context,
  required IconData icon,
  required String title,
  required bool value,
  required ValueChanged<bool> onChanged,
}) {
  final theme = Theme.of(context);
  final textColor = theme.primaryColor;
  final cardColor = theme.cardColor;

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SwitchListTile(
        activeColor: Colors.green,
        secondary: Icon(icon, size: 30, color: textColor),
        title: Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)
        ),
        value: value,
        onChanged: onChanged,
      ),
    ),
  );
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _isNotificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<HabitController>(context);
    final theme = Theme.of(context);
    final textColor = theme.primaryColor;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
            "Settings",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: textColor)
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 20, top: 20, bottom: 10),
            child: Text(
              "GENERAL SETTINGS",
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                  letterSpacing: 1.2
              ),
            ),
          ),

          settingsTile(
            context: context,
            icon: Icons.person,
            title: "Account Management",
            subtitle: "Username, E-mail, Password",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AccountPage()),
              );
            },
          ),
          settingsTile(
            context: context,
            icon: Icons.language,
            title: "Language",
            onTap: () {},
          ),
          settingsSwitchTile(
              context: context,
              icon: Icons.notifications,
              title: "Notifications",
              value: _isNotificationsEnabled,
              onChanged: (bool value) {
                setState(() { _isNotificationsEnabled = value; });
              }
          ),
          settingsSwitchTile(
              context: context,
              icon: Icons.dark_mode,
              title: "Dark Theme",
              value: controller.isDarkTheme,
              onChanged: (bool value) {
                controller.toggleTheme(value);
              }
          ),

          const Padding(
            padding: EdgeInsets.only(left: 20, top: 30, bottom: 10),
            child: Text(
                "OTHER SETTINGS",
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)),
          ),

          settingsTile(
            context: context,
            icon: Icons.privacy_tip,
            title: "Data & Privacy",
            onTap: () {},
          ),
          settingsTile(
            context: context,
            icon: Icons.support,
            title: "Support & About",
            onTap: () {},
          ),

          const SizedBox(height: 24),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListTile(
              leading: const Icon(Icons.exit_to_app, color: Colors.red),
              title: const Text(
                "Exit App",
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
              onTap: () {
                if (Platform.isAndroid) {
                  SystemNavigator.pop();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}