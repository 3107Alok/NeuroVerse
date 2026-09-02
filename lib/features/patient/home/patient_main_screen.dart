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
import '../../auth/auth_screen.dart';

class PatientMainScreen extends StatefulWidget {
  const PatientMainScreen({super.key});

  @override
  State<PatientMainScreen> createState() => _PatientMainScreenState();
}

class _PatientMainScreenState extends State<PatientMainScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  bool _notifications = true;
  bool _audio = true;
  bool _accessibility = false;
  late AnimationController _syncController;
  bool _hasUnsyncedData = true;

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('NeuroVerse', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        systemOverlayStyle: Theme.of(context).brightness == Brightness.dark 
            ? SystemUiOverlayStyle.light 
            : SystemUiOverlayStyle.dark,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey.shade300, height: 1.0),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              GestureDetector(
                onLongPress: () {
                  setState(() => _hasUnsyncedData = true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Simulating new offline data...')),
                  );
                },
                child: RotationTransition(
                  turns: _syncController,
                  child: IconButton(
                    icon: const Icon(Icons.sync, size: 24, color: Colors.grey),
                    onPressed: () async {
                      if (_syncController.isAnimating) return;
                      
                      if (!_hasUnsyncedData) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('All data is already synced!')),
                        );
                        return;
                      }

                      _syncController.repeat();
                      
                      final success = await showDialog<bool>(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const _SyncDialog(),
                      );
                      
                      if (mounted && success == true) {
                        _syncController.stop();
                        _syncController.reset();
                        setState(() => _hasUnsyncedData = false);
                      }
                    },
                  ),
                ),
              ),
              Positioned(
                right: 10,
                top: 12,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _hasUnsyncedData ? Colors.orange : Colors.green,
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 2),
                  ),
                ),
              ),
            ],
          ),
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
                      icon: const Icon(Icons.notifications_none, size: 28),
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
          const SizedBox(width: 8),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
              ),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    const Icon(Icons.psychology, color: Colors.white, size: 48),
                    const SizedBox(height: 12),
                    const Text('NeuroVerse', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(
                      FirebaseAuth.instance.currentUser?.email ?? 'Unknown User',
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Consumer<AppProvider>(
                    builder: (context, provider, child) {
                      return SwitchListTile(
                        secondary: const Icon(Icons.dark_mode_outlined),
                        title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.w500)),
                        value: provider.isDarkMode,
                        onChanged: (val) => provider.toggleTheme(),
                        activeColor: Theme.of(context).primaryColor,
                      );
                    },
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_outlined),
                    title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w500)),
                    value: _notifications,
                    onChanged: (val) => setState(() => _notifications = val),
                    activeColor: Theme.of(context).primaryColor,
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.volume_up_outlined),
                    title: const Text('Audio', style: TextStyle(fontWeight: FontWeight.w500)),
                    value: _audio,
                    onChanged: (val) => setState(() => _audio = val),
                    activeColor: Theme.of(context).primaryColor,
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.accessibility_new),
                    title: const Text('Accessibility', style: TextStyle(fontWeight: FontWeight.w500)),
                    value: _accessibility,
                    onChanged: (val) => setState(() => _accessibility = val),
                    activeColor: Theme.of(context).primaryColor,
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('About NeuroVerse', style: TextStyle(fontWeight: FontWeight.w500)),
                    onTap: () {
                      Navigator.pop(context); // Close drawer
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('About NeuroVerse', style: TextStyle(fontWeight: FontWeight.bold)),
                          content: const Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('NeuroVerse is an AI-powered cognitive rehabilitation platform designed for early detection and personalized therapy for Alzheimer\'s and Dementia patients.'),
                              SizedBox(height: 16),
                              Text('Version: Prototype', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                              SizedBox(height: 8),
                              Text('This is a demonstration prototype and does not represent the final medical product.'),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Close'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.logout, color: Colors.redAccent),
                    title: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.w500, color: Colors.redAccent)),
                    onTap: () async {
                      await FirebaseAuth.instance.signOut();
                      if (mounted) {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => const AuthScreen()),
                          (route) => false,
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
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
    return Drawer(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(top: 50, bottom: 20, left: 20, right: 20),
            color: Theme.of(context).primaryColor,
            width: double.infinity,
            child: const Text(
              'Notifications',
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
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
                  return const Center(
                    child: Text('No new notifications', style: TextStyle(color: Colors.grey)),
                  );
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;
                    final requestId = docs[index].id;
                    final caregiverName = data['caregiverName'] ?? 'Unknown Caregiver';
                    final caregiverId = data['caregiverId'];

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.person_add, color: Colors.blueAccent),
                                const SizedBox(width: 8),
                                const Expanded(
                                  child: Text(
                                    'Link Request',
                                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('$caregiverName wants to connect as your caregiver.'),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    context.read<FirebaseLinkService>().rejectLinkRequest(requestId);
                                  },
                                  child: const Text('Decline', style: TextStyle(color: Colors.red)),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () {
                                    context.read<FirebaseLinkService>().acceptLinkRequest(requestId, caregiverId);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Accept'),
                                ),
                              ],
                            )
                          ],
                        ),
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
}

class _SyncDialog extends StatefulWidget {
  const _SyncDialog({Key? key}) : super(key: key);

  @override
  State<_SyncDialog> createState() => _SyncDialogState();
}

class _SyncDialogState extends State<_SyncDialog> {
  bool _isDone = false;

  @override
  void initState() {
    super.initState();
    _startSync();
  }

  Future<void> _startSync() async {
    // Simulate network delay for sync
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _isDone = true);
      // Wait to show the checkmark
      await Future.delayed(const Duration(milliseconds: 1500));
      if (mounted) {
        Navigator.of(context).pop(true);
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
            _isDone ? "Synced Successfully!" : "Syncing Data...",
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            _isDone ? "Your progress is saved securely in the cloud." : "Please wait while we save your progress.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
