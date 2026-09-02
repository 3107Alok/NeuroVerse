import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../providers/app_provider.dart';
import '../../../../core/services/firebase_link_service.dart';
import '../../../../core/services/notification_service.dart';
import 'patient_home_tab.dart';
import '../games/game_hub/game_hub_tab.dart';
import '../progress/patient_progress_tab.dart';
import '../profile/patient_profile_tab.dart';
import '../voice/voice_mode_screen.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../data/local/hive_service.dart';
import '../../../../core/services/sync_service.dart';
import '../../auth/auth_screen.dart';
import '../../../../core/widgets/about_neuroverse_dialog.dart';

class PatientMainScreen extends StatefulWidget {
  const PatientMainScreen({super.key});

  @override
  State<PatientMainScreen> createState() => _PatientMainScreenState();
}

class _PatientMainScreenState extends State<PatientMainScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _notifications = true;
  bool _audio = true;
  late AnimationController _syncController;

  @override
  void initState() {
    super.initState();
    _syncController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    
    // Schedule daily reminder for patient
    NotificationService().scheduleDailyReminder();
  }

  @override
  void dispose() {
    _syncController.dispose();
    super.dispose();
  }

  final List<Widget> _tabs = [
    const PatientHomeTab(),
    const GameHubTab(),
    const PatientProgressTab(),
    const PatientProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final isDataSynced = context.watch<AppProvider>().isDataSynced;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/app_icon.jpg',
                width: 30,
                height: 30,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00796B),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.psychology_rounded, size: 20, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'NeuroVerse',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 21,
                letterSpacing: 0.3,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        systemOverlayStyle: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: isDark ? Colors.white12 : Colors.grey.shade300,
            height: 1.0,
          ),
        ),
        actions: [
          // 1. Sync Button (Left of Notification)
          Stack(
            alignment: Alignment.center,
            children: [
              RotationTransition(
                turns: _syncController,
                child: IconButton(
                  icon: const Icon(Icons.sync, size: 22, color: Colors.grey),
                  tooltip: 'Cloud Sync',
                  onPressed: () async {
                    if (_syncController.isAnimating) return;
                    
                    if (isDataSynced) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('All data is already synced to cloud! ☁️')),
                      );
                      return;
                    }

                    _syncController.repeat();
                    
                    await showDialog<bool>(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => const _SyncDialog(),
                    );
                    
                    if (mounted) {
                      _syncController.stop();
                      _syncController.reset();
                    }
                  },
                ),
              ),
              Positioned(
                right: 10,
                top: 12,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: isDataSynced ? Colors.green : Colors.orange,
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 1.8),
                  ),
                ),
              ),
            ],
          ),

          // 2. Notification Button (Middle)
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('link_requests')
                .where('patientId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                .where('status', isEqualTo: 'pending')
                .snapshots(),
            builder: (context, snapshot) {
              int requestCount = snapshot.data?.docs.length ?? 0;
              return Stack(
                alignment: Alignment.center,
                children: [
                  Builder(
                    builder: (innerContext) => IconButton(
                      icon: const Icon(Icons.notifications_none_rounded, size: 24),
                      tooltip: 'Notifications',
                      onPressed: () {
                        Scaffold.of(innerContext).openEndDrawer();
                      },
                    ),
                  ),
                  if (requestCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                        child: Text('$requestCount', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ),
                ],
              );
            },
          ),

          // 3. Settings Button (Top Right Outer Edge)
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFF00796B).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.settings_outlined, color: Color(0xFF00796B), size: 20),
            ),
            tooltip: 'Settings',
            onPressed: _openPatientSettingsSheet,
          ),
          const SizedBox(width: 8),
        ],
      ),
      endDrawer: _buildNotificationDrawer(),
      body: _tabs[_currentIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (context) => const VoiceModeScreen(),
          );
        },
        backgroundColor: Theme.of(context).primaryColor,
        shape: const CircleBorder(),
        elevation: 4,
        child: const Icon(Icons.mic, color: Colors.white, size: 28),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        color: Theme.of(context).scaffoldBackgroundColor,
        elevation: 16,
        shadowColor: Colors.black45,
        surfaceTintColor: Colors.transparent,
        padding: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias, // Ensures internal borders follow the notch
        child: Container(
          height: 65,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: Colors.grey.shade300, width: 1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(child: _buildNavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home', index: 0)),
              Expanded(child: _buildNavItem(icon: Icons.assignment_outlined, activeIcon: Icons.assignment, label: 'Games', index: 1)),
              const SizedBox(width: 48), // Empty space for FAB
              Expanded(child: _buildNavItem(icon: Icons.insert_chart_outlined, activeIcon: Icons.insert_chart, label: 'Progress', index: 2)),
              Expanded(child: _buildNavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profile', index: 3)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationDrawer() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final drawerBg = isDark ? const Color(0xFF141A1B) : const Color(0xFFF7F9F9);

    return Drawer(
      backgroundColor: drawerBg,
      child: Column(
        children: [
          // Aesthetic Gradient Header
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              bottom: 20,
              left: 20,
              right: 16,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF00382E), const Color(0xFF005B4E)]
                    : [const Color(0xFF00695C), const Color(0xFF004D40)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.mark_chat_unread_rounded, color: Colors.white, size: 14),
                          SizedBox(width: 6),
                          Text(
                            'Invitations & Alerts',
                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Notifications',
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                ),
                const SizedBox(height: 4),
                Text(
                  'Caregiver connection requests & updates',
                  style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13),
                ),
              ],
            ),
          ),

          // Notification List Stream
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('link_requests')
                  .where('patientId', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
                  .where('status', isEqualTo: 'pending')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF00796B).withOpacity(0.08),
                              border: Border.all(color: const Color(0xFF00796B).withOpacity(0.2), width: 2),
                            ),
                            child: const Icon(
                              Icons.done_all_rounded,
                              size: 44,
                              color: Color(0xFF00796B),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'No Pending Invitations',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'You are all caught up! When a caregiver sends a link request with your Connect Code, it will show up here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? Colors.white60 : Colors.grey.shade600,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final requestId = docs[index].id;
                    final caregiverName = data['caregiverName'] ?? 'Unknown Caregiver';
                    final caregiverId = data['caregiverId'];

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E2829) : Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFF00796B).withOpacity(isDark ? 0.35 : 0.2),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00796B).withOpacity(isDark ? 0.15 : 0.08),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Ribbon Header
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00796B).withOpacity(0.08),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF00796B),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Caregiver Link Request',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF00796B),
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.shade500.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Pending Approval',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.amber.shade800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Caregiver Info Body
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    // Caregiver Avatar with verified icon
                                    Stack(
                                      children: [
                                        CircleAvatar(
                                          radius: 26,
                                          backgroundColor: const Color(0xFF00796B),
                                          child: Text(
                                            caregiverName.isNotEmpty ? caregiverName[0].toUpperCase() : 'C',
                                            style: const TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          right: 0,
                                          bottom: 0,
                                          child: Container(
                                            padding: const EdgeInsets.all(3),
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF004D40),
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.volunteer_activism_rounded,
                                              size: 12,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            caregiverName,
                                            style: TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.bold,
                                              color: isDark ? Colors.white : Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Row(
                                            children: [
                                              Icon(Icons.shield_outlined, size: 13, color: isDark ? Colors.white60 : Colors.grey.shade600),
                                              const SizedBox(width: 4),
                                              Text(
                                                'Verified Caregiver',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: isDark ? Colors.white60 : Colors.grey.shade600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),

                                // Description Context Box
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: isDark ? Colors.white.withOpacity(0.04) : Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.info_outline_rounded,
                                        size: 16,
                                        color: Color(0xFF00796B),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Connecting will allow $caregiverName to follow your cognitive therapy journey, track daily game scores, and receive vital health notifications.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            height: 1.45,
                                            color: isDark ? Colors.white70 : Colors.grey.shade700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Action Buttons Row
                                Row(
                                  children: [
                                    // Decline Button
                                    Expanded(
                                      flex: 2,
                                      child: OutlinedButton.icon(
                                        onPressed: () async {
                                          await context.read<FirebaseLinkService>().rejectLinkRequest(requestId);
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Text('Declined invitation from $caregiverName.'),
                                                backgroundColor: Colors.grey.shade800,
                                              ),
                                            );
                                          }
                                        },
                                        icon: const Icon(Icons.close_rounded, size: 16, color: Colors.redAccent),
                                        label: const Text(
                                          'Decline',
                                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent, fontSize: 13),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(color: Colors.redAccent.withOpacity(0.4)),
                                          backgroundColor: Colors.redAccent.withOpacity(0.06),
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    // Accept & Connect Button
                                    Expanded(
                                      flex: 3,
                                      child: ElevatedButton.icon(
                                        onPressed: () async {
                                          await context.read<FirebaseLinkService>().acceptLinkRequest(requestId, caregiverId);
                                          if (context.mounted) {
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Row(
                                                  children: [
                                                    const Icon(Icons.check_circle_rounded, color: Colors.white),
                                                    const SizedBox(width: 8),
                                                    Expanded(child: Text('Connected with $caregiverName! 🎉')),
                                                  ],
                                                ),
                                                backgroundColor: const Color(0xFF00796B),
                                              ),
                                            );
                                          }
                                        },
                                        icon: const Icon(Icons.check_rounded, size: 18, color: Colors.white),
                                        label: const Text(
                                          'Accept & Connect',
                                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF00796B),
                                          foregroundColor: Colors.white,
                                          elevation: 2,
                                          shadowColor: const Color(0xFF00796B).withOpacity(0.4),
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({required IconData icon, required IconData activeIcon, required String label, required int index}) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? Theme.of(context).primaryColor : Colors.grey;
    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            decoration: BoxDecoration(
              color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.2) : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(isSelected ? activeIcon : icon, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  void _openPatientSettingsSheet() {
    final user = FirebaseAuth.instance.currentUser;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final provider = context.watch<AppProvider>();
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final isDataSynced = provider.isDataSynced;
            final sheetBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
            final cardBg = isDark ? const Color(0xFF262626) : Colors.white;
            final borderColor = isDark ? Colors.white12 : Colors.grey.shade200;
            final primaryTextColor = isDark ? Colors.white : Colors.black87;
            final secondaryTextColor = isDark ? Colors.white70 : Colors.grey.shade600;

            return Container(
              decoration: BoxDecoration(
                color: sheetBg,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white24 : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00796B).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.settings_rounded, color: Color(0xFF00796B), size: 20),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Patient Settings',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryTextColor),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: isDark ? Colors.white70 : Colors.grey),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: borderColor),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      children: [
                        // Account summary card
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF252D2E) : const Color(0xFF00796B).withOpacity(0.06),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF00796B).withOpacity(0.2)),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: const Color(0xFF00796B),
                                child: Text(
                                  (provider.userName?.isNotEmpty ?? false)
                                      ? provider.userName![0].toUpperCase()
                                      : 'P',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      provider.userName ?? 'Patient User',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: primaryTextColor),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      user?.email ?? 'Logged in patient',
                                      style: TextStyle(fontSize: 12, color: secondaryTextColor),
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  setState(() => _currentIndex = 3);
                                },
                                style: TextButton.styleFrom(foregroundColor: const Color(0xFF00796B)),
                                child: const Text('Edit', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Section 1: Appearance & Theme
                        Text(
                          'Appearance & Theme',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isDark ? Colors.white60 : Colors.grey.shade600, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: borderColor),
                          ),
                          child: SwitchListTile.adaptive(
                            value: provider.isDarkMode,
                            activeColor: const Color(0xFF00796B),
                            secondary: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: provider.isDarkMode ? Colors.amber.shade900.withOpacity(0.2) : const Color(0xFF00796B).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                provider.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                                color: provider.isDarkMode ? Colors.amber.shade400 : const Color(0xFF00796B),
                                size: 20,
                              ),
                            ),
                            title: Text('Dark Mode', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primaryTextColor)),
                            subtitle: Text(provider.isDarkMode ? 'Dark theme enabled' : 'Light theme enabled', style: TextStyle(fontSize: 12, color: secondaryTextColor)),
                            onChanged: (val) {
                              provider.setDarkMode(val);
                              setSheetState(() {});
                            },
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Section 2: Preferences & Audio
                        Text(
                          'Preferences & Audio',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isDark ? Colors.white60 : Colors.grey.shade600, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            children: [
                              SwitchListTile.adaptive(
                                value: _notifications,
                                activeColor: const Color(0xFF00796B),
                                secondary: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00796B).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.notifications_active_outlined, color: Color(0xFF00796B), size: 20),
                                ),
                                title: Text('Exercise Reminders', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primaryTextColor)),
                                subtitle: Text('Daily notifications to complete brain games', style: TextStyle(fontSize: 12, color: secondaryTextColor)),
                                onChanged: (val) {
                                  setSheetState(() => _notifications = val);
                                  setState(() => _notifications = val);
                                },
                              ),
                              Divider(height: 1, color: borderColor),
                              SwitchListTile.adaptive(
                                value: _audio,
                                activeColor: const Color(0xFF00796B),
                                secondary: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00796B).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.volume_up_outlined, color: Color(0xFF00796B), size: 20),
                                ),
                                title: Text('Sound & Audio Effects', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primaryTextColor)),
                                subtitle: Text('In-game sound cues and voice prompt feedback', style: TextStyle(fontSize: 12, color: secondaryTextColor)),
                                onChanged: (val) {
                                  setSheetState(() => _audio = val);
                                  setState(() => _audio = val);
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Section 3: Data & Cloud Sync
                        Text(
                          'Data & Cloud Sync',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isDark ? Colors.white60 : Colors.grey.shade600, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: const Color(0xFF00796B).withOpacity(0.12), borderRadius: BorderRadius.circular(8)),
                                  child: const Icon(Icons.cloud_done_rounded, color: Color(0xFF00796B), size: 18),
                                ),
                                title: Text('Cloud Sync Status', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primaryTextColor)),
                                subtitle: Text(isDataSynced ? 'All local sessions saved in cloud' : 'Unsynced sessions pending upload', style: TextStyle(fontSize: 12, color: secondaryTextColor)),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isDataSynced ? Colors.green.shade50 : Colors.orange.shade50,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isDataSynced ? 'Synced 🟢' : 'Pending 🟠',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isDataSynced ? Colors.green.shade800 : Colors.orange.shade900,
                                    ),
                                  ),
                                ),
                              ),
                              Divider(height: 1, color: borderColor),
                              ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                                  child: Icon(Icons.sync_rounded, color: primaryTextColor, size: 18),
                                ),
                                title: Text('Sync Data Now', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primaryTextColor)),
                                subtitle: Text('Push local games and progress to cloud', style: TextStyle(fontSize: 12, color: secondaryTextColor)),
                                trailing: Icon(Icons.chevron_right, size: 18, color: isDark ? Colors.white38 : Colors.grey),
                                onTap: () async {
                                  Navigator.pop(ctx);
                                  final hive = context.read<HiveService>();
                                  final syncService = SyncService(hive);
                                  _syncController.repeat();
                                  final success = await syncService.syncLocalDataToCloud();
                                  if (mounted) {
                                    _syncController.stop();
                                    _syncController.reset();
                                    context.read<AppProvider>().setSyncStatus(true);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(success ? 'All data synchronized successfully! ☁️' : 'Sync completed.'),
                                        duration: const Duration(seconds: 2),
                                      ),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Section 4: Application & Sign Out
                        Text(
                          'Application',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: isDark ? Colors.white60 : Colors.grey.shade600, letterSpacing: 0.5),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: borderColor),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00796B).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.info_outline_rounded, color: Color(0xFF00796B), size: 18),
                                ),
                                title: Text('About NeuroVerse', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primaryTextColor)),
                                subtitle: Text('Mission, capabilities & platform info', style: TextStyle(fontSize: 12, color: secondaryTextColor)),
                                trailing: Icon(Icons.chevron_right_rounded, size: 20, color: isDark ? Colors.white38 : Colors.grey),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  showAboutNeuroVerseDialog(context);
                                },
                              ),
                              Divider(height: 1, color: borderColor),
                              ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                                  child: Icon(Icons.verified_outlined, color: primaryTextColor, size: 18),
                                ),
                                title: Text('Version', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: primaryTextColor)),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00796B).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text('1.0.0', style: TextStyle(fontSize: 12, color: Color(0xFF00796B), fontWeight: FontWeight.bold)),
                                ),
                              ),
                              Divider(height: 1, color: borderColor),
                              ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
                                  child: const Icon(Icons.logout_rounded, color: Colors.red, size: 18),
                                ),
                                title: const Text('Sign Out', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red)),
                                trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.red),
                                onTap: () => _handleSignOut(ctx),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleSignOut(BuildContext? sheetContext) async {
    final isSynced = context.read<AppProvider>().isDataSynced;
    final hive = context.read<HiveService>();
    final syncService = SyncService(hive);
    final nav = Navigator.of(context);

    if (!isSynced) {
      final syncedNow = await syncService.syncLocalDataToCloud();
      if (syncedNow && mounted) {
        context.read<AppProvider>().setSyncStatus(true);
      } else {
        if (!mounted) return;
        final bool? proceed = await showDialog<bool>(
          context: context,
          builder: (dialogCtx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
                SizedBox(width: 10),
                Text('Unsynced Data', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
            content: const Text(
              'Your offline game progress has not been synchronized with the cloud.\n\nSigning out now may cause un-synced data to be lost.\n\nAre you sure you want to sign out anyway?',
              style: TextStyle(fontSize: 14, height: 1.4),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx, false),
                child: const Text('Cancel & Stay', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(dialogCtx, true),
                child: const Text('Sign Out Anyway'),
              ),
            ],
          ),
        );
        if (proceed != true) return;
      }
    } else {
      final bool? confirm = await showDialog<bool>(
        context: context,
        builder: (dialogCtx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Sign Out?'),
          content: const Text('Are you sure you want to log out of your account?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogCtx, false), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogCtx, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              child: const Text('Sign Out'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    if (sheetContext != null && sheetContext.mounted) {
      Navigator.pop(sheetContext);
    }

    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      await hive.clearGameSessions();
      await hive.saveUserProfile({});
      context.read<AppProvider>().clearProgress();
      context.read<AppProvider>().setSyncStatus(true);
      nav.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const AuthScreen()),
        (route) => false,
      );
    }
  }
}

