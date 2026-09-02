import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../data/local/hive_service.dart';
import '../patient/home/patient_main_screen.dart';
import '../caregiver/overview/caregiver_main_screen.dart';
import '../admin/dashboard/admin_main_screen.dart';
import '../onboarding/language_screen.dart';
import '../onboarding/caregiver_setup_profile_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NeuroVerse')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Who is using the app?',
                style: Theme.of(context).textTheme.displayLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: () {
                  context.read<AppProvider>().setRole('patient');
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LanguageScreen()));
                },
                icon: const Icon(Icons.person, size: 32),
                label: const Text('I am a Patient'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  context.read<AppProvider>().setRole('caregiver');
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CaregiverSetupProfileScreen()));
                },
                icon: const Icon(Icons.favorite, size: 32),
                label: const Text('I am a Caregiver'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  context.read<AppProvider>().setRole('admin');
                  await context.read<HiveService>().saveUserProfile({'role': 'admin'});
                  if (context.mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminMainScreen()));
                },
                icon: const Icon(Icons.admin_panel_settings, size: 32),
                label: const Text('I am an Admin'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[800],
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
