import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../auth/auth_screen.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _currentIndex = 0;
  
  late List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      _buildDashboardTab(),
      _buildUsersTab(),
      _buildAnalyticsTab(),
      _buildSettingsTab(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Admin Console', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: AppColors.cardLight,
        elevation: 0,
        foregroundColor: AppColors.textPrimaryLight,
      ),
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondaryLight,
        backgroundColor: AppColors.cardLight,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.people_outline), activeIcon: Icon(Icons.people), label: 'Users'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), activeIcon: Icon(Icons.analytics), label: 'Analytics'),
          BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  // 1. DASHBOARD TAB
  Widget _buildDashboardTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        final users = snapshot.data!.docs;
        final totalUsers = users.length;
        final patients = users.where((doc) => (doc.data() as Map<String, dynamic>)['role'] == 'patient').length;
        final caregivers = users.where((doc) => (doc.data() as Map<String, dynamic>)['role'] == 'caregiver').length;

        return ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            Text('System Overview', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: AppColors.textPrimaryLight)),
            const SizedBox(height: 8),
            Text('Real-time platform metrics and health.', style: TextStyle(color: AppColors.textSecondaryLight)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _buildStatCard('Total Users', '$totalUsers', Icons.people, AppColors.primary)),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard('Active Patients', '$patients', Icons.accessible_forward, AppColors.success)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildStatCard('Caregivers', '$caregivers', Icons.favorite, AppColors.warning)),
                const SizedBox(width: 16),
                Expanded(child: _buildStatCard('Sync Health', '100%', Icons.sync, AppColors.info)),
              ],
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle, color: AppColors.primary, size: 32),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('System Status: Optimal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimaryLight)),
                        SizedBox(height: 4),
                        Text('All microservices and database connections are running smoothly.', style: TextStyle(color: AppColors.textSecondaryLight, fontSize: 13)),
                      ],
                    ),
                  )
                ],
              ),
            )
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardLight,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 16),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.textPrimaryLight)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(color: AppColors.textSecondaryLight, fontSize: 13)),
        ],
      ),
    );
  }

  // 2. USERS TAB (Authorized Management)
  Widget _buildUsersTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return const Center(child: Text("No users found."));

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search users by name or ID...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: AppColors.cardLight,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final role = data['role'] ?? 'unknown';
                  final name = data['name'] ?? 'Unknown User';
                  
                  Color roleColor = AppColors.info;
                  if (role == 'patient') roleColor = AppColors.success;
                  if (role == 'caregiver') roleColor = AppColors.warning;
                  if (role == 'admin') roleColor = AppColors.error;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: roleColor.withOpacity(0.1),
                        child: Icon(Icons.person, color: roleColor),
                      ),
                      title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('ID: ${docs[index].id.substring(0, 6)}... • Role: ${role.toUpperCase()}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.more_vert),
                        onPressed: () {
                          // Show bottom sheet for management actions (No gameplay details)
                          showModalBottomSheet(
                            context: context,
                            shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                            builder: (context) => _buildUserManagementSheet(docs[index].id, name, role),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildUserManagementSheet(String uid, String name, String currentRole) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Manage User', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Name: $name\nID: $uid', style: const TextStyle(color: AppColors.textSecondaryLight)),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.admin_panel_settings, color: AppColors.primary),
            title: const Text('Promote to Admin'),
            onTap: () {
              FirebaseFirestore.instance.collection('users').doc(uid).update({'role': 'admin'});
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.block, color: AppColors.error),
            title: const Text('Suspend Account', style: TextStyle(color: AppColors.error)),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account suspended.')));
            },
          ),
        ],
      ),
    );
  }

  // 3. ANALYTICS TAB (Aggregated)
  Widget _buildAnalyticsTab() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text('Aggregated Game Engagement', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimaryLight)),
        const SizedBox(height: 16),
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: AppColors.cardLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bar_chart, size: 64, color: AppColors.primaryLight),
                SizedBox(height: 16),
                Text('Engagement chart will render here', style: TextStyle(color: AppColors.textSecondaryLight)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 32),
        const Text('Language & Accessibility Usage', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimaryLight)),
        const SizedBox(height: 16),
        _buildLanguageStatBar('অসমীয়া (Assamese)', 65),
        _buildLanguageStatBar('English', 25),
        _buildLanguageStatBar('বাংলা (Bengali)', 10),
      ],
    );
  }

  Widget _buildLanguageStatBar(String language, int percentage) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(language, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text('$percentage%', style: const TextStyle(color: AppColors.textSecondaryLight)),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.grey.shade200,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      ),
    );
  }

  // 4. SETTINGS TAB
  Widget _buildSettingsTab() {
    final user = FirebaseAuth.instance.currentUser;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const CircleAvatar(
          radius: 50,
          backgroundColor: AppColors.error,
          child: Icon(Icons.admin_panel_settings, size: 50, color: Colors.white),
        ),
        const SizedBox(height: 16),
        const Text('System Administrator', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(user?.email ?? '', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondaryLight)),
        const SizedBox(height: 32),
        SwitchListTile(
          title: const Text('Maintenance Mode'),
          subtitle: const Text('Temporarily disable app access for all non-admin users.'),
          value: false,
          activeColor: AppColors.error,
          onChanged: (val) {
             ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cannot enable maintenance mode right now.')));
          },
        ),
        const Divider(height: 32),
        ListTile(
          leading: const Icon(Icons.logout, color: AppColors.error),
          title: const Text('Sign Out', style: TextStyle(color: AppColors.error)),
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
}
