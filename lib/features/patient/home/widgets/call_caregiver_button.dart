import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/services/emergency_sos_service.dart';
import '../../../../data/local/hive_service.dart';
import '../../../../providers/app_provider.dart';

class CallCaregiverButton extends StatelessWidget {
  const CallCaregiverButton({super.key});

  String _getCaregiverPhone(BuildContext context) {
    try {
      final profile = HiveService().getUserProfile();
      final phone = (profile?['caregiverPhone'] ?? profile?['guardianPhone'] ?? '').toString().trim();
      if (phone.isNotEmpty) return phone;

      final contacts = EmergencySosService().getEmergencyContacts();
      if (contacts.isNotEmpty) return contacts.first;
    } catch (_) {}
    return '';
  }

  String _getCaregiverLabel(BuildContext context) {
    try {
      final appProvider = context.read<AppProvider>();
      final profile = HiveService().getUserProfile();
      final name = (profile?['caretakerName'] ?? appProvider.caretakerName ?? '').toString().trim();
      if (name.isNotEmpty) return 'Call $name';
    } catch (_) {}
    return 'Call Caregiver';
  }

  Future<void> _dialCaregiver(BuildContext context) async {
    final phone = _getCaregiverPhone(context);

    if (phone.isNotEmpty) {
      final uri = Uri.parse('tel:$phone');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri);
      }
    } else {
      _showSetPhoneDialog(context);
    }
  }

  void _showSetPhoneDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.phone_in_talk_rounded, color: Color(0xFF059669)),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Caregiver Phone',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your caregiver\'s phone number for 1-tap instant dialing:',
              style: TextStyle(fontSize: 13.5, height: 1.35),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.phone_rounded, color: Color(0xFF059669)),
                hintText: '+91 98765 43210',
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF059669),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              final newPhone = controller.text.trim();
              if (newPhone.isNotEmpty) {
                try {
                  final hive = HiveService();
                  final profile = hive.getUserProfile() ?? {};
                  profile['caregiverPhone'] = newPhone;
                  await hive.saveUserProfile(profile);
                  await EmergencySosService().addEmergencyContact(newPhone);
                } catch (_) {}

                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Caregiver number saved: $newPhone'),
                      backgroundColor: const Color(0xFF059669),
                    ),
                  );
                }
              }
            },
            child: const Text('Save & Dial'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final phone = _getCaregiverPhone(context);
    final label = _getCaregiverLabel(context);

    return InkWell(
      onTap: () => _dialCaregiver(context),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F2922) : const Color(0xFFECFDF5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? const Color(0xFF047857).withValues(alpha: 0.4)
                : const Color(0xFFA7F3D0),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF064E3B) : const Color(0xFFD1FAE5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.phone_in_talk_rounded,
                color: Color(0xFF059669),
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      label,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isDark ? const Color(0xFF6EE7B7) : const Color(0xFF065F46),
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      phone.isNotEmpty ? phone : 'Tap to Call',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white60 : const Color(0xFF047857),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
