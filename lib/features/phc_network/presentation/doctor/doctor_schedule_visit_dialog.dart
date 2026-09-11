import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../data/phc_repository.dart';

class DoctorScheduleVisitDialog extends StatefulWidget {
  const DoctorScheduleVisitDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => const DoctorScheduleVisitDialog(),
    );
  }

  @override
  State<DoctorScheduleVisitDialog> createState() => _DoctorScheduleVisitDialogState();
}

class _DoctorScheduleVisitDialogState extends State<DoctorScheduleVisitDialog> {
  String _selectedVillage = '';
  final TextEditingController _customVillageController = TextEditingController();
  bool _isCustomVillage = false;

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  final Set<String> _selectedAshaIds = {};
  bool _dividePatientsEqually = true;

  @override
  void initState() {
    super.initState();
    final repo = PhcRepository();
    final villages = repo.availableVillages;
    if (villages.isNotEmpty) {
      _selectedVillage = villages.first;
    } else {
      _isCustomVillage = true;
    }

    // Default select first approved ASHA
    if (repo.approvedAshaWorkers.isNotEmpty) {
      _selectedAshaIds.add(repo.approvedAshaWorkers.first.id);
    }
  }

  @override
  void dispose() {
    _customVillageController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.primaryDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = PhcRepository();
    final approvedAshas = repo.approvedAshaWorkers;
    final villages = repo.availableVillages;
    final activeVillageName = _isCustomVillage ? _customVillageController.text.trim() : _selectedVillage;
    final villagePatients = repo.getPatientsByVillage(activeVillageName);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Schedule Field Drive',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Assign Village & Distribute Patients',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 1. Village Selector / Input
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '1. SELECT VILLAGE CLUSTER',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5),
                  ),
                  if (villages.isNotEmpty)
                    GestureDetector(
                      onTap: () => setState(() => _isCustomVillage = !_isCustomVillage),
                      child: Text(
                        _isCustomVillage ? 'Choose Existing' : '+ Enter New',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              if (_isCustomVillage || villages.isEmpty) ...[
                TextField(
                  controller: _customVillageController,
                  decoration: InputDecoration(
                    hintText: 'Enter village cluster name...',
                    prefixIcon: const Icon(Icons.location_city_rounded, size: 20, color: AppColors.primary),
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade300)),
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: villages.contains(_selectedVillage) ? _selectedVillage : villages.first,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.primary),
                      items: villages.map((v) {
                        final count = repo.getPatientsByVillage(v).length;
                        return DropdownMenuItem(
                          value: v,
                          child: Text(
                            '$v ($count Elders)',
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedVillage = val);
                      },
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // 2. Drive Date Picker
              const Text('2. SCHEDULE DRIVE DATE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
              const SizedBox(height: 6),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event_available_rounded, color: AppColors.primary, size: 20),
                      const SizedBox(width: 10),
                      Text(
                        '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('Change Date', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3. Assign ASHA Workers (Multiple checkboxes)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('3. ASSIGN ASHA WORKERS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
                  Text(
                    '${_selectedAshaIds.length} Selected',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (approvedAshas.isEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'No approved ASHA workers yet. Approve pending ASHA workers in Care Team tab first.',
                          style: TextStyle(fontSize: 11.5, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Column(
                    children: approvedAshas.map((asha) {
                      final isChecked = _selectedAshaIds.contains(asha.id);
                      return CheckboxListTile(
                        dense: true,
                        activeColor: AppColors.primary,
                        title: Text(asha.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                        subtitle: Text('${asha.villageCluster.isNotEmpty ? asha.villageCluster : "Assigned"} • ${asha.phone}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        value: isChecked,
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedAshaIds.add(asha.id);
                            } else {
                              if (_selectedAshaIds.length > 1) {
                                _selectedAshaIds.remove(asha.id);
                              }
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 14),

              // 4. Divide Patients Switch (User's specific requirement!)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.teal.shade50.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.teal.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.splitscreen_rounded, color: Color(0xFF004D40), size: 20),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Divide Patients Equally (50-50 Split)',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF004D40)),
                          ),
                        ),
                        Switch.adaptive(
                          value: _dividePatientsEqually,
                          activeThumbColor: AppColors.primary,
                          onChanged: (val) => setState(() => _dividePatientsEqually = val),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _selectedAshaIds.length > 1 && _dividePatientsEqually
                          ? 'Total ${villagePatients.length} elders in $activeVillageName will be distributed equally among ${_selectedAshaIds.length} selected ASHA workers.'
                          : 'All assigned patients in $activeVillageName will report under the selected field worker.',
                      style: const TextStyle(fontSize: 11, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Confirm Button
              ElevatedButton.icon(
                onPressed: () {
                  final targetVillage = _isCustomVillage
                      ? _customVillageController.text.trim()
                      : _selectedVillage.trim();

                  if (targetVillage.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter or select a village!')),
                    );
                    return;
                  }

                  if (_selectedAshaIds.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please select at least 1 ASHA worker!')),
                    );
                    return;
                  }

                  repo.scheduleVillageDrive(
                    village: targetVillage,
                    date: _selectedDate,
                    ashaIds: _selectedAshaIds.toList(),
                    divideEqually: _dividePatientsEqually,
                  );

                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.primary,
                      content: Text('Drive scheduled for $targetVillage on ${_selectedDate.day}/${_selectedDate.month}! Patients assigned.'),
                    ),
                  );
                },
                icon: const Icon(Icons.assignment_turned_in_rounded, size: 18),
                label: const Text('Confirm & Assign Field Drive', style: TextStyle(fontWeight: FontWeight.bold)),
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
      ),
    );
  }
}
