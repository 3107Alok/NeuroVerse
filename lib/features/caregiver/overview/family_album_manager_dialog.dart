import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/models/family_member_model.dart';
import '../../../../data/local/hive_service.dart';
import '../../../../core/localization/app_translations.dart';
import '../../../../core/utils/indic_transliteration.dart';
import '../../../../providers/app_provider.dart';

class FamilyAlbumManagerDialog extends StatefulWidget {
  final String patientId;
  final String patientName;

  const FamilyAlbumManagerDialog({
    super.key,
    required this.patientId,
    required this.patientName,
  });

  @override
  State<FamilyAlbumManagerDialog> createState() => _FamilyAlbumManagerDialogState();
}

class _FamilyAlbumManagerDialogState extends State<FamilyAlbumManagerDialog> {
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  final List<Map<String, String>> _relationPresets = [
    {'key': 'rel_son', 'label': 'Son'},
    {'key': 'rel_daughter', 'label': 'Daughter'},
    {'key': 'rel_wife', 'label': 'Wife'},
    {'key': 'rel_husband', 'label': 'Husband'},
    {'key': 'rel_grandson', 'label': 'Grandson'},
    {'key': 'rel_granddaughter', 'label': 'Granddaughter'},
    {'key': 'rel_brother', 'label': 'Brother'},
    {'key': 'rel_sister', 'label': 'Sister'},
    {'key': 'rel_mother', 'label': 'Mother'},
    {'key': 'rel_father', 'label': 'Father'},
    {'key': 'rel_friend', 'label': 'Friend'},
    {'key': 'rel_caregiver', 'label': 'Caregiver'},
  ];

