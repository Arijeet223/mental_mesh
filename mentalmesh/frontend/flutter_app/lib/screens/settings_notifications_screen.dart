import 'package:flutter/material.dart';

class SettingsNotificationsScreen extends StatefulWidget {
  const SettingsNotificationsScreen({super.key});

  @override
  State<SettingsNotificationsScreen> createState() => _SettingsNotificationsScreenState();
}

class _SettingsNotificationsScreenState extends State<SettingsNotificationsScreen> {
  bool _dailyLogs = true;
  bool _copingReminders = true;
  bool _circleRipples = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Daily Journal Reminder'),
            subtitle: const Text('Reminds you to check in with Mira'),
            value: _dailyLogs,
            onChanged: (val) => setState(() => _dailyLogs = val),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Coping Recommendations'),
            subtitle: const Text('Proactive nudges when your score drops'),
            value: _copingReminders,
            onChanged: (val) => setState(() => _copingReminders = val),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Support Circle Ripples'),
            subtitle: const Text('Alerts when someone in your circle signals'),
            value: _circleRipples,
            onChanged: (val) => setState(() => _circleRipples = val),
          ),
        ],
      ),
    );
  }
}
