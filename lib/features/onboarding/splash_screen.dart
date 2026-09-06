import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/local/hive_service.dart';
import '../../core/services/sync_service.dart';
import '../../providers/app_provider.dart';
import '../patient/home/patient_main_screen.dart';
import '../caregiver/overview/caregiver_main_screen.dart';
import '../admin/dashboard/admin_main_screen.dart';
import '../auth/auth_screen.dart';
import '../role_selection/role_selection_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );

    _checkAuthAndNavigate();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Show splash screen for at least 2.5 seconds
    await Future.delayed(const Duration(milliseconds: 2500));
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      // Not logged in
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const AuthScreen()),
      );
      return;
    }

    // Check Firestore for user's role (especially Admin or custom assigned role)
    String? firestoreRole;
    String? firestoreName;
    String? firestoreCaregiverId;
    try {
      // Ensure current user's email is synced into Firestore user doc
      if (user.email != null && user.email!.isNotEmpty) {
        FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'email': user.email,
        }, SetOptions(merge: true)).catchError((_) {});
      }

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 4));
      if (doc.exists && doc.data() != null) {
        final isSuspended = doc.data()?['isSuspended'] == true;
        if (isSuspended) {
          await FirebaseAuth.instance.signOut();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                backgroundColor: Colors.red,
                content: Text('Your account has been suspended by the administrator.'),
                duration: Duration(seconds: 5),
              ),
            );
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) => const AuthScreen()),
            );
          }
          return;
        }

        firestoreRole = doc.data()?['role'] as String?;
        firestoreName = doc.data()?['name'] as String?;
        firestoreCaregiverId = doc.data()?['linkedCaregiverId'] as String?;
      }
    } catch (_) {
      // Fallback to local Hive cache if offline or slow network
    }

    if (!mounted) return;

    final hive = context.read<HiveService>();
    var profile = hive.getUserProfile();

    // 1. If Firebase says role is admin -> route directly to Admin Dashboard!
    if (firestoreRole == 'admin') {
      context.read<AppProvider>().setRole('admin');
      await hive.saveUserProfile({'role': 'admin', 'name': firestoreName ?? 'Admin'});
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const AdminMainScreen()),
        );
      }
      return;
    }

    // 2. If Firebase has role (caregiver or patient), sync to local profile
    if (firestoreRole != null && firestoreRole.isNotEmpty) {
      profile ??= {};
      profile['role'] = firestoreRole;
      if (firestoreName != null && firestoreName.isNotEmpty) {
        profile['name'] = firestoreName;
      }
      await hive.saveUserProfile(profile);
    }

    // Restore user game sessions from cloud into local Hive during splash loading
    try {
      await SyncService(hive).restoreDataFromCloud(user.uid);
      if (mounted) {
        context.read<AppProvider>().loadProgress();
        context.read<AppProvider>().setSyncStatus(true);
      }
    } catch (_) {}

    if (!mounted) return;

    // Auto-fetch linked Caregiver name if patient has a connected caregiver
    String? caretakerName = profile?['caretakerName'];
    if (firestoreCaregiverId != null && firestoreCaregiverId.isNotEmpty) {
      try {
        final cgDoc = await FirebaseFirestore.instance.collection('users').doc(firestoreCaregiverId).get();
        if (cgDoc.exists && cgDoc.data()?['name'] != null) {
          caretakerName = cgDoc.data()!['name'];
          if (profile != null) {
            profile['caretakerName'] = caretakerName;
            await hive.saveUserProfile(profile);
          }
        }
      } catch (_) {}
    }

    if (!mounted) return;

    // 3. Route according to established profile
    if (profile != null && profile['role'] != null) {
      final role = profile['role'] ?? 'patient';
      context.read<AppProvider>().setRole(role);
      context.read<AppProvider>().setUserProfile(
        profile['name'] ?? '', 
        profile['age'] ?? '', 
        profile['gender'] ?? '', 
        profile['language'] ?? 'English',
        caretakerName: caretakerName,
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
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF00221E),
      body: Stack(
        children: [
          // Emerald Neural Network Background Wallpaper
          Positioned.fill(
            child: Image.asset(
              'assets/images/splash_bg.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF002824), Color(0xFF004D40), Color(0xFF001E1A)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          
          // Subtle Dark Gradient Overlay for optimal contrast
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF001B17).withValues(alpha: 0.5),
                    Colors.transparent,
                    const Color(0xFF001B17).withValues(alpha: 0.7),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // Content Overlay
          SafeArea(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 70),

                  // Glowing Emerald Brain App Logo
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00BFA5).withValues(alpha: 0.35),
                          blurRadius: 30,
                          spreadRadius: 2,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/app_icon.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: const Color(0xFF00695C),
                          child: const Icon(Icons.psychology_rounded, size: 60, color: Colors.white),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // App Title
                  const Text(
                    'NEUROVERSE',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.5,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Color(0xFF004D40),
                          blurRadius: 16,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Subtitle
                  const Text(
                    'Care Together. Grow Together.',
                    style: TextStyle(
                      fontSize: 15,
                      color: Color(0xFF80CBC4),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                    ),
                  ),

                  const Spacer(),

                  // Loading Text
                  AnimatedBuilder(
                    animation: _glowAnimation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _glowAnimation.value.clamp(0.4, 1.0),
                        child: child,
                      );
                    },
                    child: const Text(
                      'Getting neuroverse ready',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                        fontSize: 13.5,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Aesthetic Glowing Capsule Progress Bar
                  AnimatedBuilder(
                    animation: _animController,
                    builder: (context, child) {
                      return Container(
                        width: 140,
                        height: 4,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white.withValues(alpha: 0.12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF26A69A).withValues(alpha: _glowAnimation.value * 0.4),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Stack(
                            children: [
                              Positioned(
                                left: -40 + (_animController.value * 160),
                                width: 50,
                                height: 4,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Colors.transparent,
                                        Color(0xFF80CBC4),
                                        Color(0xFF26A69A),
                                        Colors.transparent,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 52),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
