import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class DoctorReportPreviewDialog extends StatelessWidget {
  final Map<String, dynamic> reportData;

  const DoctorReportPreviewDialog({super.key, required this.reportData});

  static void show(BuildContext context, Map<String, dynamic> reportData) {
    showDialog(
      context: context,
      builder: (ctx) => DoctorReportPreviewDialog(reportData: reportData),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = reportData['title'] as String;
    final subtitle = reportData['subtitle'] as String;
    final facilityCode = reportData['facilityCode'] as String;
    final hospital = reportData['hospital'] as String;
    final cmo = reportData['cmo'] as String;
    final period = reportData['period'] as String;
    final metrics = reportData['metrics'] as Map<String, dynamic>;
    final headers = reportData['headers'] as List<String>;
    final rows = reportData['rows'] as List<Map<String, dynamic>>;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 720),
        child: Column(
          children: [
            // Modal Top Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
              child: Row(
                children: [
                  const Icon(Icons.picture_as_pdf_rounded, color: Colors.red, size: 24),
                  const SizedBox(width: 8),
                  const Text('Clinical Report Preview', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Printable Document Canvas
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Official Header
                      Center(
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.teal.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.teal.shade200),
                              ),
                              child: const Text(
                                'GOVERNMENT OF ASSAM • HEALTH & FAMILY WELFARE',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF004D40), letterSpacing: 0.5),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Divider(thickness: 1.2),

                      // Facility Details Grid
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildDocRow('Hospital / PHC:', hospital),
                                _buildDocRow('Facility Code:', '$facilityCode (NMC Reg)'),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildDocRow('Supervising CMO:', cmo),
                                _buildDocRow('Report Period:', period),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Summary Metrics Cards
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('EXECUTIVE SUMMARY METRICS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: metrics.entries.map((e) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: Text(
                                    '${e.key}: ${e.value}',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Detailed Table
                      const Text('DETAILED ROSTER TELEMETRY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 0.5)),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: 16,
                          headingRowHeight: 34,
                          dataRowMinHeight: 36,
                          dataRowMaxHeight: 44,
                          headingRowColor: WidgetStateProperty.all(AppColors.primary.withValues(alpha: 0.08)),
                          columns: headers.map((h) => DataColumn(label: Text(h, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppColors.primaryDark)))).toList(),
                          rows: rows.map((r) {
                            final cells = r.values.map((val) {
                              return DataCell(
                                Text(
                                  val.toString(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: val.toString() == 'SEVERE' || val.toString() == 'Approved'
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    color: val.toString() == 'SEVERE'
                                        ? Colors.red
                                        : val.toString() == 'NORMAL' || val.toString() == 'Approved'
                                            ? Colors.teal
                                            : Colors.black87,
                                  ),
                                ),
                              );
                            }).toList();
                            return DataRow(cells: cells);
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Signoff Footer
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Generated via NeuroVerse Telemetry Engine', style: TextStyle(fontSize: 10, color: Colors.grey)),
                              Text('MoHFW / MDoNER SIH-26003 Edition', style: TextStyle(fontSize: 10, color: Colors.grey)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                width: 100,
                                height: 1,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 4),
                              const Text('Authorized CMO Stamp', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Actions
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: AppColors.primary,
                            content: Text('Report exported to PDF & saved to local storage! 📄'),
                          ),
                        );
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Export PDF'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: AppColors.primary,
                            content: Text('Dispatching clinical report to District Health Officer (Jorhat)! 📨'),
                          ),
                        );
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: const Text('Share Report'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  Widget _buildDocRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 11, color: Colors.black87),
          children: [
            TextSpan(text: '$label ', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
            TextSpan(text: val),
          ],
        ),
      ),
    );
  }
}
