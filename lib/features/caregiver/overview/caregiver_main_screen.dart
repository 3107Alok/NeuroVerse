import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/smart_alerts_service.dart';
import '../../../auth/auth_screen.dart';
import 'package:provider/provider.dart';
import '../../../../providers/app_provider.dart';
import '../../../../core/services/firebase_link_service.dart';

class CaregiverMainScreen extends StatefulWidget {
  const CaregiverMainScreen({super.key});

  @override
  State<CaregiverMainScreen> createState() => _CaregiverMainScreenState();
}

class _CaregiverMainScreenState extends State<CaregiverMainScreen> {
  int _currentIndex = 0;
  final SmartAlertsService _alertsService = SmartAlertsService();

  late List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      _buildOverviewTab(),
      _buildPatientsTab(),
      _buildAlertsTab(),
      _buildProfileTab(),
    ];
  }

  // AESTHETIC APP BAR
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Caregiver Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Overview'),
          BottomNavigationBarItem(icon: Icon(Icons.people_outline), activeIcon: Icon(Icons.people), label: 'Patients'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_outlined), activeIcon: Icon(Icons.notifications), label: 'Alerts'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  // 1. OVERVIEW TAB
  Widget _buildOverviewTab() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Center(child: Text("Not logged in"));

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!.data() as Map<String, dynamic>?;
        final patients = List<String>.from(data?['linkedPatients'] ?? []);

        return ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            Text('Welcome Back!', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Here is the summary of your connected patients.', style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _buildStatCard('Connected Patients', '${patients.length}', Icons.people, Colors.blue)),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard('Today\'s Activities', '4', Icons.check_circle, Colors.green)), // Mock aggregate
              ],
            ),
            const SizedBox(height: 24),
            const Text('Recent Sessions Timeline', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (patients.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(32), child: Text("No patients linked yet. Go to profile to send a request.")))
            else
              _buildRecentSessionsTimeline(patients),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 16),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildRecentSessionsTimeline(List<String> patients) {
    return StreamBuilder<QuerySnapshot>(
      // For simplicity in prototype, just grab first patient's sessions. 
      // In production, we'd use a CollectionGroup query across all linked patients.
      stream: FirebaseFirestore.instance
          .collection('users').doc(patients.first).collection('game_sessions')
          .orderBy('timestamp', descending: true)
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Text("No recent sessions found.");
        
        return Column(
          children: docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: CircleAvatar(backgroundColor: Colors.purple.withOpacity(0.1), child: const Icon(Icons.gamepad, color: Colors.purple)),
                title: Text(data['gameCategory'] ?? 'Activity', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Accuracy: ${data['accuracyPercentage'] ?? 0}% • Diff: Level ${data['difficultyLevel'] ?? 1}'),
                trailing: const Icon(Icons.chevron_right),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // 2. PATIENTS TAB (Detail View)
  Widget _buildPatientsTab() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!.data() as Map<String, dynamic>?;
        final patients = List<String>.from(data?['linkedPatients'] ?? []);
        
        if (patients.isEmpty) {
          return const Center(child: Text("No patients connected."));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: patients.length,
          itemBuilder: (context, index) {
            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('users').doc(patients[index]).get(),
              builder: (context, pSnap) {
                if (!pSnap.hasData) return const Card(child: ListTile(title: Text('Loading...')));
                final pData = pSnap.data!.data() as Map<String, dynamic>?;
                final pName = pData?['name'] ?? 'Unknown Patient';
                
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ExpansionTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(pName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    subtitle: Text('ID: ${patients[index].substring(0,6)}...'),
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(16.0),
                        child: Text("Analytics Overview", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      // Mock Analytics
                      ListTile(
                        leading: const Icon(Icons.trending_up, color: Colors.green),
                        title: const Text('Trend Direction'),
                        subtitle: const Text('Improving overall accuracy across tasks.'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.bar_chart, color: Colors.blue),
                        title: const Text('Difficulty Changes'),
                        subtitle: const Text('Maintained level 2 in Memory Match.'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.calendar_today, color: Colors.orange),
                        title: const Text('Adherence History'),
                        subtitle: const Text('Active 4 out of last 7 days.'),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // 3. ALERTS TAB
  Widget _buildAlertsTab() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!.data() as Map<String, dynamic>?;
        final patients = List<String>.from(data?['linkedPatients'] ?? []);
        
        if (patients.isEmpty) return const Center(child: Text("No patients connected."));

        return FutureBuilder<List<SmartAlert>>(
          future: _alertsService.generateAlertsForPatient(patients.first), // Just grabbing first for demo
          builder: (context, aSnap) {
            if (aSnap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            final alerts = aSnap.data ?? [];
            
            if (alerts.isEmpty) {
              return const Center(child: Text("No smart alerts generated yet."));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: alerts.length,
              itemBuilder: (context, index) {
                final alert = alerts[index];
                Color badgeColor = alert.severity == 'critical' ? Colors.red : 
                                   (alert.severity == 'warning' ? Colors.orange : Colors.blue);
                IconData alertIcon = alert.severity == 'critical' ? Icons.warning : 
                                     (alert.severity == 'warning' ? Icons.info_outline : Icons.notifications);
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 4,
                  shadowColor: badgeColor.withOpacity(0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [Colors.white, badgeColor.withOpacity(0.05)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: badgeColor.withOpacity(0.1),
                          child: Icon(alertIcon, color: badgeColor),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(alert.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 8),
                              Text(alert.message, style: TextStyle(color: Colors.grey.shade700)),
                              const SizedBox(height: 12),
                              Text(
                                '${alert.timestamp.day}/${alert.timestamp.month}/${alert.timestamp.year}',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // 4. PROFILE TAB
  Widget _buildProfileTab() {
    final user = FirebaseAuth.instance.currentUser;
    final appProvider = context.watch<AppProvider>();
    
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const CircleAvatar(
          radius: 50,
          backgroundColor: Colors.green,
          child: Icon(Icons.person, size: 50, color: Colors.white),
        ),
        const SizedBox(height: 16),
        Text(appProvider.userName ?? 'Caregiver', textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(user?.email ?? '', textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 24),
        
        // Basic Details
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Basic Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green)),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today, color: Colors.blueGrey),
                  title: const Text('Age'),
                  trailing: Text(appProvider.userAge ?? 'Not set', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.person_outline, color: Colors.blueGrey),
                  title: const Text('Gender'),
                  trailing: Text(appProvider.userGender ?? 'Not set', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ],
            ),
          ),
        ),
        
        const SizedBox(height: 24),
        ListTile(
          leading: const Icon(Icons.person_add, color: Colors.blue),
          title: const Text('Add Patient'),
          subtitle: const Text('Link to a new patient using their Unique ID'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            _showAddPatientDialog();
          },
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.settings),
          title: const Text('Notification Preferences'),
          trailing: const Icon(Icons.chevron_right),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Sign Out', style: TextStyle(color: Colors.red)),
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
    );
  }

  void _showAddPatientDialog() {
    final patientIdController = TextEditingController();
    bool isLoading = false;
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Text('Add Patient'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Enter the Patient\'s 6-character Connect Code to send them a connection request.', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: patientIdController,
                    decoration: InputDecoration(
                      labelText: '6-Character Connect Code',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: isLoading ? null : () async {
                    if (patientIdController.text.trim().isEmpty) return;
                    setState(() => isLoading = true);
                    
                    try {
                      final caregiverName = context.read<AppProvider>().userName ?? 'Your Caregiver';
                      await context.read<FirebaseLinkService>().sendLinkRequest(patientIdController.text.trim(), caregiverName);
                      
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Link request sent successfully!')),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    } finally {
                      setState(() => isLoading = false);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Send Request'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
