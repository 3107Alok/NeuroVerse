import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/smart_alerts_service.dart';
import '../../auth/auth_screen.dart';
import 'package:provider/provider.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../data/local/hive_service.dart';
import '../../../../providers/app_provider.dart';
import '../../../../core/services/firebase_link_service.dart';
import '../../../../core/services/sync_service.dart';
import '../../../../core/widgets/about_neuroverse_dialog.dart';

class CaregiverMainScreen extends StatefulWidget {
  const CaregiverMainScreen({super.key});

  @override
  State<CaregiverMainScreen> createState() => _CaregiverMainScreenState();
}

class _CaregiverMainScreenState extends State<CaregiverMainScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  final Set<String> _expandedPatientIds = {};
  final SmartAlertsService _alertsService = SmartAlertsService();
  late AnimationController _syncController;

  @override
  void initState() {
    super.initState();
    _syncController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void dispose() {
    _syncController.dispose();
    super.dispose();
  }

  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'Good morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Good afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'Good evening';
    } else {
      return 'Good night';
    }
  }

  String _getTimeGreetingEmoji() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return '🌅';
    } else if (hour >= 12 && hour < 17) {
      return '☀️';
    } else if (hour >= 17 && hour < 21) {
      return '🌇';
    } else {
      return '🌙';
    }
  }

  DateTime? _parseDateTime(dynamic val) {
    if (val == null) return null;
    if (val is Timestamp) return val.toDate();
    if (val is DateTime) return val;
    if (val is String) return DateTime.tryParse(val);
    if (val is int) return DateTime.fromMillisecondsSinceEpoch(val);
    return null;
  }

  Widget _buildCurrentTab() {
    switch (_currentIndex) {
      case 0:
        return _buildOverviewTab();
      case 1:
        return _buildPatientsTab();
      case 2:
        return _buildAlertsTab();
      case 3:
        return _buildProfileTab();
      default:
        return _buildOverviewTab();
    }
  }

  // AESTHETIC APP BAR
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    final isDataSynced = context.watch<AppProvider>().isDataSynced;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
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
        backgroundColor: theme.cardColor,
        elevation: 0,
        foregroundColor: isDark ? Colors.white : Colors.black87,
        actions: [
          // Sync Button with Green/Orange Status Dot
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
                      _showAlreadySyncedDialog(context);
                      return;
                    }

                    _triggerForceSync();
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
                    border: Border.all(color: theme.cardColor, width: 1.8),
                  ),
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded, size: 24),
            tooltip: 'Smart Alerts',
            onPressed: () {
              setState(() => _currentIndex = 2); // Jump to Alerts Tab!
            },
          ),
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
            onPressed: _openSettingsSheet,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildCurrentTab(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: theme.cardColor,
        selectedItemColor: const Color(0xFF00796B),
        unselectedItemColor: isDark ? Colors.white54 : Colors.grey,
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
          padding: const EdgeInsets.all(20.0),
          children: [
            // Top Caregiver Hero Banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00695C), Color(0xFF00897B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00695C).withOpacity(0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.volunteer_activism_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: const Text(
                                'Caregiver Overview',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(_getTimeGreetingEmoji(), style: const TextStyle(fontSize: 14)),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${_getTimeGreeting()} • ${patients.length} connected patient${patients.length == 1 ? '' : 's'}',
                          style: const TextStyle(fontSize: 12, color: Colors.white70),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  InkWell(
                    onTap: _showAddPatientDialog,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.person_add_alt_1_rounded, size: 14, color: Colors.white),
                          SizedBox(width: 4),
                          Text('Link', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 4 Aesthetic Stat Cards (100% Live & Real Firestore Telemetry)
            _buildLiveStatCards(patients, uid),
            const SizedBox(height: 24),

            // Sessions Section
            Builder(
              builder: (context) {
                final isDark = Theme.of(context).brightness == Brightness.dark;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Cognitive Sessions',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                    ),
                    if (patients.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          'Live Tracking',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.teal.shade800),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 14),

            if (patients.isEmpty)
              Builder(
                builder: (context) {
                  final isDark = Theme.of(context).brightness == Brightness.dark;
                  return Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: isDark ? Colors.teal.withOpacity(0.3) : Colors.teal.shade100),
                      boxShadow: [
                        BoxShadow(color: Colors.teal.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00796B).withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.person_add_alt_1_rounded, size: 36, color: Color(0xFF00796B)),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'No Patients Connected Yet',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Ask your patient for their 6-character Connect Code from their profile tab to link accounts and receive real-time updates.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.grey.shade600, height: 1.4),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _showAddPatientDialog,
                          icon: const Icon(Icons.add_link_rounded, size: 18),
                          label: const Text('Connect Patient Now', style: TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00796B),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              )
            else
              _buildRecentSessionsTimeline(patients),
          ],
        );
      },
    );
  }

  Widget _buildLiveStatCards(List<String> patients, String uid) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('link_requests')
          .where('caregiverId', isEqualTo: uid)
          .snapshots(),
      builder: (context, requestSnap) {
        final requestDocs = requestSnap.data?.docs ?? [];
        final pendingDocs = requestDocs.where((d) {
          final data = d.data() as Map<String, dynamic>;
          return (data['status'] ?? 'pending').toString().toLowerCase() == 'pending';
        }).toList();
        final pendingCount = pendingDocs.length;

        if (patients.isEmpty) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildCaregiverStatCard(
                      title: 'Linked Patients',
                      value: '0',
                      subtitle: 'Tap to connect patient',
                      icon: Icons.people_alt_rounded,
                      color: const Color(0xFF00796B),
                      badge: '0 Active',
                      onTap: () => _showLinkedPatientsSheet(patients),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildCaregiverStatCard(
                      title: 'Pending Requests',
                      value: '$pendingCount Pending',
                      subtitle: pendingCount > 0 ? 'Awaiting patient approval' : 'Tap to view sent requests',
                      icon: Icons.pending_actions_rounded,
                      color: const Color(0xFF00695C),
                      badge: pendingCount > 0 ? '$pendingCount Sent' : '0 Sent',
                      onTap: _showSentRequestsSheet,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _buildCaregiverStatCard(
                      title: 'Daily Sessions',
                      value: '0 Today',
                      subtitle: 'No linked patient',
                      icon: Icons.track_changes_rounded,
                      color: const Color(0xFF00897B),
                      badge: 'Inactive',
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildCaregiverStatCard(
                      title: 'Avg Accuracy',
                      value: 'N/A',
                      subtitle: 'No data recorded',
                      icon: Icons.psychology_rounded,
                      color: const Color(0xFF004D40),
                      badge: 'Live Sync',
                    ),
                  ),
                ],
              ),
            ],
          );
        }

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(patients.first)
              .collection('game_sessions')
              .snapshots(),
          builder: (context, sessionSnap) {
            final docs = sessionSnap.data?.docs ?? [];
            
            // 1. Calculate Real Sessions Today
            final now = DateTime.now();
            final todayDocs = docs.where((d) {
              final data = d.data() as Map<String, dynamic>;
              final date = _parseDateTime(data['timestamp']);
              if (date == null) return false;
              return date.year == now.year && date.month == now.month && date.day == now.day;
            }).toList();

            final todayCount = todayDocs.length;

            // 2. Calculate Real Overall Accuracy
            double avgAccuracy = 0;
            if (docs.isNotEmpty) {
              double totalAcc = 0;
              for (var d in docs) {
                final data = d.data() as Map<String, dynamic>;
                totalAcc += (data['accuracyPercentage'] as num?)?.toDouble() ?? 0;
              }
              avgAccuracy = (totalAcc / docs.length).roundToDouble();
            }

            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildCaregiverStatCard(
                        title: 'Linked Patients',
                        value: '${patients.length}',
                        subtitle: 'Tap to view details',
                        icon: Icons.people_alt_rounded,
                        color: const Color(0xFF00796B),
                        badge: '${patients.length} Live',
                        onTap: () => _showLinkedPatientsSheet(patients),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildCaregiverStatCard(
                        title: 'Pending Requests',
                        value: '$pendingCount Pending',
                        subtitle: pendingCount > 0 ? 'Awaiting patient approval' : 'Tap to view sent requests',
                        icon: Icons.pending_actions_rounded,
                        color: const Color(0xFF00695C),
                        badge: pendingCount > 0 ? '$pendingCount Sent' : '0 Sent',
                        onTap: _showSentRequestsSheet,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _buildCaregiverStatCard(
                        title: 'Daily Sessions',
                        value: '$todayCount Today',
                        subtitle: todayCount > 0 ? '$todayCount game${todayCount > 1 ? "s" : ""} played' : 'No plays yet today',
                        icon: Icons.track_changes_rounded,
                        color: const Color(0xFF00897B),
                        badge: todayCount > 0 ? 'Active' : 'Today',
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _buildCaregiverStatCard(
                        title: 'Avg Accuracy',
                        value: docs.isNotEmpty ? '${avgAccuracy.toInt()}%' : 'N/A',
                        subtitle: docs.isNotEmpty ? 'Across ${docs.length} sessions' : 'Awaiting gameplay',
                        icon: Icons.psychology_rounded,
                        color: const Color(0xFF004D40),
                        badge: 'Real-time',
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _formatSessionTimestamp(dynamic timestamp) {
    DateTime? dt = _parseDateTime(timestamp);
    if (dt == null) return 'Recent';
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24 && dt.day == now.day) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 2) {
      return 'Yesterday';
    } else {
      return '${dt.day}/${dt.month}';
    }
  }

  Widget _buildRecentSessionsTimeline(List<String> patients) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (patients.isEmpty) {
      return const SizedBox.shrink();
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: patients.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final pid = patients[index];
        final isExpanded = _expandedPatientIds.contains(pid);

        return FutureBuilder<DocumentSnapshot>(
          future: FirebaseFirestore.instance.collection('users').doc(pid).get(),
          builder: (context, snapshot) {
            final data = snapshot.data?.data() as Map<String, dynamic>?;
            final name = data?['name'] ?? 'Patient ${index + 1}';
            final connectCode = data?['connectCode'] ?? '';

            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isExpanded
                      ? const Color(0xFF00796B)
                      : (isDark ? Colors.white12 : Colors.grey.shade200),
                  width: isExpanded ? 1.8 : 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isExpanded
                        ? const Color(0xFF00796B).withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.03),
                    blurRadius: isExpanded ? 10 : 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Clickable Patient Card Header (Dropdown Trigger)
                  InkWell(
                    onTap: () {
                      setState(() {
                        if (isExpanded) {
                          _expandedPatientIds.remove(pid);
                        } else {
                          _expandedPatientIds.add(pid);
                        }
                      });
                    },
                    borderRadius: BorderRadius.circular(18),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: const Color(0xFF00796B).withValues(alpha: 0.12),
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : 'P',
                              style: const TextStyle(
                                color: Color(0xFF00796B),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        name,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? Colors.white : Colors.black87,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (connectCode.isNotEmpty) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF00796B).withValues(alpha: 0.08),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          '#$connectCode',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF00796B),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  isExpanded ? 'Showing recent cognitive tasks' : 'Tap to view recent cognitive tasks',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: isExpanded ? const Color(0xFF00796B) : (isDark ? Colors.white54 : Colors.grey.shade600),
                                    fontWeight: isExpanded ? FontWeight.w600 : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Dropdown arrow indicator with rotation
                          AnimatedRotation(
                            duration: const Duration(milliseconds: 200),
                            turns: isExpanded ? 0.5 : 0.0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: isExpanded
                                    ? const Color(0xFF00796B).withValues(alpha: 0.12)
                                    : (isDark ? Colors.white10 : Colors.grey.shade100),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 20,
                                color: isExpanded ? const Color(0xFF00796B) : Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2. Dropdown Content (Patient's Real-time Cognitive Sessions)
                  if (isExpanded) ...[
                    const Divider(height: 1, thickness: 1),
                    Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(pid)
                            .collection('game_sessions')
                            .orderBy('timestamp', descending: true)
                            .limit(6)
                            .snapshots(),
                        builder: (context, sessionSnap) {
                          if (sessionSnap.connectionState == ConnectionState.waiting) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Color(0xFF00796B)),
                                ),
                              ),
                            );
                          }

                          final docs = sessionSnap.data?.docs ?? [];

                          if (docs.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 8.0),
                              child: Column(
                                children: [
                                  Icon(Icons.history_toggle_off_rounded, size: 36, color: isDark ? Colors.white38 : Colors.grey.shade400),
                                  const SizedBox(height: 8),
                                  Text(
                                    'No Sessions Recorded Yet',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'When $name completes brain exercises, their tasks and scores will appear here.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.grey.shade600),
                                  ),
                                ],
                              ),
                            );
                          }

                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: docs.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final doc = docs[index];
                              final data = doc.data() as Map<String, dynamic>;
                              final gameId = data['gameId'] ?? 'game';
                              final accuracy = (data['accuracyPercentage'] as num?)?.toInt() ?? 0;
                              final level = (data['difficultyLevel'] as num?)?.toInt() ?? 1;
                              final durationSec = (data['completionTimeSeconds'] as num?)?.toInt() ?? 0;
                              final dateStr = _formatSessionTimestamp(data['timestamp']);

                              IconData gameIcon;
                              String gameTitle;
                              if (gameId == 'memory_match') {
                                gameIcon = Icons.psychology_rounded;
                                gameTitle = 'Memory Match';
                              } else if (gameId == 'focus_finder') {
                                gameIcon = Icons.center_focus_strong_rounded;
                                gameTitle = 'Focus Finder';
                              } else if (gameId == 'pattern_path') {
                                gameIcon = Icons.extension_rounded;
                                gameTitle = 'Pattern Path';
                              } else if (gameId == 'memory_recall') {
                                gameIcon = Icons.history_edu_rounded;
                                gameTitle = 'Memory Recall';
                              } else {
                                gameIcon = Icons.sports_esports_rounded;
                                gameTitle = (data['gameCategory'] ?? 'Cognitive Task').toString();
                              }

                              Color accColor;
                              if (accuracy >= 80) {
                                accColor = const Color(0xFF00796B);
                              } else if (accuracy >= 50) {
                                accColor = Colors.orange.shade800;
                              } else {
                                accColor = Colors.red.shade700;
                              }

                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1E2829) : const Color(0xFFF9FBFA),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF00796B).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(gameIcon, color: const Color(0xFF00796B), size: 20),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  gameTitle,
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13.5,
                                                    color: isDark ? Colors.white : Colors.black87,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: accColor.withValues(alpha: 0.12),
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  '$accuracy% Acc',
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: accColor,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Text(
                                                'Level $level',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: isDark ? Colors.white70 : Colors.grey.shade700,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text('•', style: TextStyle(color: Colors.grey.shade400, fontSize: 10)),
                                              const SizedBox(width: 6),
                                              Text(
                                                '${durationSec}s',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: isDark ? Colors.white60 : Colors.grey.shade600,
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                dateStr,
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  color: isDark ? Colors.white38 : Colors.grey.shade500,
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
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCaregiverStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    String? badge,
    VoidCallback? onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(isDark ? 0.35 : 0.18), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(isDark ? 0.14 : 0.06),
              blurRadius: 12,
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
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                if (badge != null)
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.09),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: isDark ? Colors.white : Colors.black87,
                letterSpacing: -0.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.white70 : Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _showLinkedPatientsSheet(List<String> patients) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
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
              const SizedBox(height: 16),

              // Title Header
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
                        child: const Icon(Icons.people_alt_rounded, color: Color(0xFF00796B), size: 20),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Linked Patients (${patients.length})',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 16),

              // Content: If Empty or List
              if (patients.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00796B).withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person_off_rounded,
                          size: 48,
                          color: Color(0xFF00796B),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'No Linked Patients',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You have not linked any patients yet.\nAsk your patient for their 6-character Connect Code to link accounts.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.4),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _showAddPatientDialog();
                        },
                        icon: const Icon(Icons.add_link_rounded, size: 18),
                        label: const Text('Connect Patient Now', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00796B),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: patients.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final patientId = patients[index];
                      return FutureBuilder<DocumentSnapshot>(
                        future: FirebaseFirestore.instance.collection('users').doc(patientId).get(),
                        builder: (context, snap) {
                          if (!snap.hasData) {
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF00796B)),
                                ),
                              ),
                            );
                          }

                          final data = snap.data?.data() as Map<String, dynamic>?;
                          final name = data?['name'] ?? 'Patient ${index + 1}';
                          final code = data?['shareCode'] ?? 'N/A';
                          final age = data?['age'] ?? '';
                          final gender = data?['gender'] ?? '';

                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: const Color(0xFF00796B).withOpacity(0.18)),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00796B).withOpacity(0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 26,
                                  backgroundColor: const Color(0xFF00796B),
                                  child: Text(
                                    name.isNotEmpty ? name[0].toUpperCase() : 'P',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              name,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.green.shade50,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              'Active 🟢',
                                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green.shade800),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Code: $code${age.isNotEmpty ? " • $age yrs" : ""}${gender.isNotEmpty ? " • $gender" : ""}',
                                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    setState(() => _currentIndex = 1);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF00796B),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    elevation: 0,
                                  ),
                                  child: const Text('View', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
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
      },
    );
  }

  String _formatTimestamp(dynamic ts) {
    final dt = _parseDateTime(ts);
    if (dt == null) return 'Just now';
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  void _showSentRequestsSheet() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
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
                    color: Colors.grey.shade300,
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
                        child: const Icon(Icons.pending_actions_rounded, color: Color(0xFF00796B), size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Sent Link Requests',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 16),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('link_requests')
                      .where('caregiverId', isEqualTo: uid)
                      .snapshots(),
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Color(0xFF00796B)));
                    }

                    final docs = snap.data?.docs ?? [];
                    if (docs.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.mail_outline_rounded, size: 42, color: Colors.grey.shade400),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No Requests Sent Yet',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'When you send a connection request to a patient using their Connect Code, it will appear here with its real-time status.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.4),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.pop(ctx);
                                _showAddPatientDialog();
                              },
                              icon: const Icon(Icons.person_add_alt_1_rounded, size: 16),
                              label: const Text('Send Connection Request'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF00796B),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final sortedDocs = List<QueryDocumentSnapshot>.from(docs);
                    sortedDocs.sort((a, b) {
                      final aTime = _parseDateTime((a.data() as Map<String, dynamic>)['timestamp']);
                      final bTime = _parseDateTime((b.data() as Map<String, dynamic>)['timestamp']);
                      if (aTime == null && bTime == null) return 0;
                      if (aTime == null) return 1;
                      if (bTime == null) return -1;
                      return bTime.compareTo(aTime);
                    });

                    return ListView.separated(
                      itemCount: sortedDocs.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final doc = sortedDocs[index];
                        final data = doc.data() as Map<String, dynamic>;
                        final status = (data['status'] ?? 'pending').toString().toLowerCase();
                        final patientId = data['patientId']?.toString() ?? '';
                        final fallbackName = data['patientName'] ?? 'Patient';
                        final code = data['shareCode'] ?? 'N/A';
                        final dateStr = _formatTimestamp(data['timestamp']);

                        Color badgeBg;
                        Color badgeFg;
                        String statusLabel;
                        IconData statusIcon;

                        if (status == 'accepted') {
                          badgeBg = Colors.teal.shade50;
                          badgeFg = const Color(0xFF004D40);
                          statusLabel = 'Accepted ✅';
                          statusIcon = Icons.check_circle_rounded;
                        } else if (status == 'rejected') {
                          badgeBg = Colors.red.shade50;
                          badgeFg = Colors.red.shade800;
                          statusLabel = 'Declined ❌';
                          statusIcon = Icons.cancel_rounded;
                        } else {
                          badgeBg = const Color(0xFF00796B).withOpacity(0.1);
                          badgeFg = const Color(0xFF004D40);
                          statusLabel = 'Pending ⏳';
                          statusIcon = Icons.hourglass_top_rounded;
                        }

                        return FutureBuilder<DocumentSnapshot>(
                          future: patientId.isNotEmpty
                              ? FirebaseFirestore.instance.collection('users').doc(patientId).get()
                              : null,
                          builder: (context, patientSnap) {
                            final pData = patientSnap.data?.data() as Map<String, dynamic>?;
                            final patientName = pData?['name'] ?? fallbackName;
                            final age = pData?['age']?.toString() ?? '';
                            final gender = pData?['gender']?.toString() ?? '';
                            final language = pData?['language']?.toString() ?? '';

                            return Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFF00796B).withOpacity(0.18)),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF00796B).withOpacity(0.04),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 24,
                                    backgroundColor: const Color(0xFF00796B),
                                    child: Text(
                                      patientName.isNotEmpty ? patientName[0].toUpperCase() : 'P',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                patientName,
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                              decoration: BoxDecoration(
                                                color: badgeBg,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(statusIcon, size: 12, color: badgeFg),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    statusLabel,
                                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: badgeFg),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF00796B).withOpacity(0.09),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                'Code: $code',
                                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF00796B)),
                                              ),
                                            ),
                                            if (age.isNotEmpty)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade100,
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  '$age yrs',
                                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                                                ),
                                              ),
                                            if (gender.isNotEmpty)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade100,
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  gender,
                                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                                                ),
                                              ),
                                            if (language.isNotEmpty)
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade100,
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  language,
                                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade700, fontWeight: FontWeight.w600),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          'Sent $dateStr',
                                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (status == 'pending') ...[
                                    const SizedBox(width: 4),
                                    IconButton(
                                      icon: const Icon(Icons.close_rounded, size: 18, color: Colors.grey),
                                      tooltip: 'Cancel Request',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () async {
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (c) => AlertDialog(
                                            title: const Text('Cancel Request?'),
                                            content: Text('Do you want to cancel the connection request sent to $patientName?'),
                                            actions: [
                                              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('No')),
                                              ElevatedButton(
                                                onPressed: () => Navigator.pop(c, true),
                                                style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
                                                child: const Text('Cancel Request'),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          await FirebaseFirestore.instance.collection('link_requests').doc(doc.id).delete();
                                        }
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openSettingsSheet() {
    final user = FirebaseAuth.instance.currentUser;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final provider = context.read<AppProvider>();
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final sheetBg = isDark ? const Color(0xFF1E1E1E) : Colors.white;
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
                            'Caregiver Settings',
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
                                      : 'C',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      provider.userName ?? 'Caregiver User',
                                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: primaryTextColor),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      user?.email ?? 'Logged in caregiver',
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

                        const SizedBox(height: 16),

                        // Flat Settings List with Clean Dividers
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: provider.isDarkMode,
                          activeColor: const Color(0xFF00796B),
                          secondary: Icon(
                            provider.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                            color: provider.isDarkMode ? Colors.amber.shade400 : const Color(0xFF00796B),
                            size: 22,
                          ),
                          title: Text('Dark Mode', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: primaryTextColor)),
                          subtitle: Text(provider.isDarkMode ? 'Dark theme enabled' : 'Light theme enabled', style: TextStyle(fontSize: 12.5, color: secondaryTextColor)),
                          onChanged: (val) {
                            provider.setDarkMode(val);
                            setSheetState(() {});
                            setState(() {});
                          },
                        ),
                        Divider(height: 1, color: borderColor),

                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: provider.dailySummaries,
                          activeColor: const Color(0xFF00796B),
                          secondary: const Icon(Icons.summarize_outlined, color: Color(0xFF00796B), size: 22),
                          title: Text('Daily Summaries', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: primaryTextColor)),
                          subtitle: Text('Receive end-of-day cognitive reports', style: TextStyle(fontSize: 12.5, color: secondaryTextColor)),
                          onChanged: (val) {
                            provider.setDailySummaries(val);
                            setSheetState(() {});
                          },
                        ),
                        Divider(height: 1, color: borderColor),

                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: provider.criticalAlerts,
                          activeColor: const Color(0xFF00796B),
                          secondary: const Icon(Icons.notifications_active_outlined, color: Color(0xFF00796B), size: 22),
                          title: Text('Critical Alerts', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: primaryTextColor)),
                          subtitle: Text('Notify immediately on significant accuracy drops', style: TextStyle(fontSize: 12.5, color: secondaryTextColor)),
                          onChanged: (val) {
                            provider.setCriticalAlerts(val);
                            setSheetState(() {});
                          },
                        ),
                        Divider(height: 1, color: borderColor),

                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: provider.inactivityReminders,
                          activeColor: const Color(0xFF00796B),
                          secondary: const Icon(Icons.alarm_on_rounded, color: Color(0xFF00796B), size: 22),
                          title: Text('Inactivity Reminders', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: primaryTextColor)),
                          subtitle: Text('Alert when patient misses daily exercises', style: TextStyle(fontSize: 12.5, color: secondaryTextColor)),
                          onChanged: (val) {
                            provider.setInactivityReminders(val);
                            setSheetState(() {});
                          },
                        ),
                        Divider(height: 1, color: borderColor),

                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.info_outline_rounded, color: Color(0xFF00796B), size: 22),
                          title: Text('About NeuroVerse', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: primaryTextColor)),
                          subtitle: Text('Mission, clinical capabilities & Q-learning model', style: TextStyle(fontSize: 12.5, color: secondaryTextColor)),
                          trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
                          onTap: () {
                            Navigator.pop(ctx);
                            showAboutNeuroVerseDialog(context);
                          },
                        ),
                        Divider(height: 1, color: borderColor),

                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.verified_outlined, color: primaryTextColor, size: 22),
                          title: Text('Version', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: primaryTextColor)),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00796B).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('Prototype', style: TextStyle(fontSize: 12, color: Color(0xFF00796B), fontWeight: FontWeight.bold)),
                          ),
                        ),
                        Divider(height: 1, color: borderColor),

                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.logout_rounded, color: Colors.red, size: 22),
                          title: const Text('Logout', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.red)),
                          trailing: const Icon(Icons.chevron_right, size: 20, color: Colors.red),
                          onTap: () async {
                            final hive = context.read<HiveService>();
                            final nav = Navigator.of(context);
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (c) => AlertDialog(
                                title: const Text('Logout?'),
                                content: const Text('Are you sure you want to log out of your Caregiver account?'),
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
                            if (confirm == true) {
                              nav.pop();
                              try {
                                await GoogleSignIn().signOut();
                              } catch (_) {}
                              await FirebaseAuth.instance.signOut();
                              await hive.saveUserProfile({});
                              nav.pushAndRemoveUntil(
                                MaterialPageRoute(builder: (context) => const AuthScreen()),
                                (route) => false,
                              );
                            }
                          },
                        ),
                        Divider(height: 1, color: borderColor),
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



  // 2. PATIENTS TAB (Live Telemetry & Detail View)
  Widget _buildPatientsTab() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!.data() as Map<String, dynamic>?;
        final patients = List<String>.from(data?['linkedPatients'] ?? []);
        
        if (patients.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline, size: 54, color: isDark ? Colors.white38 : Colors.grey),
                const SizedBox(height: 12),
                Text("No patients connected yet.", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : Colors.black87)),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: _showAddPatientDialog,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Connect Patient'),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00796B), foregroundColor: Colors.white),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: patients.length,
          itemBuilder: (context, index) {
            final patientId = patients[index];
            return FutureBuilder<DocumentSnapshot>(
              future: FirebaseFirestore.instance.collection('users').doc(patientId).get(),
              builder: (context, pSnap) {
                if (!pSnap.hasData) {
                  return Card(
                    color: theme.cardColor,
                    child: const ListTile(title: Text('Loading patient details...')),
                  );
                }
                final pData = pSnap.data!.data() as Map<String, dynamic>?;
                final pName = pData?['name'] ?? 'Unknown Patient';
                final pAge = pData?['age']?.toString() ?? '';
                final pCode = pData?['shareCode'] ?? (patientId.length >= 6 ? patientId.substring(0, 6).toUpperCase() : patientId.toUpperCase());
                
                return Card(
                  elevation: 2,
                  color: theme.cardColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  margin: const EdgeInsets.only(bottom: 14),
                  child: ExpansionTile(
                    shape: const Border(),
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFF00796B),
                      child: Text(
                        pName.isNotEmpty ? pName[0].toUpperCase() : 'P',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                    title: Text(pName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isDark ? Colors.white : Colors.black87)),
                    subtitle: Text(
                      'Code: $pCode${pAge.isNotEmpty ? '  •  $pAge yrs' : ''}',
                      style: TextStyle(fontSize: 12, color: isDark ? Colors.white60 : Colors.grey.shade600),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Live Performance Analytics",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isDark ? Colors.white70 : Colors.black87),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(6)),
                              child: Text('Live Data', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
                            ),
                          ],
                        ),
                      ),
                      // Real Live Telemetry Stream from Firestore
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(patientId)
                            .collection('game_sessions')
                            .orderBy('timestamp', descending: true)
                            .limit(10)
                            .snapshots(),
                        builder: (context, sSnap) {
                          if (sSnap.connectionState == ConnectionState.waiting) {
                            return const Padding(
                              padding: EdgeInsets.all(16),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                          final docs = sSnap.data?.docs ?? [];
                          if (docs.isEmpty) {
                            return Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text(
                                "No game sessions recorded for this patient yet.",
                                style: TextStyle(fontSize: 13, color: isDark ? Colors.white54 : Colors.grey),
                              ),
                            );
                          }

                          // Real statistical computations from actual sessions
                          double totalAcc = 0;
                          int maxLevel = 1;
                          for (var d in docs) {
                            final m = d.data() as Map<String, dynamic>;
                            totalAcc += (m['accuracyPercentage'] ?? 0);
                            final lvl = (m['difficultyLevel'] ?? 1) as int;
                            if (lvl > maxLevel) maxLevel = lvl;
                          }
                          final avgAcc = (totalAcc / docs.length).round();

                          // Performance Trend based on real consecutive data
                          String trendText = 'Stable';
                          IconData trendIcon = Icons.trending_flat_rounded;
                          Color trendColor = Colors.teal;
                          if (docs.length >= 2) {
                            final latest = (docs[0].data() as Map<String, dynamic>)['accuracyPercentage'] ?? 0;
                            final previous = (docs[1].data() as Map<String, dynamic>)['accuracyPercentage'] ?? 0;
                            if (latest > previous) {
                              trendText = 'Improving (+${latest - previous}%)';
                              trendIcon = Icons.trending_up_rounded;
                              trendColor = Colors.green;
                            } else if (latest < previous) {
                              trendText = 'Attention Needed (-${previous - latest}%)';
                              trendIcon = Icons.trending_down_rounded;
                              trendColor = Colors.orange.shade800;
                            }
                          }

                          // Relative time for last session
                          String lastPlayed = 'Recently';
                          final firstTime = (docs[0].data() as Map<String, dynamic>)['timestamp'];
                          final firstDt = _parseDateTime(firstTime);
                          if (firstDt != null) {
                            final diff = DateTime.now().difference(firstDt);
                            if (diff.inMinutes < 60) {
                              lastPlayed = '${diff.inMinutes}m ago';
                            } else if (diff.inHours < 24) {
                              lastPlayed = '${diff.inHours}h ago';
                            } else {
                              lastPlayed = '${diff.inDays}d ago';
                            }
                          }

                          return Column(
                            children: [
                              ListTile(
                                leading: Icon(trendIcon, color: trendColor),
                                title: Text('Trend Direction', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87)),
                                subtitle: Text(trendText, style: TextStyle(fontSize: 12, color: trendColor, fontWeight: FontWeight.bold)),
                              ),
                              ListTile(
                                leading: const Icon(Icons.bar_chart_rounded, color: Colors.blue),
                                title: Text('Overall Accuracy', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87)),
                                subtitle: Text('$avgAcc% across last ${docs.length} exercises (Max Level: $maxLevel)', style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.grey.shade700)),
                              ),
                              ListTile(
                                leading: const Icon(Icons.calendar_today_rounded, color: Color(0xFF00796B)),
                                title: Text('Last Activity', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87)),
                                subtitle: Text('$lastPlayed (${docs.length} total sessions recorded)', style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.grey.shade700)),
                              ),
                              const SizedBox(height: 8),
                            ],
                          );
                        },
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

  // 3. ALERTS TAB (Live Smart Alerts for all patients)
  Widget _buildAlertsTab() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final data = snapshot.data!.data() as Map<String, dynamic>?;
        final patients = List<String>.from(data?['linkedPatients'] ?? []);
        
        if (patients.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.notifications_none_rounded, size: 54, color: isDark ? Colors.white38 : Colors.grey),
                const SizedBox(height: 12),
                Text("No linked patients for alert monitoring.", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : Colors.black87)),
              ],
            ),
          );
        }

        return FutureBuilder<List<SmartAlert>>(
          future: _fetchAllPatientAlerts(patients),
          builder: (context, aSnap) {
            if (aSnap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            final alerts = aSnap.data ?? [];
            
            if (alerts.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_outline_rounded, size: 54, color: Colors.green),
                    const SizedBox(height: 12),
                    Text("All patients are performing stably! No active alerts.", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : Colors.black87)),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: alerts.length,
              itemBuilder: (context, index) {
                final alert = alerts[index];
                Color badgeColor = alert.severity == 'critical' ? Colors.red : 
                                   (alert.severity == 'warning' ? Colors.orange : const Color(0xFF00796B));
                IconData alertIcon = alert.severity == 'critical' ? Icons.warning_rounded : 
                                     (alert.severity == 'warning' ? Icons.info_outline_rounded : Icons.notifications_active_rounded);
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  elevation: 2,
                  color: isDark ? const Color(0xFF262626) : Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: badgeColor.withOpacity(0.3)),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: badgeColor.withOpacity(0.12),
                          child: Icon(alertIcon, color: badgeColor),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(alert.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isDark ? Colors.white : Colors.black87)),
                              const SizedBox(height: 6),
                              Text(alert.message, style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.grey.shade700)),
                              const SizedBox(height: 10),
                              Text(
                                '${alert.timestamp.day}/${alert.timestamp.month}/${alert.timestamp.year}',
                                style: TextStyle(fontSize: 11, color: isDark ? Colors.white38 : Colors.grey),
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

  Future<List<SmartAlert>> _fetchAllPatientAlerts(List<String> patients) async {
    List<SmartAlert> all = [];
    for (final p in patients) {
      final pAlerts = await _alertsService.generateAlertsForPatient(p);
      all.addAll(pAlerts);
    }
    all.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return all;
  }

  // 4. PROFILE TAB
  Widget _buildProfileTab() {
    final user = FirebaseAuth.instance.currentUser;
    final appProvider = context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = appProvider.userName ?? 'Caregiver';
    final age = appProvider.userAge ?? 'Not set';
    final gender = appProvider.userGender ?? 'Not set';

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Top Bar
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Profile',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
            ),
            TextButton.icon(
              onPressed: _openCaregiverEditProfileSheet,
              icon: const Icon(Icons.edit, size: 18, color: Color(0xFF00796B)),
              label: const Text('Edit', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF00796B))),
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFF00796B).withOpacity(0.12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Hero Avatar & Identification Card (Horizontal Rectangle Card)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF1E2D2F), const Color(0xFF1E1E1E)]
                  : [Colors.teal.shade50, Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? const Color(0xFF00796B).withOpacity(0.3) : Colors.teal.shade100),
            boxShadow: [
              BoxShadow(
                color: Colors.teal.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: const Color(0xFF00796B),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'C',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      user?.email ?? 'No email',
                      style: TextStyle(fontSize: 13, color: isDark ? Colors.white70 : Colors.grey.shade600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00796B).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.volunteer_activism_rounded, size: 14, color: Color(0xFF00796B)),
                          SizedBox(width: 5),
                          Text(
                            'Primary Caregiver',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF00796B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Aesthetic Personal Details Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
            boxShadow: [
              BoxShadow(color: Colors.grey.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Personal Details',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
              ),
              const SizedBox(height: 16),
              _buildCaregiverDetailRow(
                icon: Icons.email_outlined,
                iconColor: Colors.indigo,
                label: 'Email',
                value: user?.email ?? 'Not set',
              ),
              const Divider(height: 24),
              _buildCaregiverDetailRow(
                icon: Icons.cake_outlined,
                iconColor: Colors.pink,
                label: 'Age',
                value: age.isNotEmpty && age != 'Not set' ? '$age years' : 'Not set',
              ),
              const Divider(height: 24),
              _buildCaregiverDetailRow(
                icon: Icons.people_outline,
                iconColor: Colors.blue,
                label: 'Gender',
                value: gender,
              ),
              const Divider(height: 24),
              _buildCaregiverDetailRow(
                icon: Icons.shield_outlined,
                iconColor: const Color(0xFF00796B),
                label: 'Role',
                value: 'Verified Caregiver',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Settings & Management Options
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
            boxShadow: [
              BoxShadow(color: Colors.grey.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3)),
            ],
          ),
          child: Column(
            children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.person_add_alt_1_rounded, color: Colors.blue, size: 20),
                ),
                title: Text('Add Patient', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isDark ? Colors.white : Colors.black87)),
                subtitle: Text('Link patient using Connect Code', style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.grey.shade600)),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: _showAddPatientDialog,
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(10)),
                  child: Icon(Icons.settings_outlined, color: Colors.amber.shade900, size: 20),
                ),
                title: Text('Settings & Preferences', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isDark ? Colors.white : Colors.black87)),
                subtitle: Text('Dark mode, notifications & sync', style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.grey.shade600)),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                onTap: _openSettingsSheet,
              ),
              const Divider(height: 1),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.logout_rounded, color: Colors.red, size: 20),
                ),
                title: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.red)),
                trailing: const Icon(Icons.chevron_right, color: Colors.red),
                onTap: () async {
                  final hive = context.read<HiveService>();
                  final nav = Navigator.of(context);
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Logout?'),
                      content: const Text('Are you sure you want to log out of your Caregiver account?'),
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
                  if (confirm == true) {
                    try {
                      await GoogleSignIn().signOut();
                    } catch (_) {}
                    await FirebaseAuth.instance.signOut();
                    await hive.saveUserProfile({});
                    nav.pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const AuthScreen()),
                      (route) => false,
                    );
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildCaregiverDetailRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 14),
        Text(label, style: TextStyle(fontSize: 14, color: isDark ? Colors.white70 : Colors.grey.shade600, fontWeight: FontWeight.w500)),
        const Spacer(),
        Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
      ],
    );
  }

  void _openCaregiverEditProfileSheet() {
    final provider = context.read<AppProvider>();
    final nameController = TextEditingController(text: provider.userName ?? '');
    final ageController = TextEditingController(text: provider.userAge ?? '');
    final rawGender = provider.userGender?.trim() ?? 'Female';
    String selectedGender = 'Female';
    if (rawGender.toLowerCase() == 'male') {
      selectedGender = 'Male';
    } else if (rawGender.toLowerCase() == 'other') {
      selectedGender = 'Other';
    } else {
      selectedGender = 'Female';
    }
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return Container(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 44,
                          height: 5,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white24 : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Edit Caregiver Profile',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, color: isDark ? Colors.white70 : Colors.grey),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text('Full Name', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: isDark ? Colors.white70 : Colors.black54)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(
                          hintText: 'Enter full name',
                          prefixIcon: const Icon(Icons.person_outline),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Please enter your name' : null,
                      ),
                      const SizedBox(height: 16),
                      const Text('Age', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black54)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: ageController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: 'Enter age',
                          prefixIcon: const Icon(Icons.cake_outlined),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Please enter age' : null,
                      ),
                      const SizedBox(height: 16),
                      const Text('Gender', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black54)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: ['Male', 'Female', 'Other'].contains(selectedGender) ? selectedGender : 'Female',
                        items: ['Male', 'Female', 'Other'].map((String v) {
                          return DropdownMenuItem<String>(
                            value: v,
                            child: Text(v),
                          );
                        }).toList(),
                        onChanged: (newVal) {
                          if (newVal != null) {
                            setModalState(() => selectedGender = newVal);
                          }
                        },
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.people_outline),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              final updatedName = nameController.text.trim();
                              final updatedAge = ageController.text.trim();

                              provider.setUserProfile(
                                updatedName,
                                updatedAge,
                                selectedGender,
                                provider.userLanguage ?? 'English',
                              );

                              final hive = ctx.read<HiveService>();
                              await hive.saveUserProfile({
                                'name': updatedName,
                                'age': updatedAge,
                                'gender': selectedGender,
                                'language': provider.userLanguage ?? 'English',
                                'role': 'caregiver',
                              });

                              final uid = FirebaseAuth.instance.currentUser?.uid;
                              if (uid != null) {
                                FirebaseFirestore.instance.collection('users').doc(uid).set({
                                  'name': updatedName,
                                  'age': updatedAge,
                                  'gender': selectedGender,
                                }, SetOptions(merge: true));
                              }

                              if (ctx.mounted) {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Caregiver profile updated! ✨'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal.shade700,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Save Changes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showAddPatientDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => const _AnimatedLinkPatientDialog(),
    );
  }

  void _triggerForceSync() {
    _syncController.repeat();
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _CaregiverSyncDialog(),
    ).then((result) {
      if (mounted) {
        _syncController.stop();
        _syncController.reset();
        setState(() {});
      }
    });
  }

  void _showAlreadySyncedDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        // Auto-close after 2.3 seconds
        Future.delayed(const Duration(milliseconds: 2300), () {
          if (dialogCtx.mounted && Navigator.canPop(dialogCtx)) {
            Navigator.pop(dialogCtx);
          }
        });

        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00796B).withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.cloud_done_rounded,
                          color: Color(0xFF00796B),
                          size: 40,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Data Already Synced',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Everything is up to date ☁️',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? Colors.white60 : Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: InkWell(
                  onTap: () {
                    if (dialogCtx.mounted && Navigator.canPop(dialogCtx)) {
                      Navigator.pop(dialogCtx);
                    }
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: isDark ? Colors.white70 : Colors.grey.shade700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AnimatedLinkPatientDialog extends StatefulWidget {
  const _AnimatedLinkPatientDialog();

  @override
  State<_AnimatedLinkPatientDialog> createState() => _AnimatedLinkPatientDialogState();
}

class _AnimatedLinkPatientDialogState extends State<_AnimatedLinkPatientDialog> {
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = false;
  bool _isSuccess = false;
  String? _errorMessage;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _handleSendRequest() async {
    final code = _codeController.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() => _errorMessage = 'Please enter the 6-character code');
      return;
    }
    if (code.length < 6) {
      setState(() => _errorMessage = 'Connect Code must be 6 characters');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final caregiverName = context.read<AppProvider>().userName ?? 'Your Caregiver';
      await context.read<FirebaseLinkService>().sendLinkRequest(code, caregiverName);

      if (mounted) {
        setState(() {
          _isLoading = false;
          _isSuccess = true;
        });

        // Show tick and success message smoothly, then auto-close
        await Future.delayed(const Duration(milliseconds: 1600));
        if (mounted) {
          Navigator.of(context).pop();
        }
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          if (e.code == 'permission-denied') {
            _errorMessage = 'Permission Denied: Please allow "link_requests" in Firebase Console rules.';
          } else {
            _errorMessage = 'Firebase Error: ${e.message ?? e.code}';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.18, 0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                  child: child,
                ),
              );
            },
            child: _isSuccess ? _buildSuccessView() : _buildFormView(),
          ),
        ),
      ),
    );
  }

  Widget _buildFormView() {
    return Column(
      key: const ValueKey('form_view'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF00796B).withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF00796B), size: 24),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Connect Patient',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.grey, size: 20),
              onPressed: () => Navigator.of(context).pop(),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'Enter the 6-character Connect Code from the patient\'s profile tab:',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.4),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _codeController,
          textCapitalization: TextCapitalization.characters,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 6,
            color: Color(0xFF00796B),
          ),
          decoration: InputDecoration(
            hintText: 'e.g. A1B2C3',
            hintStyle: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.normal,
              letterSpacing: 1,
              color: Colors.grey.shade400,
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFF00796B), width: 2),
            ),
          ),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 12),
          Builder(
            builder: (context) {
              final isAlreadySent = _errorMessage!.toLowerCase().contains('already sent') ||
                  _errorMessage!.toLowerCase().contains('already linked');
              final bgColor = isAlreadySent ? Colors.amber.shade50 : Colors.red.shade50;
              final borderColor = isAlreadySent ? Colors.amber.shade300 : Colors.red.shade200;
              final iconColor = isAlreadySent ? Colors.amber.shade900 : Colors.red;
              final textColor = isAlreadySent ? Colors.amber.shade900 : Colors.red.shade800;

              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      isAlreadySent ? Icons.schedule_send_rounded : Icons.error_outline_rounded,
                      color: iconColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(fontSize: 12, color: textColor, fontWeight: FontWeight.w600, height: 1.3),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: const Text('Cancel', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleSendRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00796B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 2,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.send_rounded, size: 16),
                          SizedBox(width: 6),
                          Text('Send Request', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSuccessView() {
    return Column(
      key: const ValueKey('success_view'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 12),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.2, end: 1.0),
          duration: const Duration(milliseconds: 650),
          curve: Curves.elasticOut,
          builder: (context, scale, child) {
            return Transform.scale(
              scale: scale,
              child: child,
            );
          },
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green.shade400, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withOpacity(0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 50,
              color: Colors.green,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Request Sent! 🤝',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Connection request sent to patient.\nThey can accept it from their notification drawer to complete linking.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}

class _CaregiverSyncDialog extends StatefulWidget {
  const _CaregiverSyncDialog();

  @override
  State<_CaregiverSyncDialog> createState() => _CaregiverSyncDialogState();
}

class _CaregiverSyncDialogState extends State<_CaregiverSyncDialog> with SingleTickerProviderStateMixin {
  late AnimationController _spinController;
  bool _isDone = false;
  String _title = "Syncing with Cloud...";
  String _subtitle = "Refreshing caregiver telemetry & patient data";

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _startSync();
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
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
          _subtitle = "Caregiver data is updated and saved securely.";
        });
        await Future.delayed(const Duration(milliseconds: 1400));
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: _isDone
                  ? Container(
                      key: const ValueKey('done'),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 56),
                    )
                  : Stack(
                      key: const ValueKey('syncing'),
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 80,
                          height: 80,
                          child: CircularProgressIndicator(
                            strokeWidth: 4,
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00796B)),
                            backgroundColor: const Color(0xFF00796B).withValues(alpha: 0.15),
                          ),
                        ),
                        RotationTransition(
                          turns: _spinController,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00796B).withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.sync_rounded,
                              color: Color(0xFF00796B),
                              size: 32,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 20),
            Text(
              _title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white60 : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
