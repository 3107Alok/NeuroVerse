import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import '../../../../providers/app_provider.dart';
import 'edit_profile_screen.dart';

class PatientProfileTab extends StatefulWidget {
  const PatientProfileTab({super.key});

  @override
  State<PatientProfileTab> createState() => _PatientProfileTabState();
}

class _PatientProfileTabState extends State<PatientProfileTab> {
  void _openEditProfile(BuildContext context, {String? linkedCaregiverName, Map<String, dynamic>? currentFirestoreData}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          linkedCaregiverName: linkedCaregiverName,
          currentFirestoreData: currentFirestoreData,
        ),
      ),
    );
  }

  void _openEditProfileSheet(BuildContext context, {String? linkedCaregiverName, Map<String, dynamic>? currentFirestoreData}) {
    _openEditProfile(context, linkedCaregiverName: linkedCaregiverName, currentFirestoreData: currentFirestoreData);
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
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Top Header: Warm title and refined Edit button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'My Profile',
                                  style: theme.textTheme.displayLarge?.copyWith(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : const Color(0xFF1B3B36),
                                    letterSpacing: -0.2,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Personal details & care connection',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: isDark ? Colors.white60 : const Color(0xFF4A6B63),
                                  ),
                                ),
                              ],
                            ),
                            TextButton.icon(
                              onPressed: () => _openEditProfileSheet(
                                context,
                                linkedCaregiverName: autoCaregiverName,
                                currentFirestoreData: userData,
                              ),
                              icon: const Icon(Icons.mode_edit_outline_rounded, size: 16, color: Color(0xFF00796B)),
                              label: const Text(
                                'Edit Profile',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.5,
                                  color: Color(0xFF00796B),
                                ),
                              ),
                              style: TextButton.styleFrom(
                                backgroundColor: const Color(0xFF00796B).withValues(alpha: 0.08),
                                side: BorderSide(
                                  color: const Color(0xFF00796B).withValues(alpha: 0.25),
                                  width: 1.2,
                                ),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // Hero Avatar & Identification Card (Modern, calm, elderly-friendly)
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1B2422) : Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: isDark ? const Color(0xFF2B3A36) : const Color(0xFFE2ECE8),
                              width: 1.2,
                            ),
                            boxShadow: isDark
                                ? null
                                : [
                                    BoxShadow(
                                      color: const Color(0xFF00796B).withValues(alpha: 0.05),
                                      blurRadius: 16,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 62,
                                height: 62,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF00796B), Color(0xFF004D40)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF00796B).withValues(alpha: 0.25),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    name.isNotEmpty ? name[0].toUpperCase() : 'P',
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: TextStyle(
                                        fontSize: 18.5,
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? Colors.white : const Color(0xFF1B3B36),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      user?.email ?? 'No email associated',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: isDark ? Colors.white70 : const Color(0xFF4A6B63),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF00796B).withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: const Color(0xFF00796B).withValues(alpha: 0.18),
                                          width: 1,
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.verified_user_rounded, size: 12.5, color: Color(0xFF00796B)),
                                          SizedBox(width: 5),
                                          Text(
                                            'Active Patient Account',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF00796B),
                                              letterSpacing: 0.2,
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

                        // Caregiver Linked Status Card (Highlights verified link)
                        if (autoCaregiverName != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF13261C) : const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isDark ? const Color(0xFF1E4631) : const Color(0xFFBBF7D0),
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF1E4631) : const Color(0xFFDCFCE7),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.volunteer_activism_rounded,
                                    color: Color(0xFF16A34A),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Row(
                                        children: [
                                          Text(
                                            'Linked Caregiver',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF16A34A),
                                            ),
                                          ),
                                          SizedBox(width: 4),
                                          Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 13),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        autoCaregiverName,
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.bold,
                                          color: isDark ? Colors.white : const Color(0xFF14532D),
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        'Daily activity & cognitive wellness actively syncing.',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: isDark ? Colors.white60 : const Color(0xFF166534),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Connect Code Card
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1B2422) : Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: isDark ? const Color(0xFF2B3A36) : const Color(0xFFE2ECE8),
                              width: 1.2,
                            ),
                            boxShadow: isDark
                                ? null
                                : [
                                    BoxShadow(
                                      color: const Color(0xFF00796B).withValues(alpha: 0.04),
                                      blurRadius: 14,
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
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF00796B).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.qr_code_2_rounded, size: 19, color: Color(0xFF00796B)),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Caregiver Connect Code',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: isDark ? Colors.white : const Color(0xFF1B3B36),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Share this code with your family member or caregiver so they can monitor your progress from their app.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: isDark ? Colors.white60 : const Color(0xFF4A6B63),
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF141C1A) : const Color(0xFFF4F8F6),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFF00796B).withValues(alpha: 0.22),
                                    width: 1.2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      shareCode,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        color: Color(0xFF00796B),
                                        fontSize: 19,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 3,
                                      ),
                                    ),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(10),
                                      onTap: () {
                                        Clipboard.setData(ClipboardData(text: shareCode));
                                        HapticFeedback.lightImpact();
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: const Row(
                                              children: [
                                                Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                                                SizedBox(width: 8),
                                                Text('Connect code copied to clipboard! 📋'),
                                              ],
                                            ),
                                            backgroundColor: const Color(0xFF00796B),
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF00796B).withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: const Color(0xFF00796B).withValues(alpha: 0.25),
                                            width: 1,
                                          ),
                                        ),
                                        child: const Row(
                                          children: [
                                            Icon(Icons.copy_rounded, size: 14, color: Color(0xFF00796B)),
                                            SizedBox(width: 5),
                                            Text(
                                              'Copy Code',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF00796B),
                                              ),
                                            ),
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
                            color: isDark ? const Color(0xFF1B2422) : Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: isDark ? const Color(0xFF2B3A36) : const Color(0xFFE2ECE8),
                              width: 1.2,
                            ),
                            boxShadow: isDark
                                ? null
                                : [
                                    BoxShadow(
                                      color: const Color(0xFF00796B).withValues(alpha: 0.04),
                                      blurRadius: 14,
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
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF00796B).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.badge_outlined, size: 19, color: Color(0xFF00796B)),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Personal Details',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white : const Color(0xFF1B3B36),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _buildDetailRow(
                                icon: Icons.email_outlined,
                                iconColor: const Color(0xFF4F46E5),
                                label: 'Email',
                                value: user?.email ?? 'Not set',
                              ),
                              const Divider(height: 22),
                              _buildDetailRow(
                                icon: Icons.cake_outlined,
                                iconColor: const Color(0xFFE11D48),
                                label: 'Age',
                                value: age.isNotEmpty && age != 'Not set' ? '$age years' : 'Not set',
                              ),
                              const Divider(height: 22),
                              _buildDetailRow(
                                icon: Icons.people_outline_rounded,
                                iconColor: const Color(0xFF0284C7),
                                label: 'Gender',
                                value: gender,
                              ),
                              const Divider(height: 22),
                              _buildDetailRow(
                                icon: Icons.translate_rounded,
                                iconColor: const Color(0xFF059669),
                                label: 'Language',
                                value: language,
                              ),
                              const Divider(height: 22),
                              _buildDetailRow(
                                icon: Icons.shield_outlined,
                                iconColor: autoCaregiverName != null ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                                label: 'Caretaker',
                                value: effectiveCaretaker,
                                valueColor: autoCaregiverName != null
                                    ? const Color(0xFF16A34A)
                                    : (isDark ? Colors.white : const Color(0xFF1B3B36)),
                                trailing: autoCaregiverName != null
                                    ? Container(
                                        margin: const EdgeInsets.only(left: 6),
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: isDark ? const Color(0xFF1E4631) : const Color(0xFFDCFCE7),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'Linked',
                                              style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF16A34A),
                                              ),
                                            ),
                                            SizedBox(width: 3),
                                            Icon(Icons.check_circle_rounded, size: 11, color: Color(0xFF16A34A)),
                                          ],
                                        ),
                                      )
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Clear Progress Data Button
                        OutlinedButton.icon(
                          onPressed: () async {
                            final appProvider = context.read<AppProvider>();
                            final messenger = ScaffoldMessenger.of(context);
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                title: const Row(
                                  children: [
                                    Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 24),
                                    SizedBox(width: 8),
                                    Text('Clear Progress?'),
                                  ],
                                ),
                                content: const Text(
                                  'This will delete your local game score history stored on this device. Your account and caregiver connection will remain safe.',
                                  style: TextStyle(fontSize: 14, height: 1.35),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFDC2626),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    child: const Text('Clear', style: TextStyle(fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) {
                              await appProvider.clearProgress();
                              messenger.showSnackBar(
                                SnackBar(
                                  content: const Text('Local progress data cleared successfully.'),
                                  backgroundColor: const Color(0xFF00796B),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFDC2626), size: 19),
                          label: const Text(
                            'Clear Local Progress',
                            style: TextStyle(
                              color: Color(0xFFDC2626),
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 48),
                            backgroundColor: isDark ? const Color(0xFF1F1414) : const Color(0xFFFEF2F2),
                            side: BorderSide(
                              color: isDark ? const Color(0xFF5A2525) : const Color(0xFFFECACA),
                              width: 1.2,
                            ),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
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
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 14),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: isDark ? Colors.white70 : const Color(0xFF4A6B63),
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.bold,
            color: valueColor ?? (isDark ? Colors.white : const Color(0xFF1B3B36)),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

