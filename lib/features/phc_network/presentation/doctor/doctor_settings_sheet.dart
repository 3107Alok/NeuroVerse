import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../providers/app_provider.dart';
import '../../../../data/local/hive_service.dart';
import '../../../auth/auth_screen.dart';

class DoctorSettingsSheet extends StatelessWidget {
  const DoctorSettingsSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const DoctorSettingsSheet(),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    final appProvider = context.read<AppProvider>();
    final languages = [
      {'code': 'en', 'name': 'English', 'sub': 'Default System'},
      {'code': 'hi', 'name': 'हिंदी (Hindi)', 'sub': 'राष्ट्रभाषा'},
      {'code': 'bn', 'name': 'বাংলা (Bengali)', 'sub': 'আঞ্চলিক'},
      {'code': 'as', 'name': 'অসমীয়া (Assamese)', 'sub': 'NER Regional'},
      {'code': 'mni', 'name': 'মণিপুরী (Manipuri)', 'sub': 'NER Regional'},
      {'code': 'miz', 'name': 'Mizo', 'sub': 'NER Regional'},
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.language_rounded, color: AppColors.primary),
                  const SizedBox(width: 10),
                  const Text(
                    'Select Display Language',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const Divider(height: 16),
              ...languages.map((l) {
                final isSelected = appProvider.userLanguage == l['name'];
                return ListTile(
                  title: Text(l['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text(l['sub']!, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
                  onTap: () {
                    appProvider.setAppLanguage(l['name']!);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.primary,
                        content: Text('App language switched to ${l['name']}! 🌐'),
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentLang = appProvider.userLanguage ?? 'English';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2927) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.settings_suggest_rounded, color: AppColors.primary, size: 24),
              const SizedBox(width: 10),
              const Text(
                'Doctor Portal Settings',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.close, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(height: 16),

          // 1. Language Switcher
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.translate_rounded, color: AppColors.primary),
            ),
            title: const Text('App Display Language', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text(currentLang, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
            onTap: () {
              Navigator.pop(context);
              _showLanguageDialog(context);
            },
          ),
          const Divider(height: 8),

          // 2. Dark Mode
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: (appProvider.isDarkMode ? Colors.orange : AppColors.primary).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                appProvider.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                color: appProvider.isDarkMode ? Colors.orange : AppColors.primary,
              ),
            ),
            title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Text(appProvider.isDarkMode ? 'Dark theme active' : 'Light theme active', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            trailing: Switch.adaptive(
              value: appProvider.isDarkMode,
              activeThumbColor: AppColors.primary,
              onChanged: (val) => appProvider.setDarkMode(val),
            ),
            onTap: () => appProvider.setDarkMode(!appProvider.isDarkMode),
          ),
          const Divider(height: 8),

          // 3. Logout
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.logout_rounded, color: Colors.red),
            ),
            title: const Text('Logout Session', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.red)),
            subtitle: const Text('Sign out of Doctor OPD command center', style: TextStyle(fontSize: 12, color: Colors.grey)),
            trailing: const Icon(Icons.chevron_right, color: Colors.red),
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Logout?'),
                  content: const Text('Are you sure you want to log out of Doctor OPD session?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(c, true),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );

              if (confirm == true && context.mounted) {
                final hive = context.read<HiveService>();
                final appProvider = context.read<AppProvider>();
                final nav = Navigator.of(context);
                try {
                  await FirebaseAuth.instance.signOut();
                } catch (_) {}
                await hive.saveUserProfile({});
                appProvider.clearUserProfile();
                appProvider.clearProgress();
                nav.pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (route) => false,
                );
              }
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
