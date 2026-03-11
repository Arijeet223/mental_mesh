import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ClipRect(
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor.withAlpha(240),
              border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.primary.withAlpha(25))),
            ),
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.primary),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              centerTitle: true,
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader('Account'),
          _buildSettingsCard([
            _buildListTile(context, Icons.person_outline, 'Profile Data', 'Manage your personal info', onTap: () => Navigator.pushNamed(context, '/settings_profile')),
            const Divider(),
            _buildListTile(context, Icons.lock_outline, 'Privacy & Security', 'Manage your passwords and 2FA', onTap: () => Navigator.pushNamed(context, '/settings_privacy')),
            const Divider(),
            _buildListTile(context, Icons.notifications_none, 'Notifications', 'Customize your alerts', onTap: () => Navigator.pushNamed(context, '/settings_notifications')),
          ]),
          const SizedBox(height: 24),
          _buildSectionHeader('App Preferences'),
          _buildSettingsCard([
            _buildSwitchTile(context, Icons.dark_mode_outlined, 'Dark Mode', themeProvider.isDarkMode, (bool val) => themeProvider.toggleTheme(val)),
            const Divider(),
            _buildListTile(context, Icons.language, 'Language', 'English (US)', onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Language selection dialog')));
            }),
          ]),
          const SizedBox(height: 24),
          _buildSectionHeader('About'),
          _buildSettingsCard([
            _buildListTile(context, Icons.help_outline, 'Help & Support', 'Get help with the app'),
            const Divider(),
            _buildListTile(context, Icons.info_outline, 'App Version', '1.0.0 (Build 42)', onTap: () => Navigator.pushNamed(context, '/settings_about')),
          ]),
          const SizedBox(height: 48),
          Center(
            child: TextButton.icon(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/onboarding');
              },
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              label: const Text('Log Out', style: TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.withAlpha(40)),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 10, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildListTile(BuildContext context, IconData icon, String title, String subtitle, {VoidCallback? onTap}) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withAlpha(25),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap ?? () {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$title tapped (Demo)')));
      },
    );
  }

  Widget _buildSwitchTile(BuildContext context, IconData icon, String title, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withAlpha(25),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      value: value,
      onChanged: onChanged,
      activeColor: Theme.of(context).colorScheme.primary,
    );
  }
}
