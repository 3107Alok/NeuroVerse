import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_translations.dart';
import '../../data/phc_repository.dart';
import '../../models/phc_visit_model.dart';
import '../../models/phc_patient_model.dart';

class AshaInsightsTab extends StatefulWidget {
  const AshaInsightsTab({super.key});

  @override
  State<AshaInsightsTab> createState() => _AshaInsightsTabState();
}

class _AshaInsightsTabState extends State<AshaInsightsTab> {
  String _selectedVillage = 'All Villages';

  @override
  Widget build(BuildContext context) {
    final repo = PhcRepository();
    final filterOptions = ['All Villages', ...repo.availableVillages];

    // Relevant patients for this filter
    final List<PhcPatientModel> patients = _selectedVillage == 'All Villages'
        ? repo.patients
        : repo.getPatientsByVillage(_selectedVillage);

    // Relevant visit logs for this filter
    final List<PhcVisitModel> visitLogs = repo.getVisitLogsByVillage(_selectedVillage);

    final totalElders = patients.length;
    final screenedCount = patients.where((p) => p.status == 'visited_today').length;
    final mciCount = patients.where((p) => p.riskLevel == 'mci_warning').length;
    final criticalCount = patients.where((p) => p.isCriticalDecline || p.riskLevel == 'severe_decline').length;
    final normalCount = totalElders - mciCount - criticalCount;
    final coveragePercent = totalElders > 0 ? ((screenedCount / totalElders) * 100).toInt() : 0;

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Village Filter Bar (with "All Villages")
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.filter_alt_outlined, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Filter By:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedVillage,
                        isExpanded: true,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryLight,
                        ),
                        items: filterOptions.map((v) {
                          return DropdownMenuItem(value: v, child: Text(v == 'All Villages' ? context.tr('doc_all_villages') : v));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedVillage = val);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 1. Village-Level Cognitive Insight Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF00796B), Color(0xFF004D40)],
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedVillage.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$coveragePercent% Screened',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Village Cognitive Coverage',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: totalElders > 0 ? (screenedCount / totalElders) : 0,
                      minHeight: 8,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.amberAccent),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildWhiteStat('Total Elders', '$totalElders'),
                      _buildWhiteStat('Screened', '$screenedCount'),
                      _buildWhiteStat('🟡 MCI Watch', '$mciCount'),
                      _buildWhiteStat('🔴 High Risk', '$criticalCount'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 2. Cognitive Risk Distribution (Bar breakdown)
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
                  const Text(
                    'Cognitive Health Breakdown',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Based on latest 3-minute stealth gaming tests',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(height: 14),
                  _buildRiskBar('Age-Appropriate Memory (Stable)', normalCount, totalElders, Colors.green),
                  const SizedBox(height: 10),
                  _buildRiskBar('Mild Cognitive Impairment (MCI)', mciCount, totalElders, Colors.orange),
                  const SizedBox(height: 10),
                  _buildRiskBar('Severe Memory Drop (PHC Referral)', criticalCount, totalElders, Colors.red),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3. ASHA Field Visit History ("asha ne kb kaha visit kiya vo bus sahi")
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'FIELD VISIT HISTORY LOG',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                ),
                Text(
                  '${visitLogs.length} Total Visits',
                  style: const TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (visitLogs.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Center(
                  child: Text('No visit history recorded for this selection yet.'),
                ),
              )
            else
              ...visitLogs.map((log) => _buildVisitLogCard(log)),
          ],
        ),
      ),
    );
  }

  Widget _buildWhiteStat(String label, String val) {
    return Column(
      children: [
        Text(val, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
      ],
    );
  }

  Widget _buildRiskBar(String label, int count, int total, Color color) {
    final pct = total > 0 ? (count / total) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            Text('$count (${(pct * 100).toInt()}%)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 7,
            backgroundColor: Colors.grey.shade200,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildVisitLogCard(PhcVisitModel log) {
    final isVisited = log.status == 'visited';
    final dateStr =
        '${log.timestamp.day}/${log.timestamp.month} at ${log.timestamp.hour}:${log.timestamp.minute.toString().padLeft(2, '0')}';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: isVisited ? Colors.green.shade50 : Colors.orange.shade50,
            child: Icon(
              isVisited ? Icons.check_circle_outline_rounded : Icons.fast_forward_rounded,
              color: isVisited ? Colors.green.shade700 : Colors.orange.shade800,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        log.patientName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                    Text(
                      dateStr,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Village: ${log.village} • By ${log.ashaName}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isVisited ? Colors.green.shade50 : Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        isVisited
                            ? 'Score: ${log.score}/10 (${log.durationSeconds}s)'
                            : 'Skipped: ${_formatSkipReason(log.skipReason)}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isVisited ? Colors.green.shade800 : Colors.orange.shade800,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      log.isSynced ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                      size: 15,
                      color: log.isSynced ? Colors.teal : Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      log.isSynced ? 'Synced' : 'Offline',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: log.isSynced ? Colors.teal : Colors.grey,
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
  }

  String _formatSkipReason(String? reason) {
    switch (reason) {
      case 'not_home':
        return 'Ghar par nahi mile';
      case 'unwell':
        return 'Bimar / So rahe the';
      case 'flood_inaccessible':
        return 'Mausam / Baadh';
      case 'refused':
        return 'Inkaar kiya';
      default:
        return 'Logged';
    }
  }
}
