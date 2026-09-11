import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/app_provider.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/phc_repository.dart';
import '../../models/phc_patient_model.dart';
import '../../models/phc_asha_model.dart';
import '../../models/phc_doctor_model.dart';
import 'asha_skip_bottom_sheet.dart';
import 'asha_register_patient_dialog.dart';
import 'asha_screening_dialog.dart';
import 'asha_sync_screen.dart';
import 'asha_patients_tab.dart';
import 'asha_insights_tab.dart';
import 'asha_profile_tab.dart';
import '../../../../core/localization/app_translations.dart';

class AshaDashboardScreen extends StatefulWidget {
  const AshaDashboardScreen({super.key});

  @override
  State<AshaDashboardScreen> createState() => _AshaDashboardScreenState();
}

class _AshaDashboardScreenState extends State<AshaDashboardScreen> {
  int _currentIndex = 0;
  String _selectedVillage = 'All Villages';
  String _searchQuery = '';
  String _filter = 'all'; // 'all', 'due', 'high_risk', 'screened'

  @override
  Widget build(BuildContext context) {
    context.watch<AppProvider>();
    return ListenableBuilder(
      listenable: PhcRepository(),
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.backgroundLight,
          appBar: _buildTopAppBar(),
          body: _buildCurrentTab(),
          bottomNavigationBar: _buildBottomNav(),
          floatingActionButton: _currentIndex == 0 ? _buildFab() : null,
        );
      },
    );
  }

  // -------------------------------------------------------------
  // TOP APP BAR
  // -------------------------------------------------------------
  PreferredSizeWidget _buildTopAppBar() {
    final repo = PhcRepository();
    final pendingCount = repo.pendingSyncCount;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: 16,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              'assets/images/app_icon.jpg',
              width: 32,
              height: 32,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF00796B),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.psychology_rounded, size: 20, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'NeuroVerse',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.5,
                  letterSpacing: 0.2,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                maxLines: 1,
              ),
              Text(
                'Care Together. Grow Together.',
                style: TextStyle(
                  fontSize: 9.6,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white60 : Colors.grey.shade600,
                  letterSpacing: -0.25,
                ),
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
              ),
            ],
          ),
        ],
      ),
      backgroundColor: Colors.white,
      elevation: 0,
      foregroundColor: isDark ? Colors.white : Colors.black87,
      actions: [
        // Sync Button with Pending Badge
        IconButton(
          tooltip: 'PHC Cloud Sync',
          icon: Badge(
            isLabelVisible: pendingCount > 0,
            label: Text('$pendingCount'),
            backgroundColor: AppColors.warning,
            child: const Icon(Icons.sync_rounded, color: AppColors.primary),
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AshaSyncScreen()),
            );
          },
        ),
        // Settings / Switcher
        IconButton(
          tooltip: 'Settings & Profile',
          icon: const Icon(Icons.settings_outlined, color: Colors.black87),
          onPressed: () => setState(() => _currentIndex = 3), // Switch to Profile tab
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildCurrentTab() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return const AshaPatientsTab();
      case 2:
        return const AshaInsightsTab();
      case 3:
      default:
        return const AshaProfileTab();
    }
  }

  // -------------------------------------------------------------
  // TAB 1: HOME TAB
  // -------------------------------------------------------------
  Widget _buildHomeTab() {
    final repo = PhcRepository();
    final asha = repo.currentAsha;
    final doctor = repo.doctor;
    final villages = repo.availableVillages;
    final villageOptions = ['All Villages', ...villages].toSet().toList();
    if (!villageOptions.contains(_selectedVillage)) {
      _selectedVillage = 'All Villages';
    }

    final scheduledVisits = repo.getScheduledVisits(_selectedVillage);
    final completedVisits = repo.getScheduledCompleted(_selectedVillage);

    final villagePatients = repo.getPatientsByVillage(_selectedVillage);
    final filtered = villagePatients.where((p) {
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final match = p.name.toLowerCase().contains(query) || p.houseNo.toLowerCase().contains(query);
        if (!match) return false;
      }
      if (_filter == 'due') return p.status == 'due';
      if (_filter == 'high_risk') return p.isCriticalDecline || p.riskLevel == 'severe_decline';
      if (_filter == 'screened') return p.status == 'visited_today';
      return true;
    }).toList();

    return RefreshIndicator(
      onRefresh: () async => setState(() {}),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 80),
        children: [
          // 0. Pending Approval Alert Banner (shown when awaiting Medical Officer verification)
          if (!asha.isApproved) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.amber.shade300),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.pending_actions_rounded, color: Colors.amber.shade900, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Awaiting Medical Officer Approval',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.amber.shade900),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade200,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'PENDING',
                                style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.amber.shade900),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Your registration request has been submitted to Medical Officer (${asha.facilityCode.isNotEmpty ? asha.facilityCode : "PHC Centre"}). Live roster sync will activate once approved.',
                          style: TextStyle(fontSize: 11, color: Colors.brown.shade800),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],

          // 1. Welcome Greeting & Doctor Scheduled Visits Card
          _buildWelcomeScheduledCard(asha, doctor, scheduledVisits, completedVisits),
          const SizedBox(height: 16),

          // 2. Aesthetic Village Dropdown Selector (Doctor/PHC Provided!)
          _buildAestheticVillageSelector(repo),
          const SizedBox(height: 16),

          // 3. Search & Filter Bar
          _buildSearchAndFilters(villagePatients),
          const SizedBox(height: 12),

          // 4. Compact Patient Cards List
          if (filtered.isEmpty)
            _buildEmptyState()
          else
            ...filtered.map((patient) => _buildCompactPatientCard(patient)),
        ],
      ),
    );
  }

  // Welcome Card with Doctor's Scheduled Visits
  Widget _buildWelcomeScheduledCard(PhcAshaModel asha, PhcDoctorModel doctor, int scheduled, int completed) {
    final now = DateTime.now();
    String greeting = 'Namaste';
    if (now.hour < 12) {
      greeting = 'Good Morning';
    } else if (now.hour < 17) {
      greeting = 'Good Afternoon';
    } else {
      greeting = 'Good Evening';
    }

    final progress = scheduled > 0 ? (completed / scheduled).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF00796B), Color(0xFF004D40)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: const Text('🩺', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$greeting, ${asha.name}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'ASHA Worker • Facility: ${asha.facilityCode}',
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.event_available_rounded, size: 16, color: Colors.amberAccent),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'SCHEDULED VISITS (DOCTOR SET)',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.amberAccent,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$completed / $scheduled Done',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${doctor.name} scheduled $scheduled elder visits today in $_selectedVillage.',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.amberAccent),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Aesthetic Village Selector Dropdown
  Widget _buildAestheticVillageSelector(PhcRepository repo) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.location_on, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.tr('asha_current_village').toUpperCase(),
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5),
                ),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: ['All Villages', ...repo.availableVillages].contains(_selectedVillage)
                        ? _selectedVillage
                        : 'All Villages',
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryLight,
                    ),
                    items: ['All Villages', ...repo.availableVillages].toSet().toList().map((v) {
                      return DropdownMenuItem(value: v, child: Text(v));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedVillage = val);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(List<PhcPatientModel> villagePatients) {
    final dueCount = villagePatients.where((p) => p.status == 'due').length;
    final screenedCount = villagePatients.where((p) => p.status == 'visited_today').length;
    final criticalCount = villagePatients.where((p) => p.isCriticalDecline || p.riskLevel == 'severe_decline').length;

    return Column(
      children: [
        TextField(
          onChanged: (v) => setState(() => _searchQuery = v),
          decoration: InputDecoration(
            hintText: context.tr('search_elder_hint'),
            prefixIcon: const Icon(Icons.search, size: 18),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('All (${villagePatients.length})', 'all'),
              const SizedBox(width: 8),
              _buildFilterChip('${context.tr("filter_due")} ($dueCount)', 'due'),
              const SizedBox(width: 8),
              _buildFilterChip('${context.tr("filter_critical")} ($criticalCount)', 'high_risk'),
              const SizedBox(width: 8),
              _buildFilterChip('${context.tr("filter_screened")} ($screenedCount)', 'screened'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filter == value;
    return GestureDetector(
      onTap: () => setState(() => _filter = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : Colors.black87,
          ),
        ),
      ),
    );
  }

  // Compact Patient Card ("card chhota kr dena")
  Widget _buildCompactPatientCard(PhcPatientModel p) {
    final isCritical = p.isCriticalDecline || p.riskLevel == 'severe_decline';
    final isVisited = p.status == 'visited_today';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isCritical
              ? Colors.red.shade300
              : (isVisited ? Colors.green.shade200 : Colors.grey.shade200),
          width: isCritical ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Name, Age, Status Badge
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                child: Text(
                  p.name[0],
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${p.name}, ${p.age}Y',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Text(
                      p.houseNo,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              _buildCompactStatusBadge(p),
            ],
          ),
          const SizedBox(height: 10),

          // Row 2: Bottom Actions (Skip on left, Play on right)
          Row(
            children: [
              // Left: Skip Button
              OutlinedButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => AshaSkipBottomSheet(patient: p),
                  );
                },
                icon: const Icon(Icons.fast_forward_rounded, size: 14),
                label: const Text('Skip', style: TextStyle(fontSize: 12)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.grey.shade700,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  side: BorderSide(color: Colors.grey.shade300),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(width: 10),

              // Right: Play Button
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => AshaScreeningDialog(patient: p),
                    );
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 18),
                  label: Text(
                    isVisited ? 'Dubara Khele' : 'Khel Shuru (3m)',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCompactStatusBadge(PhcPatientModel p) {
    if (p.isCriticalDecline || p.riskLevel == 'severe_decline') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text('🔴 High Risk', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.red)),
      );
    }
    if (p.status == 'visited_today') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text('🟢 Screened', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green.shade800)),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text('🟡 Due', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orange.shade800)),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24, horizontal: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.info_outline_rounded, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'No Patients Found',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: AppColors.textPrimaryLight),
                ),
                const SizedBox(height: 2),
                Text(
                  'No registered patients found matching this filter in $_selectedVillage. Tap "+ Add Elder" below to register.',
                  style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFab() {
    return FloatingActionButton.extended(
      onPressed: () {
        showDialog(
          context: context,
          builder: (_) => AshaRegisterPatientDialog(
            defaultVillage: _selectedVillage == 'All Villages' ? '' : _selectedVillage,
          ),
        );
      },
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      icon: const Icon(Icons.person_add_rounded, size: 20),
      label: Text(context.tr('add_elder_patient')),
    );
  }

  // -------------------------------------------------------------
  // BOTTOM NAVIGATION BAR (Home, Patients, Insights, Profile)
  // -------------------------------------------------------------
  Widget _buildBottomNav() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: context.tr('nav_home'),
                index: 0,
              ),
              _buildNavItem(
                icon: Icons.people_alt_outlined,
                activeIcon: Icons.people_alt_rounded,
                label: context.tr('tab_care_team'),
                index: 1,
              ),
              _buildNavItem(
                icon: Icons.insights_outlined,
                activeIcon: Icons.insights_rounded,
                label: context.tr('tab_insights'),
                index: 2,
              ),
              _buildNavItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: context.tr('nav_profile'),
                index: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
  }) {
    final isSelected = _currentIndex == index;

    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary.withValues(alpha: 0.14) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isSelected ? activeIcon : icon,
                color: isSelected ? AppColors.primary : Colors.grey.shade600,
                size: 22,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.primary : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
