import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/localization/app_translations.dart';
import '../../data/phc_repository.dart';

class AshaRegisterPatientDialog extends StatefulWidget {
  final String defaultVillage;

  const AshaRegisterPatientDialog({super.key, required this.defaultVillage});

  @override
  State<AshaRegisterPatientDialog> createState() => _AshaRegisterPatientDialogState();
}

class _AshaRegisterPatientDialogState extends State<AshaRegisterPatientDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _houseController = TextEditingController();
  final _guardianController = TextEditingController();
  final _phoneController = TextEditingController();
  final _abhaController = TextEditingController();
  final _notesController = TextEditingController();

  String _gender = 'Male';
  late String _village;

  @override
  void initState() {
    super.initState();
    final villages = PhcRepository().availableVillages;
    final fallback = villages.isNotEmpty ? villages.first : 'Majuli Cluster 1';
    if (widget.defaultVillage.isNotEmpty &&
        widget.defaultVillage != 'All Villages' &&
        villages.contains(widget.defaultVillage)) {
      _village = widget.defaultVillage;
    } else {
      _village = fallback;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _houseController.dispose();
    _guardianController.dispose();
    _phoneController.dispose();
    _abhaController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rawVillages = PhcRepository().availableVillages;
    final villages = rawVillages.isNotEmpty
        ? rawVillages
        : const ['Majuli Cluster 1', 'Majuli Cluster 2', 'Jorhat North', 'Jorhat South', 'Teok East', 'Titabor South'];
    final effectiveVillage = villages.contains(_village) ? _village : villages.first;
    final effectiveGender = const ['Male', 'Female', 'Other'].contains(_gender) ? _gender : 'Male';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Material(
        type: MaterialType.transparency,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 490, maxHeight: 650),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Column(
            children: [
              // Aesthetic Header Banner
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00796B), Color(0xFF004D40)],
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('add_elder_patient'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Gramin Elder Registration (ASHA Mode)',
                            style: TextStyle(color: Colors.white70, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Form Body
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Section 1: Basic Info
                        _buildSectionHeader('1. BASIC ELDER DETAILS', Icons.person_outline),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Elder Full Name *',
                            hintText: 'e.g. Bhaben Saikia',
                            prefixIcon: const Icon(Icons.badge_outlined, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter name' : null,
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _ageController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Age (60+) *',
                                  hintText: '72',
                                  prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                validator: (v) {
                                  if (v == null || v.isEmpty) return 'Enter age';
                                  final val = int.tryParse(v);
                                  if (val == null || val < 40) return 'Valid age';
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: effectiveGender,
                                decoration: InputDecoration(
                                  labelText: 'Gender',
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'Male', child: Text('Male')),
                                  DropdownMenuItem(value: 'Female', child: Text('Female')),
                                  DropdownMenuItem(value: 'Other', child: Text('Other')),
                                ],
                                onChanged: (v) => setState(() => _gender = v ?? 'Male'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Section 2: Location
                        _buildSectionHeader('2. LOCATION & HOUSEHOLD', Icons.location_on_outlined),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: effectiveVillage,
                          decoration: InputDecoration(
                            labelText: 'Village Cluster *',
                            prefixIcon: const Icon(Icons.holiday_village_outlined, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          items: villages.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                          onChanged: (v) => setState(() => _village = v ?? effectiveVillage),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _houseController,
                          decoration: InputDecoration(
                            labelText: 'House / Ward No.',
                            hintText: 'e.g. Ward 3, House #14',
                            prefixIcon: const Icon(Icons.home_outlined, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Section 3: Guardian
                        _buildSectionHeader('3. FAMILY GUARDIAN CONTACT', Icons.family_restroom),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _guardianController,
                                decoration: InputDecoration(
                                  labelText: 'Guardian Name',
                                  hintText: 'Son / Daughter',
                                  prefixIcon: const Icon(Icons.people_outline, size: 18),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _phoneController,
                                keyboardType: TextInputType.phone,
                                decoration: InputDecoration(
                                  labelText: 'Phone',
                                  hintText: '+91 987...',
                                  prefixIcon: const Icon(Icons.phone_outlined, size: 18),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Section 4: Health ID & Notes
                        _buildSectionHeader('4. ABHA ID & FIELD OBSERVATIONS', Icons.health_and_safety_outlined),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _abhaController,
                          decoration: InputDecoration(
                            labelText: 'ABHA Health ID (Optional)',
                            hintText: '14-digit ID (e.g. 14-8841-9204-1182)',
                            prefixIcon: const Icon(Icons.credit_card_outlined, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'Initial ASHA Observations',
                            hintText: 'Any memory slips, routine confusion, tremor...',
                            prefixIcon: const Icon(Icons.note_alt_outlined, size: 20),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Bottom Button Bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Colors.grey.shade200)),
                ),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState?.validate() ?? false) {
                          final safeAge = int.tryParse(_ageController.text.trim()) ?? 60;
                          PhcRepository().registerPatient(
                            name: _nameController.text.trim(),
                            age: safeAge,
                            gender: effectiveGender,
                            village: effectiveVillage,
                            houseNo: _houseController.text.trim(),
                            guardianName: _guardianController.text.trim(),
                            guardianPhone: _phoneController.text.trim(),
                            abhaId: _abhaController.text.trim(),
                            notes: _notesController.text.trim(),
                          );
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AppColors.primary,
                              content: Text('Elder ${_nameController.text.trim()} successfully registered! ✓'),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(context.tr('add_elder_patient'), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 14, color: AppColors.primary),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}
