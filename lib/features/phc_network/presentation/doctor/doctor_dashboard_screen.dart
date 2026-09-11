import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../providers/app_provider.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/phc_repository.dart';
import '../../models/phc_patient_model.dart';
import '../../models/phc_asha_model.dart';
import 'doctor_clinical_thoughts.dart';
import 'doctor_schedule_visit_dialog.dart';
import 'doctor_report_preview_dialog.dart';
import 'doctor_settings_sheet.dart';
import '../../../../core/localization/app_translations.dart';

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  int _currentNavIndex = 0;

  // Home Tab State
  int _visitSubTabIndex = 0; // 0: Scheduled, 1: Previous History
  String _criticalVillageFilter = 'All Villages';

  // Care Team Tab State
  int _careTeamSubTabIndex = 0; // 0: ASHA Workers, 1: Patients
  String _careTeamSearchQuery = '';
  String _careTeamVillageFilter = 'All Villages';

  // Insights Tab State
  int _insightsSubTabIndex = 0; // 0: Patient Insights, 1: ASHA Insights

  // Profile Tab (Report Generator State)
  String _reportPeriod = 'monthly'; // 'daily' or 'monthly'
  String _reportType = 'patient'; // 'patient' or 'asha'

  @override
  void initState() {
    super.initState();
    DoctorClinicalThoughts.refresh();
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppProvider>();
    return ListenableBuilder(
      listenable: PhcRepository(),
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.backgroundLight,
          appBar: _buildAppBar(),
          body: _buildCurrentTab(),
          bottomNavigationBar: _buildBottomNav(),
        );
      },
    );
  }

  // -------------------------------------------------------------
  // TOP APP BAR (Settings & Sync on Right Top)
  // -------------------------------------------------------------
  PreferredSizeWidget _buildAppBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: 16,
      foregroundColor: AppColors.textPrimaryLight,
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
      actions: [
        // Sync Button
        IconButton(
          tooltip: 'Sync Field Data',
          icon: const Icon(Icons.sync_rounded, color: AppColors.primary),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                backgroundColor: AppColors.primary,
                content: Text('All sub-center ASHA field logs & screening records are synced! ☁️'),
              ),
            );
          },
        ),
        // Settings Button
        IconButton(
          tooltip: 'Portal Settings',
          icon: const Icon(Icons.settings_outlined, color: AppColors.primary),
          onPressed: () => DoctorSettingsSheet.show(context),
        ),
        const SizedBox(width: 6),
      ],
    );
  }

  Widget _buildCurrentTab() {
    switch (_currentNavIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return _buildCareTeamTab();
      case 2:
        return _buildInsightsTab();
      case 3:
      default:
        return _buildProfileTab();
    }
  }

  // =============================================================
  // TAB 1: HOME TAB
  // =============================================================
  Widget _buildHomeTab() {
    final repo = PhcRepository();
    final doctor = repo.doctor;
    final pendingAshas = repo.pendingAshaWorkers;
    final scheduledDrives = repo.scheduledDrives;
    final visitLogs = repo.visitLogs;

    // Filter critical cases
    var criticalList = repo.criticalAlertPatients;
    if (_criticalVillageFilter != 'All Villages') {
      criticalList = criticalList.where((p) => p.village == _criticalVillageFilter).toList();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Welcome Card (Permanent PHC Centre + Doctor on Duty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF004D40), Color(0xFF00796B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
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
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: doctor.facilityCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.primary,
                            content: Text('Facility Code "${doctor.facilityCode}" copied! Share with your ASHA workers. ✓'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.account_balance_rounded, color: Colors.white, size: 14),
                            const SizedBox(width: 5),
                            Text(
                              doctor.facilityCode,
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.copy_rounded, color: Colors.white70, size: 12),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('PHC Command Hub', style: TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  doctor.hospitalName,
                  style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(
                      '${context.tr("doc_duty_officer")}: ',
                      style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                    ),
                    Text(
                      doctor.name,
                      style: const TextStyle(color: Colors.tealAccent, fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    InkWell(
                      onTap: () => _showEditDoctorDialog(context),
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.edit, color: Colors.white, size: 10),
                            SizedBox(width: 3),
                            Text('Edit', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${repo.approvedAshaWorkers.length} Active ASHA Workers • ${repo.patients.length} Village Elders Monitored',
                  style: const TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Row: Schedule Visit + Pending ASHA
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left: Schedule Visit Card
                Expanded(
                  child: GestureDetector(
                    onTap: () => DoctorScheduleVisitDialog.show(context),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey.shade200),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 20),
                              ),
                              const Spacer(),
                              const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.grey),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            context.tr('doc_schedule_drive'),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr('doc_schedule_sub'),
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Right: Pending ASHA Square Card with Outward Count Badge
                Expanded(
                  child: GestureDetector(
                    onTap: () => _showPendingAshasDialog(context),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: pendingAshas.isNotEmpty ? Colors.orange.shade50 : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: pendingAshas.isNotEmpty ? Colors.orange.shade300 : Colors.grey.shade200,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: pendingAshas.isNotEmpty ? Colors.orange.shade100 : Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.person_add_alt_1_rounded,
                                  color: pendingAshas.isNotEmpty ? Colors.orange.shade800 : Colors.grey,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                context.tr('doc_pending_ashas'),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                pendingAshas.isNotEmpty ? 'Tap to Approve' : 'All Approved',
                                style: TextStyle(fontSize: 11, color: pendingAshas.isNotEmpty ? Colors.orange.shade900 : Colors.grey),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        // Outward Count Badge!
                        if (pendingAshas.isNotEmpty)
                          Positioned(
                            top: -6,
                            right: -6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.red.withValues(alpha: 0.4),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                '${pendingAshas.length} New',
                                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 3. Visits Card (Scheduled vs Previous & Visited vs Skipped)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('doc_visits_history'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                // Full-width Sub-tab toggle: Scheduled vs Previous
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildMiniTabButton('Scheduled', 0, _visitSubTabIndex, (i) => setState(() => _visitSubTabIndex = i)),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _buildMiniTabButton('Previous History', 1, _visitSubTabIndex, (i) => setState(() => _visitSubTabIndex = i)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Sub-tab Content
                if (_visitSubTabIndex == 0) ...[
                  // Scheduled Visits List
                  if (scheduledDrives.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: Text('No upcoming scheduled visits. Tap Schedule Visit above!', style: TextStyle(color: Colors.grey, fontSize: 12))),
                    )
                  else
                    ...scheduledDrives.take(3).map((drive) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.teal.shade50.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.teal.shade100),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Column(
                                children: [
                                  Text('${drive.date.day}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text(
                                    _getMonthName(drive.date.month),
                                    style: const TextStyle(color: Colors.white70, fontSize: 9),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    drive.village,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'ASHAs: ${drive.ashaNames.join(", ")}',
                                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.teal.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${drive.totalAssignedPatients} Elders',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF004D40)),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ] else ...[
                  // Previous Visits & Outcomes (Visited vs Skipped)
                  ...visitLogs.take(4).map((log) {
                    final isVisited = log.status == 'visited';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isVisited ? Colors.grey.shade50 : const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: isVisited ? Colors.grey.shade200 : Colors.amber.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isVisited ? Icons.check_circle_rounded : Icons.cancel_rounded,
                            color: isVisited ? Colors.teal : Colors.orange,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  log.patientName,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${log.village} • ASHA ${log.ashaName}',
                                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: isVisited ? Colors.teal.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isVisited ? 'Visited (${log.score}/10)' : 'Skipped: ${log.skipReason ?? "Unwell"}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: isVisited ? Colors.teal : Colors.orange.shade900,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 4. Critical Cases Card (with Village Dropdown & Call Guardian button)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.red.shade100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 20),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              context.tr('doc_critical_cases'),
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.red),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Village Dropdown
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isDense: true,
                        value: ['All Villages', ...repo.availableVillages].contains(_criticalVillageFilter)
                            ? _criticalVillageFilter
                            : 'All Villages',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                        icon: const Icon(Icons.arrow_drop_down, color: AppColors.primary),
                        items: ['All Villages', ...repo.availableVillages].toSet().toList().map((v) {
                          return DropdownMenuItem(value: v, child: Text(v));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _criticalVillageFilter = val);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                if (criticalList.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: Text('No severe cognitive decline cases reported in this village.', style: TextStyle(color: Colors.grey, fontSize: 12))),
                  )
                else
                  ...criticalList.map((p) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${p.name} (${p.age}y / ${p.gender})',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)),
                                child: Text('Score ${p.latestScore}/10 (Prev: ${p.previousScore})', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${p.village} • ${p.houseNo}',
                            style: const TextStyle(fontSize: 11, color: Colors.black54),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (p.notes.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text('“${p.notes}”', style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.black87)),
                          ],
                          const SizedBox(height: 8),
                          // Action Row with Call Guardian Button!
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Guardian: ${p.guardianName}',
                                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                onPressed: () => _callGuardian(context, p),
                                icon: const Icon(Icons.phone_rounded, size: 14),
                                label: Text(context.tr('doc_call_guardian'), style: const TextStyle(fontSize: 11)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.shade600,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 5. Bottom Dynamic Inspirational / Clinical Wisdom Quote
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.teal.shade50.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.teal.shade200),
            ),
            child: Row(
              children: [
                const Icon(Icons.format_quote_rounded, color: AppColors.primary, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    DoctorClinicalThoughts.thought,
                    style: const TextStyle(fontSize: 11.5, fontStyle: FontStyle.italic, color: Color(0xFF004D40), height: 1.3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // =============================================================
  // TAB 2: CARE TEAM TAB
  // =============================================================
  Widget _buildCareTeamTab() {
    final repo = PhcRepository();
    final allAshas = repo.allAshaWorkers;

    // Filter patients
    var patientList = repo.patients;
    if (_careTeamVillageFilter != 'All Villages') {
      patientList = patientList.where((p) => p.village == _careTeamVillageFilter).toList();
    }
    if (_careTeamSearchQuery.isNotEmpty) {
      patientList = patientList.where((p) => p.name.toLowerCase().contains(_careTeamSearchQuery.toLowerCase())).toList();
    }

    return Column(
      children: [
        // Top Switcher: ASHA / Healthcare Workers vs Patients
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildSegmentButton('ASHA / HC Workers (${allAshas.length})', 0, _careTeamSubTabIndex, (i) => setState(() => _careTeamSubTabIndex = i)),
                ),
                Expanded(
                  child: _buildSegmentButton('Patients (${repo.patients.length})', 1, _careTeamSubTabIndex, (i) => setState(() => _careTeamSubTabIndex = i)),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),

        // Content
        Expanded(
          child: _careTeamSubTabIndex == 0
              ? _buildAshaWorkersList(allAshas)
              : _buildPatientsList(patientList, repo.availableVillages),
        ),
      ],
    );
  }

  Widget _buildAshaWorkersList(List<PhcAshaModel> ashas) {
    if (ashas.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.people_outline_rounded, size: 40, color: AppColors.primary),
              ),
              const SizedBox(height: 16),
              const Text(
                'No ASHA Workers Connected Yet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Share Facility Code PHC-JHT-108 with frontline ASHA workers. Once they connect, approve them here.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: ashas.length,
      itemBuilder: (context, i) {
        final repo = PhcRepository();
        final asha = ashas[i];
        final initial = asha.name.trim().isNotEmpty ? asha.name.trim()[0].toUpperCase() : 'A';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: asha.isApproved ? Colors.grey.shade200 : Colors.orange.shade200,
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
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: asha.isApproved
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : Colors.orange.shade100,
                    child: Text(
                      initial,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: asha.isApproved ? AppColors.primary : Colors.orange.shade900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          asha.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${asha.villageCluster.isNotEmpty ? asha.villageCluster : "Unassigned Village"} • ${asha.phone.isNotEmpty ? asha.phone : "No Phone"}',
                          style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: asha.isApproved ? Colors.teal.shade50 : Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: asha.isApproved ? Colors.teal.shade200 : Colors.orange.shade200,
                      ),
                    ),
                    child: Text(
                      asha.isApproved ? 'Approved' : 'Pending',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: asha.isApproved ? Colors.teal.shade900 : Colors.orange.shade900,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),

              if (!asha.isApproved) ...[
                // Pending Action Row: Clean Approve & Decline
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Awaiting Verification',
                        style: TextStyle(fontSize: 11.5, color: Colors.orange.shade900, fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await repo.deleteAshaWorker(asha.id);
                        setState(() {});
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Colors.red.shade700,
                              content: Text('Declined & removed "${asha.name}".'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.close, size: 14, color: Colors.red),
                      label: const Text('Decline', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.red.shade300),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () async {
                        await repo.approveAshaWorker(asha.id);
                        setState(() {});
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AppColors.primary,
                              content: Text('ASHA ${asha.name} approved successfully! 🩺'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.check_circle_rounded, size: 14),
                      label: const Text('Approve', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                // Approved Metrics Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: _buildStatItem('Target', '${asha.targetElders} Elders')),
                    Expanded(child: _buildStatItem('Completed', '${asha.visitedCount} Visits')),
                    Expanded(child: _buildStatItem('Skipped', '${asha.skippedCount} Visits')),
                    IconButton(
                      icon: const Icon(Icons.phone, color: AppColors.primary, size: 20),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Calling ASHA ${asha.name} (${asha.phone})...')),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildPatientsList(List<PhcPatientModel> patients, List<String> villages) {
    return Column(
      children: [
        // Search & Filter Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search patient name...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (v) => setState(() => _careTeamSearchQuery = v),
                ),
              ),
              const SizedBox(width: 10),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: ['All Villages', ...villages].contains(_careTeamVillageFilter)
                      ? _careTeamVillageFilter
                      : 'All Villages',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary),
                  items: ['All Villages', ...villages].toSet().toList().map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _careTeamVillageFilter = val);
                  },
                ),
              ),
            ],
          ),
        ),
        // Patient Cards List
        Expanded(
          child: patients.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.elderly_rounded, size: 40, color: AppColors.primary),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No Elderly Patients Registered Yet',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'As connected ASHA workers register elderly villagers during doorstep screening rounds, patient profiles will appear here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.5, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: patients.length,
            itemBuilder: (context, i) {
              final p = patients[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${p.name} (${p.age}y / ${p.gender})',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildRiskBadge(p.riskLevel),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${p.village} • ${p.houseNo}',
                      style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Specific requirement: "Under which ASHA also show"
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.teal.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person_pin_circle_rounded, size: 16, color: Color(0xFF004D40)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: RichText(
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              text: TextSpan(
                                style: const TextStyle(fontSize: 11, color: Colors.black87),
                                children: [
                                  const TextSpan(text: 'Under ASHA: ', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF004D40))),
                                  TextSpan(text: p.assignedAshaName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('Score: ${p.latestScore}/10', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF004D40))),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // =============================================================
  // TAB 3: INSIGHTS TAB
  // =============================================================
  Widget _buildInsightsTab() {
    final repo = PhcRepository();

    return Column(
      children: [
        // Top Switcher: Patient Insights vs ASHA Insights
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildSegmentButton('Patient Insights', 0, _insightsSubTabIndex, (i) => setState(() => _insightsSubTabIndex = i)),
                ),
                Expanded(
                  child: _buildSegmentButton('ASHA Insights', 1, _insightsSubTabIndex, (i) => setState(() => _insightsSubTabIndex = i)),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),

        // Analytics Content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _insightsSubTabIndex == 0
                ? _buildPatientInsightsContent(repo)
                : _buildAshaInsightsContent(repo),
          ),
        ),
      ],
    );
  }

  Widget _buildPatientInsightsContent(PhcRepository repo) {
    final total = repo.patients.length;
    final normal = repo.patients.where((p) => p.riskLevel == 'normal').length;
    final mci = repo.patients.where((p) => p.riskLevel == 'mci_warning').length;
    final severe = repo.patients.where((p) => p.riskLevel == 'severe_decline').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Cognitive Distribution Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Cognitive Trajectory Distribution', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 4),
              const Text('Screening breakdown of all village elders in Jorhat PHC block', style: TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 16),
              _buildProgressBar('Normal & Age-Consistent (Score 8-10)', normal, total, Colors.teal),
              const SizedBox(height: 12),
              _buildProgressBar('Mild Cognitive Impairment Warning (Score 5-7)', mci, total, Colors.amber.shade700),
              const SizedBox(height: 12),
              _buildProgressBar('Severe Cognitive Decline (Score <= 4)', severe, total, Colors.red),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Village-wise Dementia Burden
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Village-Wise Dementia Prevalence', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 14),
              if (repo.availableVillages.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('No village clusters registered yet.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                )
              else
                ...repo.availableVillages.map((v) {
                final pList = repo.getPatientsByVillage(v);
                final criticalCount = pList.where((p) => p.isCriticalDecline).length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(v, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                      Text('${pList.length} Elders', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: criticalCount > 0 ? Colors.red.shade100 : Colors.teal.shade100,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '$criticalCount Critical',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: criticalCount > 0 ? Colors.red.shade900 : Colors.teal.shade900),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAshaInsightsContent(PhcRepository repo) {
    final visitLogs = repo.visitLogs;
    final totalVisits = visitLogs.where((v) => v.status == 'visited').length;
    final totalSkips = visitLogs.where((v) => v.status == 'skipped').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ASHA Visit Efficiency
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('ASHA Frontline Field Performance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 4),
              const Text('Ratio of completed vs skipped rural doorstep screening drives', style: TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.teal.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Completed Screenings', style: TextStyle(fontSize: 11, color: Color(0xFF004D40))),
                          const SizedBox(height: 4),
                          Text('$totalVisits Done', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF004D40))),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.amber.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Visits Skipped / Refused', style: TextStyle(fontSize: 11, color: Colors.brown)),
                          const SizedBox(height: 4),
                          Text('$totalSkips Skipped', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.brown)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Skip Reasons Breakdown
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Field Visit Skip Reasons', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 12),
              if (totalSkips == 0)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'No field visits skipped yet. Frontline ASHA workers have a 100% completion rate.',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                )
              else ...[
                _SkipReasonBar(
                  label: 'Elder Unwell / Bedridden',
                  percent: ((visitLogs.where((v) => v.status == 'skipped' && v.skipReason == 'unwell').length / totalSkips) * 100).round(),
                  color: Colors.orange,
                ),
                const SizedBox(height: 8),
                _SkipReasonBar(
                  label: 'Flood / Riverbank Road Inaccessible',
                  percent: ((visitLogs.where((v) => v.status == 'skipped' && v.skipReason == 'flood_inaccessible').length / totalSkips) * 100).round(),
                  color: Colors.blue,
                ),
                const SizedBox(height: 8),
                _SkipReasonBar(
                  label: 'Away from Village / Festival',
                  percent: ((visitLogs.where((v) => v.status == 'skipped' && v.skipReason == 'not_home').length / totalSkips) * 100).round(),
                  color: Colors.purple,
                ),
                const SizedBox(height: 8),
                _SkipReasonBar(
                  label: 'Family Refused Consent',
                  percent: ((visitLogs.where((v) => v.status == 'skipped' && v.skipReason == 'refused').length / totalSkips) * 100).round(),
                  color: Colors.red,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // =============================================================
  // TAB 4: PROFILE & REPORT GENERATION TAB
  // =============================================================
  Widget _buildProfileTab() {
    final repo = PhcRepository();
    final doc = repo.doctor;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Permanent PHC Centre Facility Card (Govt Institution)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF004D40), Color(0xFF00695C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF004D40).withValues(alpha: 0.25),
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
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.account_balance_rounded, color: Colors.white, size: 14),
                            SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'PERMANENT GOVT. PHC CENTRE',
                                style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        doc.facilityCode,
                        style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  doc.hospitalName,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Block Health Jurisdiction • District Jorhat, Assam (NER)',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.white70, size: 14),
                      SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'PHC Centre & Facility Code remain permanent; Medical Officers rotate on duty.',
                          style: TextStyle(fontSize: 10.5, color: Colors.white70, fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Medical Officer on Duty Card (Editable Doctor Details)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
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
                      backgroundColor: const Color(0xFF004D40).withValues(alpha: 0.1),
                      child: const Text('👨‍⚕️', style: TextStyle(fontSize: 18)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Medical Officer on Duty',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            doc.designation,
                            style: const TextStyle(fontSize: 11.5, color: Colors.grey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _showEditDoctorDialog(context),
                      icon: const Icon(Icons.edit, size: 13),
                      label: const Text('Edit', style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 20),
                _buildDetailRow('Doctor Name', doc.name),
                _buildDetailRow('Designation', doc.designation),
                _buildDetailRow('Registration No.', doc.doctorRegNo),
                _buildDetailRow('Official Contact', doc.phone),
                _buildDetailRow('Govt Email', doc.email),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Working Generate Patient Report (Daily / Monthly)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.analytics_rounded, color: AppColors.primary, size: 22),
                    SizedBox(width: 8),
                    Text('Generate PHC Clinical Reports', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 4),
                const Text('Generate comprehensive daily or monthly reports for patients or ASHA supervision.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 14),

                // 1. Report Period Toggle (Daily vs Monthly)
                const Text('REPORT PERIOD:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: _buildChoiceChip('Daily Report', _reportPeriod == 'daily', () => setState(() => _reportPeriod = 'daily')),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildChoiceChip('Monthly Report', _reportPeriod == 'monthly', () => setState(() => _reportPeriod = 'monthly')),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 2. Report Type (Patient Clinical vs ASHA Supervision)
                const Text('REPORT TYPE:', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: _buildChoiceChip(context.tr('doc_report_patient_roster'), _reportType == 'patient', () => setState(() => _reportType = 'patient')),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildChoiceChip(context.tr('doc_report_asha_field'), _reportType == 'asha', () => setState(() => _reportType = 'asha')),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Generate Button
                ElevatedButton.icon(
                  onPressed: () {
                    final reportData = repo.generateReportData(
                      reportType: _reportType,
                      period: _reportPeriod,
                    );
                    DoctorReportPreviewDialog.show(context, reportData);
                  },
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                  label: Text('Generate ${_reportPeriod.toUpperCase()} ${_reportType.toUpperCase()} Report', style: const TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // DIALOGS & HELPER WIDGETS
  // -------------------------------------------------------------
  void _showPendingAshasDialog(BuildContext context) {
    final repo = PhcRepository();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final pending = repo.pendingAshaWorkers;

          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            clipBehavior: Clip.antiAlias,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              color: Colors.white,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Gradient Header
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF004D40), Color(0xFF00695C)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.people_outline_rounded, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pending ASHA Requests (${pending.length})',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              const Text(
                                'Synced from Firebase Cloud & Local Network',
                                style: TextStyle(fontSize: 11, color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white70, size: 20),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                  ),

                  // Notice Banner
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.amber.shade800, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Unapproved accounts from testing or field registrations. Approve or permanently remove them.',
                            style: TextStyle(fontSize: 11, color: Colors.amber.shade900),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Content Area
                  Flexible(
                    child: pending.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF004D40).withValues(alpha: 0.08),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.verified_user_rounded, color: Color(0xFF004D40), size: 36),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'All ASHA Workers Approved',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'There are no pending unverified staff in the network.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: pending.map((asha) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.grey.shade200),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.03),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          CircleAvatar(
                                            radius: 18,
                                            backgroundColor: Colors.teal.shade50,
                                            child: const Icon(Icons.person, color: Color(0xFF004D40), size: 20),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  asha.name,
                                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5),
                                                ),
                                                Text(
                                                  'Village: ${asha.villageCluster.isNotEmpty ? asha.villageCluster : "Unassigned"} • ${asha.phone.isNotEmpty ? asha.phone : "No phone"}',
                                                  style: const TextStyle(fontSize: 11.5, color: Colors.black54),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          // Decline & Permanently Remove
                                          OutlinedButton.icon(
                                            onPressed: () async {
                                              await repo.deleteAshaWorker(asha.id);
                                              setDialogState(() {});
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    backgroundColor: Colors.red.shade700,
                                                    content: Text('Declined & removed "${asha.name}".'),
                                                  ),
                                                );
                                              }
                                            },
                                            icon: const Icon(Icons.close, size: 14, color: Colors.red),
                                            label: const Text('Decline', style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold)),
                                            style: OutlinedButton.styleFrom(
                                              side: BorderSide(color: Colors.red.shade300),
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                              minimumSize: Size.zero,
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          // Approve Button
                                          ElevatedButton.icon(
                                            onPressed: () async {
                                              await repo.approveAshaWorker(asha.id);
                                              setDialogState(() {});
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(
                                                    backgroundColor: AppColors.primary,
                                                    content: Text('ASHA ${asha.name} approved successfully! 🩺'),
                                                  ),
                                                );
                                              }
                                            },
                                            icon: const Icon(Icons.check_circle_rounded, size: 14),
                                            label: const Text('Approve', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.primary,
                                              foregroundColor: Colors.white,
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                              minimumSize: Size.zero,
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                  ),

                  // Bottom Action
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey.shade700,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showEditDoctorDialog(BuildContext context) {
    final repo = PhcRepository();
    final doc = repo.doctor;

    final nameController = TextEditingController(text: doc.name);
    final regNoController = TextEditingController(text: doc.doctorRegNo);
    final designationController = TextEditingController(text: doc.designation);
    final phoneController = TextEditingController(text: doc.phone);
    final emailController = TextEditingController(text: doc.email);

    Widget buildInput({
      required TextEditingController controller,
      required String label,
      required String hint,
      required IconData icon,
      TextInputType keyboardType = TextInputType.text,
    }) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
              prefixIcon: Icon(icon, color: const Color(0xFF004D40), size: 19),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF004D40), width: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      );
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        clipBehavior: Clip.antiAlias,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          color: Colors.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Premium Gradient Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF004D40), Color(0xFF00695C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.badge_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Medical Officer Credentials',
                            style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          Text(
                            'Govt. PHC Rostering & Duty Profile',
                            style: TextStyle(fontSize: 11, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20, color: Colors.white70),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),

              // Scrollable Form Body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Permanent PHC Badge Notice (Clinical Glass Banner)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.teal.shade200),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF004D40).withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.account_balance_rounded, color: Color(0xFF004D40), size: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doc.hospitalName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Color(0xFF004D40)),
                                  ),
                                  Text(
                                    'Jurisdiction Code: ${doc.facilityCode} • Non-Transferable PHC Facility',
                                    style: TextStyle(fontSize: 10.5, color: Colors.teal.shade800),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      buildInput(
                        controller: nameController,
                        label: 'Medical Officer / Doctor Name *',
                        hint: 'e.g. Dr. Alok Singh',
                        icon: Icons.person_outline_rounded,
                      ),
                      buildInput(
                        controller: designationController,
                        label: 'Designation / Cadre *',
                        hint: 'e.g. Medical Officer In-Charge',
                        icon: Icons.medical_services_outlined,
                      ),
                      buildInput(
                        controller: regNoController,
                        label: 'Medical Council Reg No. *',
                        hint: 'e.g. NMC-AS-2018-9410',
                        icon: Icons.assignment_ind_outlined,
                      ),
                      buildInput(
                        controller: phoneController,
                        label: 'Official Mobile / OPD Contact',
                        hint: '+91 98765-XXXXX',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                      buildInput(
                        controller: emailController,
                        label: 'Official Health Email',
                        hint: 'doctor@assamhealth.gov.in',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Actions Row
              Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.grey.shade200)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey.shade700,
                          side: BorderSide(color: Colors.grey.shade300),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final enteredName = nameController.text.trim();
                          if (enteredName.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: Colors.red,
                                content: Text('Doctor ka naam bharna anivarya hai!'),
                              ),
                            );
                            return;
                          }

                          await repo.updateDoctorProfile(
                            name: enteredName,
                            designation: designationController.text.trim(),
                            doctorRegNo: regNoController.text.trim(),
                            phone: phoneController.text.trim(),
                            email: emailController.text.trim(),
                          );

                          if (ctx.mounted) {
                            Navigator.pop(ctx);
                          }
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AppColors.primary,
                                content: Text('Duty Doctor profile updated: ${repo.doctor.name} 🩺'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.check_circle_rounded, size: 18),
                        label: const Text('Save & Update Profile', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _callGuardian(BuildContext context, PhcPatientModel p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.phone_in_talk_rounded, color: Colors.red, size: 24),
            SizedBox(width: 10),
            Text('Contact Guardian', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Elder: ${p.name} (Severe Cognitive Drop: Score ${p.latestScore}/10)'),
            const SizedBox(height: 10),
            Text('Guardian Name: ${p.guardianName}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Phone Number: ${p.guardianPhone}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 15)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.primary,
                  content: Text('Dialing ${p.guardianPhone} (${p.guardianName})... 📞'),
                ),
              );
            },
            icon: const Icon(Icons.call, size: 16),
            label: const Text('Call Now'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniTabButton(String label, int index, int current, Function(int) onTap) {
    final isSelected = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 2))]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppColors.primaryDark : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  Widget _buildSegmentButton(String label, int index, int current, Function(int) onTap) {
    final isSelected = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: isSelected
              ? [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 6, offset: const Offset(0, 2))]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppColors.primaryDark : Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildChoiceChip(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? AppColors.primary : Colors.grey.shade300),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? AppColors.primary : Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String val) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        Text(label, style: const TextStyle(fontSize: 10.5, color: Colors.grey)),
      ],
    );
  }

  Widget _buildDetailRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              val.isEmpty ? '-' : val,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF004D40)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(String label, int count, int total, Color color) {
    final percent = total > 0 ? (count / total) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
            Text('$count ($count/$total)', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: percent,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildRiskBadge(String risk) {
    Color bg;
    Color fg;
    String text;
    if (risk == 'severe_decline') {
      bg = Colors.red.shade100;
      fg = Colors.red.shade900;
      text = 'Severe Decline';
    } else if (risk == 'mci_warning') {
      bg = Colors.amber.shade100;
      fg = Colors.amber.shade900;
      text = 'MCI Warning';
    } else {
      bg = Colors.teal.shade100;
      fg = Colors.teal.shade900;
      text = 'Normal';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: fg)),
    );
  }

  String _getMonthName(int month) {
    const months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];
    return months[(month - 1).clamp(0, 11)];
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: _currentNavIndex,
      onTap: (i) => setState(() => _currentNavIndex = i),
      selectedItemColor: AppColors.primary,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      items: [
        BottomNavigationBarItem(
          icon: const Icon(Icons.home_outlined),
          activeIcon: const Icon(Icons.home_rounded),
          label: context.tr('nav_home'),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.people_outline_rounded),
          activeIcon: const Icon(Icons.people_rounded),
          label: context.tr('tab_care_team'),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.analytics_outlined),
          activeIcon: const Icon(Icons.analytics_rounded),
          label: context.tr('tab_insights'),
        ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.person_outline_rounded),
          activeIcon: const Icon(Icons.person_rounded),
          label: context.tr('nav_profile'),
        ),
      ],
    );
  }
}

class _SkipReasonBar extends StatelessWidget {
  final String label;
  final int percent;
  final Color color;

  const _SkipReasonBar({required this.label, required this.percent, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 11.5, color: Colors.black87)),
            Text('$percent%', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 3),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percent / 100,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}
