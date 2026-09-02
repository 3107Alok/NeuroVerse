import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/local/hive_service.dart';
import '../../providers/app_provider.dart';
import '../patient/home/patient_main_screen.dart';
import '../caregiver/overview/caregiver_main_screen.dart';
import '../admin/dashboard/admin_main_screen.dart';
import '../auth/auth_screen.dart';
import '../role_selection/role_selection_screen.dart';
import 'language_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Navigate after 3 seconds
    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      
      final user = FirebaseAuth.instance.currentUser;
      
      if (user != null) {
        // Already logged in
        final hive = context.read<HiveService>();
        final profile = hive.getUserProfile();
        
        if (profile != null) {
          final role = profile['role'] ?? 'patient';
          context.read<AppProvider>().setRole(role);
          context.read<AppProvider>().setUserProfile(
            profile['name'] ?? '', 
            profile['age'] ?? '', 
            profile['gender'] ?? '', 
            profile['language'] ?? 'English'
          );
          
          if (role == 'caregiver') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const CaregiverMainScreen()));
          } else if (role == 'admin') {
            Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const AdminMainScreen()));
          } else {
            Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context) => const PatientMainScreen()));
          }
        } else {
          // Logged in, but hasn't setup profile locally
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const RoleSelectionScreen()),
          );
        }
      } else {
        // Not logged in
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const AuthScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Landscape Background Image
          Positioned.fill(
            child: Image.asset(
              'assets/images/splash_bg.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // Content Overlay
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 60), // Push down slightly
                  // Brain Logo
                  Icon(
                    Icons.psychology, 
                    size: 110, 
                    color: Theme.of(context).primaryColor,
                  ),
                  const SizedBox(height: 16),
                  // Title
                  Text(
                    'NEUROVERSE',
                    style: TextStyle(
                      fontSize: 42,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Subtitle
                  Text(
                    'Play. Improve. Remember.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  // Loading Indicator
                  Text(
                    'Loading...',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 180,
                    child: LinearProgressIndicator(
                      backgroundColor: Theme.of(context).primaryColor.withOpacity(0.2),
                      valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(height: 60), // Spacing from bottom
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
