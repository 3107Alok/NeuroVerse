import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../models/phc_patient_model.dart';
import '../../data/phc_repository.dart';
import 'asha_screening_dialog.dart';
import 'asha_skip_bottom_sheet.dart';

class PatientDetailScreen extends StatefulWidget {
  final PhcPatientModel patient;

  const PatientDetailScreen({super.key, required this.patient});

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  late PhcPatientModel _patient;

  @override
  void initState() {
    super.initState();
    _patient = widget.patient;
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
                    const Expanded(
                      child: Text(
                        'Edit Elder Details',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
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
                            labelText: 'Elder Full Name',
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
                                  labelText: 'Age',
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
                                  labelText: 'Gender',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'Male', child: Text('Male')),
                                  DropdownMenuItem(value: 'Female', child: Text('Female')),
                                  DropdownMenuItem(value: 'Other', child: Text('Other')),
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
                            labelText: 'House / Ward No.',
                            prefixIcon: const Icon(Icons.home_outlined, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: guardianController,
                          decoration: InputDecoration(
                            labelText: 'Guardian Name (Son / Daughter)',
                            prefixIcon: const Icon(Icons.family_restroom, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'Guardian Phone Number',
                            prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: abhaController,
                          decoration: InputDecoration(
                            labelText: 'ABHA Health ID',
                            prefixIcon: const Icon(Icons.health_and_safety_outlined, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: notesController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'Field Observation Notes',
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
                        content: Text('Details for ${_patient.name} updated successfully! ✓'),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold)),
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
    final isCritical = _patient.isCriticalDecline || _patient.riskLevel == 'severe_decline';
    final isVisited = _patient.status == 'visited_today';

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Patient Details'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimaryLight,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            tooltip: 'Edit Patient',
            onPressed: _showEditPatientDialog,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Hero Profile Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isCritical ? Colors.red.shade300 : Colors.grey.shade200,
                  width: isCritical ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                        child: Text(
                          _patient.name[0],
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _patient.name,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${_patient.age} Years • ${_patient.gender} • ${_patient.village}',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _patient.houseNo,
                              style: const TextStyle(fontSize: 11, color: Colors.black54),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Score Banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isCritical
                          ? Colors.red.shade50
                          : (isVisited ? Colors.green.shade50 : AppColors.primary.withValues(alpha: 0.06)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildMetricCol('Latest Score', '${_patient.latestScore} / 10',
                            isCritical ? Colors.red : AppColors.primary),
                        _buildMetricCol('Baseline', '${_patient.baselineScore} / 10', Colors.black87),
                        _buildMetricCol(
                          'Status',
                          isCritical
                              ? '🔴 High Risk'
                              : (_patient.riskLevel == 'mci_warning' ? '🟡 MCI Watch' : '🟢 Stable'),
                          isCritical ? Colors.red : Colors.green.shade800,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Guardian & Contact Details Card
            _buildSectionCard(
              title: 'Family & Guardian Contact',
              icon: Icons.family_restroom,
              children: [
                _buildInfoRow('Guardian Name', _patient.guardianName.isNotEmpty ? _patient.guardianName : 'Not added'),
                _buildInfoRow('Contact Number', _patient.guardianPhone.isNotEmpty ? _patient.guardianPhone : 'Not added'),
                _buildInfoRow('ABHA Health ID', _patient.abhaId.isNotEmpty ? _patient.abhaId : '14-Digit Pending'),
              ],
            ),
            const SizedBox(height: 14),

            // Clinical & Field Notes Card
            _buildSectionCard(
              title: 'ASHA Field Observations & History',
              icon: Icons.medical_information_outlined,
              children: [
                _buildInfoRow(
                  'Last Screened Date',
                  '${_patient.lastScreenedDate.day}/${_patient.lastScreenedDate.month}/${_patient.lastScreenedDate.year}',
                ),
                _buildInfoRow(
                  'Visit Status Today',
                  _patient.status == 'visited_today'
                      ? '✓ Visited & Screened'
                      : (_patient.status == 'skipped_today'
                          ? '⏩ Skipped (${_patient.skipReason ?? "Logged"})'
                          : 'Due for Visit'),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Observation Notes:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black54),
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(
                    _patient.notes.isNotEmpty
                        ? _patient.notes
                        : 'No abnormal cognitive slip noted yet. Daily routine orientation is stable.',
                    style: const TextStyle(fontSize: 12, height: 1.4, color: Colors.black87),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Bottom Action Buttons
            Row(
              children: [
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
                    icon: const Icon(Icons.fast_forward_rounded, size: 16),
                    label: const Text('Skip Visit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey.shade700,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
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
                    icon: const Icon(Icons.play_circle_fill_rounded, size: 20),
                    label: Text(isVisited ? 'Dubara Khel Shuru' : 'Gramin Khel Shuru'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCol(String label, String val, Color color) {
    return Column(
      children: [
        Text(val, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Divider(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
