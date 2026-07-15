import 'package:flutter/material.dart';

class AboutAppDialog extends StatelessWidget {
  const AboutAppDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AboutDialog(
      applicationName: 'Daily Planner',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(Icons.calendar_today, size: 40, color: Colors.blueAccent),
      applicationLegalese: '© 2026 Daniel S. Prudenciado',
      children: const [
        Padding(
          padding: EdgeInsets.only(top: 15),
          child: Text(
            'This application helps you organize your daily tasks and boost your productivity. Developed to help you stay on track.',
            style: TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }
}