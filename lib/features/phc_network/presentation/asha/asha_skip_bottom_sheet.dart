import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../models/phc_patient_model.dart';
import '../../data/phc_repository.dart';

class AshaSkipBottomSheet extends StatefulWidget {
  final PhcPatientModel patient;

  const AshaSkipBottomSheet({super.key, required this.patient});

  @override
  State<AshaSkipBottomSheet> createState() => _AshaSkipBottomSheetState();
}

class _AshaSkipBottomSheetState extends State<AshaSkipBottomSheet> {
  String _selectedReason = 'not_home';

  final List<Map<String, String>> _reasons = [
    {
      'id': 'not_home',
      'icon': '🏠',
      'title': 'Ghar par nahi mile (Out of Home / Farm)',
      'subtitle': 'Elder was away at agricultural fields or neighboring house',
    },
    {
      'id': 'unwell',
      'icon': '😴',
      'title': 'Bimar hain / So rahe the (Unwell / Asleep)',
      'subtitle': 'Patient was resting or experiencing temporary discomfort',
    },
    {
      'id': 'flood_inaccessible',
      'icon': '🌧️',
      'title': 'Mausam / Baadh (Flood / Road Inaccessible)',
      'subtitle': 'Waterlogging or heavy rain prevented household approach',
    },
    {
      'id': 'refused',
      'icon': '❌',
      'title': 'Parikshan se inkaar (Refused Test)',
      'subtitle': 'Patient or family requested to reschedule for another day',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('⏩', style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Log Skipped Visit',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    Text(
                      widget.patient.name,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Select Reason for Not Conducting Screening:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 12),
          ..._reasons.map((r) {
            final isSelected = _selectedReason == r['id'];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.06)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.grey.shade200,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: ListTile(
                leading: Text(r['icon']!, style: const TextStyle(fontSize: 24)),
                title: Text(
                  r['title']!,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                subtitle: Text(
                  r['subtitle']!,
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
                trailing: Radio<String>(
                  value: r['id']!,
                  groupValue: _selectedReason,
                  activeColor: AppColors.primary,
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedReason = val);
                  },
                ),
                onTap: () => setState(() => _selectedReason = r['id']!),
              ),
            );
          }),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              PhcRepository().recordSkippedVisit(
                patientId: widget.patient.id,
                skipReason: _selectedReason,
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.warning,
                  content: Text(
                    'Skipped visit logged for ${widget.patient.name}. Reason will be sent to PHC.',
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Confirm & Save Skip Log',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
