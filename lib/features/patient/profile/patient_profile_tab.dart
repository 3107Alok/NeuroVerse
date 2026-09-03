import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import '../../../../providers/app_provider.dart';
import '../../../../data/local/hive_service.dart' as app_hive;

class PatientProfileTab extends StatefulWidget {
  const PatientProfileTab({super.key});

  @override
  State<PatientProfileTab> createState() => _PatientProfileTabState();
}

class _PatientProfileTabState extends State<PatientProfileTab> {
  void _openEditProfileSheet(BuildContext context, {String? linkedCaregiverName, Map<String, dynamic>? currentFirestoreData}) {
    final provider = context.read<AppProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final initialName = (provider.userName != null && provider.userName!.trim().isNotEmpty)
        ? provider.userName!
        : (currentFirestoreData?['name']?.toString() ?? '');

    final initialAge = (provider.userAge != null && provider.userAge!.trim().isNotEmpty)
        ? provider.userAge!
        : (currentFirestoreData?['age']?.toString() ?? '');

    final initialCaretaker = (provider.caretakerName != null && provider.caretakerName!.trim().isNotEmpty)
        ? provider.caretakerName!
        : (currentFirestoreData?['caretakerName']?.toString() ?? '');

    final rawGender = (provider.userGender != null && provider.userGender!.trim().isNotEmpty)
        ? provider.userGender!.trim()
        : (currentFirestoreData?['gender']?.toString().trim() ?? 'Male');

    // Strict normalization to avoid DropdownButton assertion crash
    String selectedGender = 'Male';
    if (rawGender.toLowerCase() == 'female') {
      selectedGender = 'Female';
    } else if (rawGender.toLowerCase() == 'other') {
      selectedGender = 'Other';
    } else {
      selectedGender = 'Male';
    }

    final nameController = TextEditingController(text: initialName);
    final ageController = TextEditingController(text: initialAge);
    final caretakerController = TextEditingController(text: initialCaretaker);
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                      // Drag Handle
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
                      
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Edit Profile',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, color: isDark ? Colors.white70 : Colors.grey),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Name Field
                      Text('Full Name', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: isDark ? Colors.white70 : Colors.black54)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: nameController,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                        decoration: InputDecoration(
                          hintText: 'Enter full name',
                          hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey.shade500),
                          prefixIcon: const Icon(Icons.person_outline),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          filled: true,
                          fillColor: isDark ? Colors.white10 : Colors.grey.shade50,
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Please enter your name' : null,
                      ),
                      const SizedBox(height: 16),

