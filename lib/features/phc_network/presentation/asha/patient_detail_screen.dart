import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../providers/app_provider.dart';
import '../../models/phc_patient_model.dart';
import '../../data/phc_repository.dart';
import 'asha_screening_dialog.dart';
import 'asha_skip_bottom_sheet.dart';
import '../../../../core/localization/app_translations.dart';

class PatientDetailScreen extends StatefulWidget {
  final PhcPatientModel patient;

  const PatientDetailScreen({super.key, required this.patient});

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen>
    with SingleTickerProviderStateMixin {
  late PhcPatientModel _patient;
  late final AnimationController _waveController;
  late final Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    _patient = widget.patient;
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);
    _waveAnimation = CurvedAnimation(
      parent: _waveController,
      curve: Curves.easeInOutSine,
    );
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  void _showEditPatientDialog() {
    final nameController = TextEditingController(text: _patient.name);
    final ageController = TextEditingController(text: _patient.age.toString());
    final houseController = TextEditingController(text: _patient.houseNo);
    final guardianController = TextEditingController(text: _patient.guardianName);
    final phoneController = TextEditingController(text: _patient.guardianPhone);
    final abhaController = TextEditingController(text: _patient.abhaId);
    final notesController = TextEditingController(text: _patient.notes);
    String gender = _patient.gender;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 480, maxHeight: 620),
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.edit_note_rounded, color: AppColors.primary, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.tr('edit_elder_details'),
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        TextField(
                          controller: nameController,
                          decoration: InputDecoration(
                            labelText: context.tr('field_elder_name'),
                            prefixIcon: const Icon(Icons.person_outline, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: ageController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: context.tr('field_age'),
                                  prefixIcon: const Icon(Icons.calendar_today_outlined, size: 20),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: gender,
                                decoration: InputDecoration(
                                  labelText: context.tr('field_gender'),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                items: [
                                  DropdownMenuItem(value: 'Male', child: Text(context.tr('gender_male'))),
                                  DropdownMenuItem(value: 'Female', child: Text(context.tr('gender_female'))),
                                  DropdownMenuItem(value: 'Other', child: Text(context.tr('gender_other'))),
                                ],
                                onChanged: (v) => setDialogState(() => gender = v ?? 'Male'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: houseController,
                          decoration: InputDecoration(
                            labelText: context.tr('field_house_ward'),
                            prefixIcon: const Icon(Icons.home_outlined, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: guardianController,
                          decoration: InputDecoration(
                            labelText: '${context.tr('field_guardian_name')} (${context.tr('field_guardian_relation_hint')})',
                            prefixIcon: const Icon(Icons.family_restroom, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: context.tr('field_phone'),
                            prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: abhaController,
                          decoration: InputDecoration(
                            labelText: context.tr('field_abha_optional'),
                            prefixIcon: const Icon(Icons.health_and_safety_outlined, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: notesController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: context.tr('field_asha_observations'),
                            prefixIcon: const Icon(Icons.note_alt_outlined, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    final updated = PhcPatientModel(
                      id: _patient.id,
                      name: nameController.text.trim(),
                      age: int.tryParse(ageController.text.trim()) ?? _patient.age,
                      gender: gender,
                      village: _patient.village,
                      houseNo: houseController.text.trim(),
                      guardianName: guardianController.text.trim(),
                      guardianPhone: phoneController.text.trim(),
                      abhaId: abhaController.text.trim(),
                      baselineScore: _patient.baselineScore,
                      latestScore: _patient.latestScore,
                      previousScore: _patient.previousScore,
                      lastScreenedDate: _patient.lastScreenedDate,
                      status: _patient.status,
                      skipReason: _patient.skipReason,
                      riskLevel: _patient.riskLevel,
                      notes: notesController.text.trim(),
                    );

                    PhcRepository().updatePatient(updated);
                    setState(() => _patient = updated);
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: AppColors.primary,
                        content: Text(context.tr('elder_updated_success', params: {'name': _patient.name})),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(context.tr('btn_save_changes'), style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.watch<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCritical = _patient.isCriticalDecline || _patient.riskLevel == 'severe_decline';
    final isVisited = _patient.status == 'visited_today';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF131D1B) : const Color(0xFFF2F8F5),
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          context.tr('patient_details_title'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFF00796B).withValues(alpha: isDark ? 0.25 : 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF00796B)),
            ),
            tooltip: context.tr('edit_details'),
            onPressed: _showEditPatientDialog,
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Stack(
        children: [
          // Subtle animated organic green decorative background at the top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 230,
            child: AnimatedBuilder(
              animation: _waveAnimation,
              builder: (context, _) {
                return CustomPaint(
                  painter: _OrganicHeaderPainter(
                    animationValue: _waveAnimation.value,
                    isDark: isDark,
                  ),
                );
              },
            ),
          ),

          // Main Scrollable Content
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Wavy/Soft Accent Header with "Every Story Matters ♡"
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'Every Story Matters ♡',
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF00796B).withValues(alpha: isDark ? 0.85 : 0.8),
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Hero Profile Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E2827) : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: isCritical
                            ? (isDark ? const Color(0xFF991B1B) : const Color(0xFFFCA5A5))
                            : (isDark ? const Color(0xFF2E403D) : const Color(0xFFE2ECE8)),
                        width: isCritical ? 1.5 : 1.2,
                      ),
                      boxShadow: isDark
                          ? null
                          : [
                              BoxShadow(
                                color: const Color(0xFF00796B).withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            // Initial Avatar Circle
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: isDark
                                      ? [const Color(0xFF004D40), const Color(0xFF00332C)]
                                      : [const Color(0xFFE0F2F1), const Color(0xFFB2DFDB)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isDark ? const Color(0xFF00796B) : Colors.white,
                                  width: 1.5,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                _patient.name.isNotEmpty ? _patient.name[0].toUpperCase() : 'E',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? const Color(0xFF80CBC4) : const Color(0xFF004D40),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Name & Demographics
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _patient.name,
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                                      letterSpacing: -0.2,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${_patient.age} ${context.tr('field_age_yrs')} • ${_patient.gender == 'Male' ? context.tr('gender_male') : (_patient.gender == 'Female' ? context.tr('gender_female') : context.tr('gender_other'))}',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: isDark ? Colors.white60 : const Color(0xFF64748B),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${context.localizeVillage(_patient.village)} • ${_patient.houseNo}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark ? Colors.white60 : const Color(0xFF64748B),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Gender-neutral cute elderly cartoon avatar
                            Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0F2F1),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isDark ? const Color(0xFF2E403D) : const Color(0xFFD4EBE0),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF00796B).withValues(alpha: 0.08),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                'assets/images/neutral_elder_avatar.png',
                                width: 74,
                                height: 74,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Icon(
                                  Icons.person_rounded,
                                  size: 40,
                                  color: Color(0xFF00796B),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Score & Status Banner inside the card
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF162220) : const Color(0xFFF4FAF7),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark ? const Color(0xFF233532) : const Color(0xFFE4EFEA),
                            ),
                          ),
                          child: Row(
                            children: [
                              // Col 1: Latest Score
                              Expanded(
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.sports_esports_rounded, size: 18, color: Color(0xFF00796B)),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${_patient.latestScore} / 10',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      context.tr('latest_score_label'),
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: isDark ? Colors.white60 : const Color(0xFF64748B),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(height: 28, width: 1, color: isDark ? Colors.white12 : const Color(0xFFD4E5DE)),

                              // Col 2: Baseline Score
                              Expanded(
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.bar_chart_rounded, size: 18, color: Color(0xFF00796B)),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${_patient.baselineScore} / 10',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w800,
                                            color: isDark ? Colors.white : const Color(0xFF0F172A),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      context.tr('baseline_score_label'),
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: isDark ? Colors.white60 : const Color(0xFF64748B),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(height: 28, width: 1, color: isDark ? Colors.white12 : const Color(0xFFD4E5DE)),

                              // Col 3: Status
                              Expanded(
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 9,
                                          height: 9,
                                          decoration: BoxDecoration(
                                            color: isCritical
                                                ? const Color(0xFFDC2626)
                                                : (_patient.riskLevel == 'mci_warning'
                                                    ? const Color(0xFFF59E0B)
                                                    : const Color(0xFF16A34A)),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            isCritical
                                                ? context.tr('status_high_risk')
                                                : (_patient.riskLevel == 'mci_warning'
                                                    ? context.tr('status_mci_watch')
                                                    : context.tr('status_stable')),
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w800,
                                              color: isCritical
                                                  ? const Color(0xFFDC2626)
                                                  : (_patient.riskLevel == 'mci_warning'
                                                      ? const Color(0xFFD97706)
                                                      : const Color(0xFF16A34A)),
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      context.tr('status_label'),
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: isDark ? Colors.white60 : const Color(0xFF64748B),
                                        fontWeight: FontWeight.w500,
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
                  const SizedBox(height: 14),

                  // Section 1: Family & Guardian Contact Card
                  _buildSectionCard(
                    title: context.tr('family_guardian_contact'),
                    icon: Icons.groups_rounded,
                    children: [
                      _buildInfoRow(
                        icon: Icons.location_on_outlined,
                        label: context.tr('field_village_cluster'),
                        value: context.localizeVillage(_patient.village),
                      ),
                      _buildInfoRow(
                        icon: Icons.person_outline_rounded,
                        label: context.tr('field_guardian_name'),
                        value: _patient.guardianName.isNotEmpty ? _patient.guardianName : context.tr('not_added'),
                      ),
                      _buildInfoRow(
                        icon: Icons.phone_outlined,
                        label: context.tr('contact_number'),
                        value: _patient.guardianPhone.isNotEmpty ? _patient.guardianPhone : context.tr('not_added'),
                      ),
                      _buildInfoRow(
                        icon: Icons.badge_outlined,
                        label: context.tr('abha_health_id'),
                        value: _patient.abhaId.isNotEmpty ? _patient.abhaId : context.tr('status_pending'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Section 2: ASHA Field Observations & History Card
                  _buildSectionCard(
                    title: context.tr('asha_field_observations_history'),
                    icon: Icons.assignment_turned_in_outlined,
                    children: [
                      _buildInfoRow(
                        icon: Icons.calendar_today_outlined,
                        label: context.tr('last_screened_date'),
                        value: '${_patient.lastScreenedDate.day}/${_patient.lastScreenedDate.month}/${_patient.lastScreenedDate.year}',
                      ),
                      _buildInfoRow(
                        icon: Icons.access_time_rounded,
                        label: context.tr('visit_status_today'),
                        value: _patient.status == 'visited_today'
                            ? context.tr('status_screened')
                            : (_patient.status == 'skipped_today'
                                ? context.tr('status_logged')
                                : context.tr('status_due')),
                        valueColor: _patient.status == 'visited_today'
                            ? const Color(0xFF16A34A)
                            : (_patient.status == 'skipped_today'
                                ? const Color(0xFF64748B)
                                : const Color(0xFFD97706)),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        context.tr('observation_notes_label'),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white70 : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF162220) : const Color(0xFFF8FAF9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? const Color(0xFF233532) : const Color(0xFFE2ECE8),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.description_outlined,
                              size: 18,
                              color: Color(0xFF00796B),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _patient.notes.isNotEmpty
                                    ? _patient.notes
                                    : context.tr('default_stable_note'),
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: isDark ? Colors.white70 : const Color(0xFF334155),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Bottom Action Buttons
                  Row(
                    children: [
                      // Skip Button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              builder: (_) => AshaSkipBottomSheet(patient: _patient),
                            ).then((_) {
                              setState(() {
                                _patient = PhcRepository().patients.firstWhere((p) => p.id == _patient.id);
                              });
                            });
                          },
                          icon: const Icon(Icons.fast_forward_rounded, size: 18),
                          label: Text(
                            context.tr('btn_skip'),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark ? Colors.white70 : const Color(0xFF334155),
                            backgroundColor: isDark ? const Color(0xFF1E2827) : Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(
                              color: isDark ? const Color(0xFF2E403D) : const Color(0xFFCBD5E1),
                              width: 1.2,
                            ),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Start Game Button
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => AshaScreeningDialog(patient: _patient),
                            ).then((_) {
                              setState(() {
                                _patient = PhcRepository().patients.firstWhere((p) => p.id == _patient.id);
                              });
                            });
                          },
                          icon: const Icon(Icons.play_arrow_rounded, size: 22),
                          label: Text(
                            isVisited ? context.tr('btn_play_again') : context.tr('btn_khel_shuru'),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00695C),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  ),
  bottomNavigationBar: _buildBottomNav(context),
);
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2827) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? const Color(0xFF2E403D) : const Color(0xFFE2ECE8),
          width: 1.2,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF00796B).withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: const Color(0xFF00796B)),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          Divider(
            height: 20,
            color: isDark ? Colors.white12 : const Color(0xFFF0F4F2),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 17, color: const Color(0xFF00796B)),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  color: isDark ? Colors.white60 : const Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: valueColor ?? (isDark ? Colors.white : const Color(0xFF0F172A)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E2827) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? Colors.white12 : const Color(0xFFE2ECE8),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.home_outlined, size: 22, color: isDark ? Colors.white60 : Colors.grey.shade600),
                      const SizedBox(height: 3),
                      Text(
                        context.tr('nav_home'),
                        style: TextStyle(fontSize: 11, color: isDark ? Colors.white60 : Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00796B).withValues(alpha: isDark ? 0.25 : 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.people_alt_rounded, size: 20, color: Color(0xFF00796B)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.tr('tab_care_team'),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF00796B)),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.insights_outlined, size: 22, color: isDark ? Colors.white60 : Colors.grey.shade600),
                      const SizedBox(height: 3),
                      Text(
                        context.tr('tab_insights'),
                        style: TextStyle(fontSize: 11, color: isDark ? Colors.white60 : Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_outline_rounded, size: 22, color: isDark ? Colors.white60 : Colors.grey.shade600),
                      const SizedBox(height: 3),
                      Text(
                        context.tr('nav_profile'),
                        style: TextStyle(fontSize: 11, color: isDark ? Colors.white60 : Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrganicHeaderPainter extends CustomPainter {
  final double animationValue;
  final bool isDark;

  const _OrganicHeaderPainter({
    required this.animationValue,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Layer 1: Base organic soft green gradient
    final basePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [
                const Color(0xFF142421),
                const Color(0xFF1A2E2A),
                const Color(0xFF101C1A),
              ]
            : [
                const Color(0xFFE2F4EB),
                const Color(0xFFEDF7F2),
                const Color(0xFFF2FAF6),
              ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final basePath = Path()
      ..lineTo(0, h * 0.78)
      ..cubicTo(
        w * 0.32,
        h * 0.92 + 8 * (animationValue - 0.5),
        w * 0.68,
        h * 0.66 - 8 * (animationValue - 0.5),
        w,
        h * 0.82,
      )
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(basePath, basePaint);

    // Layer 2: Flowing secondary organic wave
    final wavePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
        colors: isDark
            ? [
                const Color(0xFF004D40).withValues(alpha: 0.20),
                const Color(0xFF00796B).withValues(alpha: 0.08),
              ]
            : [
                const Color(0xFF80CBC4).withValues(alpha: 0.28),
                const Color(0xFFA7F3D0).withValues(alpha: 0.14),
              ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final wavePath = Path()
      ..moveTo(0, h * 0.64)
      ..cubicTo(
        w * 0.26,
        h * 0.52 - 8 * animationValue,
        w * 0.74,
        h * 0.82 + 8 * animationValue,
        w,
        h * 0.60,
      )
      ..lineTo(w, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(wavePath, wavePaint);

    // Layer 3: Minimal floating organic glowing circles (no illustrations)
    final circlePaint = Paint()
      ..color = (isDark ? const Color(0xFF80CBC4) : const Color(0xFF6EE7B7))
          .withValues(alpha: isDark ? 0.08 : 0.18);

    final float = 6 * (animationValue - 0.5);
    canvas.drawCircle(Offset(w * 0.14, h * 0.32 + float), 26, circlePaint);
    canvas.drawCircle(Offset(w * 0.86, h * 0.22 - float), 38, circlePaint);
    canvas.drawCircle(Offset(w * 0.68, h * 0.48 + float * 0.7), 16, circlePaint);
  }

  @override
  bool shouldRepaint(covariant _OrganicHeaderPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.isDark != isDark;
  }
}
