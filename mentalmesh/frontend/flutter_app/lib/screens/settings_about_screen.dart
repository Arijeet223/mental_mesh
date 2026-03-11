import 'package:flutter/material.dart';

class SettingsAboutScreen extends StatelessWidget {
  const SettingsAboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Icon(Icons.hub, size: 80, color: Colors.deepPurple),
          SizedBox(height: 16),
          Text('MentalMesh', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          Text('Version 1.0.0 (Build 42)', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          SizedBox(height: 32),
          Text('Your emotions, mapped. Your support, mobilized.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic)),
          SizedBox(height: 32),
          ListTile(title: Text('Terms of Service'), trailing: Icon(Icons.open_in_new)),
          Divider(),
          ListTile(title: Text('Privacy Policy'), trailing: Icon(Icons.open_in_new)),
          Divider(),
          ListTile(title: Text('Open Source Licenses'), trailing: Icon(Icons.open_in_new)),
        ],
      ),
    );
  }
}