                      // Age Field
                      Text('Age', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: isDark ? Colors.white70 : Colors.black54)),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: ageController,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                        decoration: InputDecoration(
                          hintText: 'Enter age',
                          hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey.shade500),
                          prefixIcon: const Icon(Icons.cake_outlined),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          filled: true,
                          fillColor: isDark ? Colors.white10 : Colors.grey.shade50,
                        ),
                        validator: (v) => v == null || v.trim().isEmpty ? 'Please enter age' : null,
                      ),
                      const SizedBox(height: 16),

                      // Gender Field
                      Text('Gender', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: isDark ? Colors.white70 : Colors.black54)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: ['Male', 'Female', 'Other'].contains(selectedGender) ? selectedGender : 'Male',
                        dropdownColor: isDark ? const Color(0xFF262626) : Colors.white,
                        style: TextStyle(fontSize: 15, color: isDark ? Colors.white : Colors.black87),
                        items: ['Male', 'Female', 'Other'].map((String v) {
                          return DropdownMenuItem<String>(
                            value: v,
                            child: Text(v, style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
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
                          fillColor: isDark ? Colors.white10 : Colors.grey.shade50,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Caretaker Field (Auto-fetched if linked, else editable)
                      if (linkedCaregiverName != null && linkedCaregiverName.isNotEmpty) ...[
                        Text('Caretaker', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: isDark ? Colors.white70 : Colors.black54)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.green.shade200),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_rounded, color: Colors.green, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(linkedCaregiverName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
                                    const Text('Auto-synced from linked caregiver account', style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                      ] else ...[
                        Text('Caretaker', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: isDark ? Colors.white70 : Colors.black54)),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: caretakerController,
                          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                          decoration: InputDecoration(
                            hintText: 'Enter caretaker name',
                            hintStyle: TextStyle(color: isDark ? Colors.white38 : Colors.grey.shade500),
                            prefixIcon: const Icon(Icons.shield_outlined),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                            filled: true,
                            fillColor: isDark ? Colors.white10 : Colors.grey.shade50,
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],

                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (formKey.currentState!.validate()) {
                              final updatedName = nameController.text.trim();
                              final updatedAge = ageController.text.trim();
                              final updatedCaretaker = (linkedCaregiverName != null && linkedCaregiverName.isNotEmpty)
                                  ? linkedCaregiverName
                                  : caretakerController.text.trim();

                              provider.setUserProfile(
                                updatedName,
                                updatedAge,
                                selectedGender,
                                provider.userLanguage ?? 'English',
                                caretakerName: updatedCaretaker,
                              );

                              // Save locally to Hive safely
                              try {
                                final hive = context.read<app_hive.HiveService>();
                                await hive.saveUserProfile({
                                  'name': updatedName,
                                  'age': updatedAge,
                                  'gender': selectedGender,
                                  'language': provider.userLanguage ?? 'English',
                                  'role': 'patient',
                                  'caretakerName': updatedCaretaker,
                                });
                              } catch (e) {
                                debugPrint("Error saving to Hive: $e");
                              }

                              // Sync to Firestore safely
                              try {
                                final uid = FirebaseAuth.instance.currentUser?.uid;
                                if (uid != null) {
                                  await FirebaseFirestore.instance.collection('users').doc(uid).set({
                                    'name': updatedName,
                                    'age': updatedAge,
                                    'gender': selectedGender,
                                    'caretakerName': updatedCaretaker,
                                  }, SetOptions(merge: true));
                                }
                              } catch (e) {
                                debugPrint("Error saving to Firestore: $e");
                              }

                              if (ctx.mounted) {
                                Navigator.pop(ctx);
                              }
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Profile updated successfully! ✨'),
                                    backgroundColor: Color(0xFF00796B),
                                  ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00796B),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Save Changes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? 'Unknown ID';
    final provider = context.watch<AppProvider>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, userSnapshot) {
        final userData = userSnapshot.data?.data() as Map<String, dynamic>?;
        final shareCode = userData?['shareCode'] ?? '---';
        final caregiverId = userData?['linkedCaregiverId'];

        final pName = provider.userName?.trim();
        final pAge = provider.userAge?.trim();
        final pGender = provider.userGender?.trim();
        final pLang = provider.userLanguage?.trim();

        final fName = userData?['name']?.toString().trim();
        final fAge = userData?['age']?.toString().trim();
        final fGender = userData?['gender']?.toString().trim();
        final fLang = userData?['language']?.toString().trim();

        final name = (pName != null && pName.isNotEmpty)
            ? pName
            : (fName != null && fName.isNotEmpty ? fName : 'Patient');

        final age = (pAge != null && pAge.isNotEmpty)
            ? pAge
            : (fAge != null && fAge.isNotEmpty ? fAge : 'Not set');

        final rawG = (pGender != null && pGender.isNotEmpty)
            ? pGender
            : (fGender != null && fGender.isNotEmpty ? fGender : '');

        final gender = rawG.isNotEmpty
            ? (rawG[0].toUpperCase() + rawG.substring(1).toLowerCase())
            : 'Not set';

        final language = (pLang != null && pLang.isNotEmpty)
            ? pLang
            : (fLang != null && fLang.isNotEmpty ? fLang : 'English');

        return StreamBuilder<DocumentSnapshot?>(
          stream: caregiverId != null
              ? FirebaseFirestore.instance.collection('users').doc(caregiverId).snapshots()
              : Stream.value(null),
          builder: (context, cgSnapshot) {
            final cgData = cgSnapshot.data?.data() as Map<String, dynamic>?;
            final autoCaregiverName = cgData?['name'];

            // Determine caretaker name: prioritize auto-fetched caregiver, then provider fallback
            final effectiveCaretaker = autoCaregiverName ?? (provider.caretakerName != null && provider.caretakerName!.isNotEmpty ? provider.caretakerName! : 'Not linked yet');

            // Keep AppProvider in sync if loaded empty
            if ((pGender == null || pGender.isEmpty) && fGender != null && fGender.isNotEmpty) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                provider.setUserProfile(name, age, gender, language, caretakerName: effectiveCaretaker);
              });
            }

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Profile',
                          style: theme.textTheme.displayLarge?.copyWith(fontSize: 26, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                        ),
                        TextButton.icon(
                          onPressed: () => _openEditProfileSheet(context, linkedCaregiverName: autoCaregiverName, currentFirestoreData: userData),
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

                    // Hero Avatar & Identification Card (Compact & Sleek)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [const Color(0xFF1B2A2B), const Color(0xFF1E1E1E)]
                              : [const Color(0xFF00796B).withOpacity(0.08), Colors.white],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF00796B).withOpacity(0.2)),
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
                            radius: 24,
                            backgroundColor: const Color(0xFF00796B),
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : 'P',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  user?.email ?? 'No email',
                                  style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.grey.shade600),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF00796B).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Icon(Icons.accessibility_new_rounded, size: 12, color: Color(0xFF00796B)),
                                      SizedBox(width: 4),
                                      Text(
                                        'Patient Account',
                                        style: TextStyle(
                                          fontSize: 10.5,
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
                    const SizedBox(height: 12),

                    // Caregiver Linked Status Card (Compact if linked)
                    if (autoCaregiverName != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.green.shade100,
                              child: const Icon(Icons.volunteer_activism_rounded, color: Colors.green, size: 18),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Linked Caregiver', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green)),
                                  const SizedBox(height: 1),
                                  Text(autoCaregiverName, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            const Icon(Icons.verified_rounded, color: Colors.green, size: 20),
                          ],
                        ),
                      ),

                    // Connect Code Box
                    Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
                        boxShadow: [
                          BoxShadow(color: Colors.grey.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.qr_code_rounded, size: 20, color: const Color(0xFF00796B)),
                              const SizedBox(width: 8),
                              Text('Connect Code', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isDark ? Colors.white : Colors.black87)),
                              const Spacer(),
                              Text(
                                'Share with Caregiver',
                                style: TextStyle(fontSize: 11, color: isDark ? Colors.white60 : Colors.grey.shade500, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white10 : Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  shareCode,
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    color: Color(0xFF00796B),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 2,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    Clipboard.setData(ClipboardData(text: shareCode));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Code copied to clipboard! 📋')),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF00796B).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: const [
                                        Icon(Icons.copy_rounded, size: 14, color: Color(0xFF00796B)),
                                        SizedBox(width: 4),
                                        Text('Copy', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF00796B))),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Aesthetic Personal Details Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: theme.cardColor,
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
                          _buildDetailRow(
                            icon: Icons.email_outlined,
                            iconColor: Colors.indigo,
                            label: 'Email',
                            value: user?.email ?? 'Not set',
                          ),
                          const Divider(height: 24),
                          _buildDetailRow(
                            icon: Icons.cake_outlined,
                            iconColor: Colors.pink,
                            label: 'Age',
                            value: age.isNotEmpty && age != 'Not set' ? '$age years' : 'Not set',
                          ),
                          const Divider(height: 24),
                          _buildDetailRow(
                            icon: Icons.people_outline,
                            iconColor: Colors.blue,
                            label: 'Gender',
                            value: gender,
                          ),
                          const Divider(height: 24),
                          _buildDetailRow(
                            icon: Icons.language_rounded,
                            iconColor: Colors.teal,
                            label: 'Language',
                            value: language,
                          ),
                          const Divider(height: 24),
                          _buildDetailRow(
                            icon: Icons.shield_outlined,
                            iconColor: autoCaregiverName != null ? Colors.green : Colors.amber.shade800,
                            label: 'Caretaker',
                            value: effectiveCaretaker,
                            valueColor: autoCaregiverName != null ? Colors.green.shade700 : (isDark ? Colors.white : Colors.black87),
                            trailing: autoCaregiverName != null
                                ? Container(
                                    margin: const EdgeInsets.only(left: 6),
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade100,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text('Linked 🟢', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green)),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Clear Progress Button
                    OutlinedButton.icon(
                      onPressed: () async {
                        final appProvider = context.read<AppProvider>();
                        final messenger = ScaffoldMessenger.of(context);
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            title: const Text('Clear Progress Data?'),
                            content: const Text('This will delete all your local game history from this device.'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Clear', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await appProvider.clearProgress();
                          messenger.showSnackBar(const SnackBar(content: Text('Local progress cleared.')));
                        }
                      },
                      icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                      label: const Text('Clear Local Progress', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 48),
                        side: BorderSide(color: Colors.red.shade200),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    Color? valueColor,
    Widget? trailing,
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
        Text(
          value,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: valueColor ?? (isDark ? Colors.white : Colors.black87)),
        ),
        if (trailing != null) trailing,
      ],
    );
  }
}