  Future<void> _showAddMemberSheet() async {
    final nameController = TextEditingController();
    String selectedRelationKey = 'rel_son';
    String selectedRelation = 'Son';
    String? customRelation;
    String? pickedBase64;
    Uint8List? previewBytes;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final theme = Theme.of(context);
            final isDark = theme.brightness == Brightness.dark;

            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                left: 20,
                right: 20,
                top: 20,
              ),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E2829) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 16, offset: Offset(0, -4)),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header handle
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF00796B).withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add_a_photo_rounded, color: Color(0xFF00796B), size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            context.tr('add_family_photo'),
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Photo Picker Box
                    GestureDetector(
                      onTap: () async {
                        try {
                          final XFile? image = await _picker.pickImage(
                            source: ImageSource.gallery,
                            maxWidth: 500,
                            maxHeight: 500,
                            imageQuality: 80,
                          );
                          if (image != null) {
                            final bytes = await image.readAsBytes();
                            final base64String = base64Encode(bytes);
                            setSheetState(() {
                              previewBytes = bytes;
                              pickedBase64 = base64String;
                            });
                          }
                        } catch (e) {
                          debugPrint("Image pick error: $e");
                        }
                      },
                      child: Container(
                        height: 160,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white10 : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: previewBytes != null
                                ? const Color(0xFF00796B)
                                : (isDark ? Colors.white24 : Colors.grey.shade300),
                            width: previewBytes != null ? 2.5 : 1.5,
                          ),
                        ),
                        child: previewBytes != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Stack(
                                  children: [
                                    Positioned.fill(
                                      child: Image.memory(previewBytes!, fit: BoxFit.cover),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.edit, color: Colors.white, size: 18),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.photo_library_rounded, size: 40, color: Colors.grey.shade500),
                                  const SizedBox(height: 8),
                                  Text(
                                    "Tap to choose photo from gallery",
                                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Family member or close friend's face",
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Name input
                    TextField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) => setSheetState(() {}),
                      decoration: InputDecoration(
                        labelText: context.tr('enter_person_name'),
                        prefixIcon: const Icon(Icons.person_outline_rounded, color: Color(0xFF00796B)),
                        filled: true,
                        fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade50,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    if (nameController.text.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Builder(builder: (ctx) {
                        final appProv = context.read<AppProvider>();
                        final userLang = appProv.userLanguage ?? 'hi';
                        final transliterated = IndicTransliteration.transliterate(
                            nameController.text.trim(), userLang);
                        if (transliterated != nameController.text.trim()) {
                          return Padding(
                            padding: const EdgeInsets.only(left: 4, top: 2),
                            child: Row(
                              children: [
                                const Icon(Icons.translate_rounded,
                                    size: 15, color: Color(0xFF00796B)),
                                const SizedBox(width: 6),
                                Text(
                                  "Patient will see: $transliterated",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF00796B),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      }),
                    ],
                    const SizedBox(height: 14),

                    // Relation selection
                    Text(
                      context.tr('choose_relation'),
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _relationPresets.map((r) {
                        final isSelected = selectedRelationKey == r['key'];
                        final label = context.tr(r['key']!);
                        return ChoiceChip(
                          label: Text(label),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setSheetState(() {
                                selectedRelationKey = r['key']!;
                                selectedRelation = r['label']!;
                                customRelation = null;
                              });
                            }
                          },
                          selectedColor: const Color(0xFF00796B).withValues(alpha: 0.2),
                          backgroundColor: isDark ? Colors.white10 : Colors.grey.shade100,
                          labelStyle: TextStyle(
                            color: isSelected ? const Color(0xFF00796B) : (isDark ? Colors.white70 : Colors.black87),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    // Save Button
                    SizedBox(
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: (pickedBase64 == null || nameController.text.trim().isEmpty)
                            ? null
                            : () async {
                                final memberName = nameController.text.trim();
                                final memberRelation = customRelation ?? selectedRelation;
                                final memberId = const Uuid().v4();

                                final newMember = FamilyMember(
                                  id: memberId,
                                  name: memberName,
                                  relation: memberRelation,
                                  relationKey: selectedRelationKey,
                                  imageBase64: pickedBase64!,
                                  isDefaultAsset: false,
                                  createdAt: DateTime.now(),
                                );

                                Navigator.of(sheetContext).pop();
                                await _saveMemberToCloudAndLocal(newMember);
                              },
                        icon: const Icon(Icons.check_circle_rounded),
                        label: const Text("Save to Patient's Album", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00796B),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _saveMemberToCloudAndLocal(FamilyMember member) async {
    setState(() {
      _isUploading = true;
    });

    try {
      // 1. Save to Firestore under patient's subcollection
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.patientId)
          .collection('face_recall_members')
          .doc(member.id)
          .set(member.toMap());

      // 2. Cache in local Hive
      if (mounted) {
        final hive = context.read<HiveService>();
        final currentMembers = hive.getFamilyMembers().where((m) => !m.isDefaultAsset).toList();
        currentMembers.removeWhere((m) => m.id == member.id);
        currentMembers.add(member);
        await hive.saveFamilyMembers(currentMembers);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white),
                const SizedBox(width: 8),
                Text("${member.name} (${member.relation}) added successfully!"),
              ],
            ),
            backgroundColor: const Color(0xFF00796B),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      debugPrint("Error saving family member: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error saving photo: $e"),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  Future<void> _deleteMember(String memberId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Delete Photo?"),
        content: const Text("Are you sure you want to remove this family member photo?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () => Navigator.pop(c, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.patientId)
          .collection('face_recall_members')
          .doc(memberId)
          .delete();

      if (mounted) {
        final hive = context.read<HiveService>();
        final current = hive.getFamilyMembers().where((m) => !m.isDefaultAsset).toList();
        current.removeWhere((m) => m.id == memberId);
        await hive.saveFamilyMembers(current);
      }
    } catch (e) {
      debugPrint("Delete member error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: isDark ? const Color(0xFF1E2829) : Colors.white,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 680),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title Bar
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD97706).withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.people_alt_rounded, color: Color(0xFFD97706), size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('family_album_title'),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        "${widget.patientName}'s personalized faces",
                        style: TextStyle(fontSize: 13, color: isDark ? Colors.white60 : Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const Divider(height: 24),

            // Live Stream of Custom Family Members
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(widget.patientId)
                    .collection('face_recall_members')
                    .orderBy('createdAt', descending: false)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data?.docs ?? [];
                  final customMembers = docs
                      .map((d) => FamilyMember.fromMap(d.data() as Map<String, dynamic>))
                      .toList();

                  // If custom photos exist, sync them to Hive immediately for patient offline use
                  if (customMembers.isNotEmpty) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        context.read<HiveService>().saveFamilyMembers(customMembers);
                      }
                    });
                  }

                  final hasCustom = customMembers.isNotEmpty;
                  final displayList = hasCustom ? customMembers : FamilyMember.getDefaultDemoMembers();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Info Banner
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: hasCustom
                              ? const Color(0xFF00796B).withValues(alpha: 0.1)
                              : Colors.amber.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: hasCustom
                                ? const Color(0xFF00796B).withValues(alpha: 0.3)
                                : Colors.amber.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              hasCustom ? Icons.verified_user_rounded : Icons.info_outline_rounded,
                              size: 18,
                              color: hasCustom ? const Color(0xFF00796B) : Colors.amber.shade800,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                hasCustom
                                    ? "${customMembers.length} personalized photos active"
                                    : "Default demo family active. Add photos below to personalize!",
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: hasCustom ? const Color(0xFF00796B) : Colors.amber.shade900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Grid of Family Cards
                      Expanded(
                        child: GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.88,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: displayList.length,
                          itemBuilder: (context, index) {
                            final member = displayList[index];
                            final isCustom = !member.isDefaultAsset;

                            return Container(
                              decoration: BoxDecoration(
                                color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isDark ? Colors.white12 : Colors.grey.shade200,
                                ),
                              ),
                              child: Stack(
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      // Image
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                          child: isCustom
                                              ? Image.memory(
                                                  base64Decode(member.imageBase64),
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) => const Center(
                                                    child: Icon(Icons.person, size: 40, color: Colors.grey),
                                                  ),
                                                )
                                              : Image.asset(
                                                  member.imageBase64,
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                      ),

                                      // Label details
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              member.name,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Container(
                                              margin: const EdgeInsets.only(top: 2),
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF00796B).withValues(alpha: 0.12),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                member.relationKey.isNotEmpty
                                                    ? context.tr(member.relationKey)
                                                    : member.relation,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF00796B),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  // Delete button for custom uploaded photos
                                  if (isCustom)
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: GestureDetector(
                                        onTap: () => _deleteMember(member.id),
                                        child: Container(
                                          padding: const EdgeInsets.all(4),
                                          decoration: const BoxDecoration(
                                            color: Colors.black54,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.delete_outline, size: 16, color: Colors.white),
                                        ),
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
                },
              ),
            ),
            const SizedBox(height: 14),

            // Bottom Add Button
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isUploading ? null : _showAddMemberSheet,
                icon: const Icon(Icons.add_photo_alternate_rounded),
                label: const Text(
                  "Add Family / Friend Photo",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00796B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
