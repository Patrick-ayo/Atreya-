import 'package:flutter/material.dart';
import '../shared/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.softGreenTint, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(color: AppColors.forestGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(30)),
                child: const Icon(Icons.person, color: AppColors.forestGreen, size: 30),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('John Doe', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                  Text('+91 98765 43210', style: TextStyle(fontSize: 14, color: AppColors.textGray)),
                ]),
              ),
              // Removed edit icon button
            ]),
          ),
          const SizedBox(height: 24),
          _SettingsSection(title: 'Account', items: const [
            _SettingsItem('Personal Information', Icons.person_outline),
            _SettingsItem('Medical Records', Icons.medical_information_outlined),
            _SettingsItem('Privacy & Security', Icons.security),
          ]),
          _SettingsSection(title: 'Preferences', items: const [
            _SettingsItem('Notifications', Icons.notifications_outlined),
            _SettingsItem('Language', Icons.language),
            _SettingsItem('Dark Mode', Icons.dark_mode_outlined),
          ]),
          _SettingsSection(title: 'Support', items: const [
            _SettingsItem('Help Center', Icons.help_outline),
            _SettingsItem('Contact Support', Icons.support_agent),
            _SettingsItem('Terms & Conditions', Icons.description_outlined),
            _SettingsItem('Privacy Policy', Icons.policy_outlined),
          ]),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<_SettingsItem> items;
  const _SettingsSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
      const SizedBox(height: 12),
      Container(
        decoration: BoxDecoration(color: AppColors.lightCream, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.veryLightGreen)),
        child: Column(
          children: items.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            final isLast = i == items.length - 1;
            return Column(children: [
              ListTile(
                leading: Icon(item.icon, color: AppColors.forestGreen),
                title: Text(item.title, style: const TextStyle(fontSize: 16, color: AppColors.textDark)),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textGray),
                onTap: () {},
              ),
              if (!isLast) Divider(height: 1, color: AppColors.veryLightGreen, indent: 56),
            ]);
          }).toList(),
        ),
      ),
      const SizedBox(height: 24),
    ]);
  }
}

class _SettingsItem {
  final String title;
  final IconData icon;
  const _SettingsItem(this.title, this.icon);
}