class _SyncDialog extends StatefulWidget {
  const _SyncDialog({Key? key}) : super(key: key);

  @override
  State<_SyncDialog> createState() => _SyncDialogState();
}

class _SyncDialogState extends State<_SyncDialog> {
  bool _isDone = false;
  String _title = "Syncing Data...";
  String _subtitle = "Please wait while we save your progress.";

  @override
  void initState() {
    super.initState();
    _startSync();
  }

  Future<void> _startSync() async {
    final hive = context.read<HiveService>();
    final syncService = SyncService(hive);
    final success = await syncService.syncLocalDataToCloud();
    if (mounted) {
      if (success) {
        context.read<AppProvider>().setSyncStatus(true);
        setState(() {
          _isDone = true;
          _title = "Synced Successfully!";
          _subtitle = "Your progress is saved securely in the cloud.";
        });
        await Future.delayed(const Duration(milliseconds: 1200));
        if (mounted) Navigator.of(context).pop(true);
      } else {
        setState(() {
          _title = "Sync Failed";
          _subtitle = "Check your internet connection and try again.";
        });
        await Future.delayed(const Duration(milliseconds: 1800));
        if (mounted) Navigator.of(context).pop(false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: _isDone 
                ? const Icon(Icons.check_circle, color: Colors.green, size: 80, key: ValueKey('done'))
                : SizedBox(
                    key: const ValueKey('loading'),
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(
                      strokeWidth: 6,
                      valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
                    ),
                  ),
          ),
          const SizedBox(height: 32),
          Text(
            _title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            _subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
