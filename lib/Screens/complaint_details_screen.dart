import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/app_footer.dart';
import '../core/common_app_bar.dart';
import '../models/complaint_model.dart';
import '../providers/complaint_provider.dart';

class ComplaintDetailsScreen extends StatelessWidget {
  final ComplaintModel complaint;

  const ComplaintDetailsScreen({super.key, required this.complaint});

  Color _statusColor(String status) {
    switch (status) {
      case 'resolved':
        return const Color(0xFF1FAE57);
      case 'cancelled':
        return Colors.grey;
      default:
        return const Color(0xFFFF7A00);
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'resolved':
        return 'সমাধান হয়েছে';
      case 'cancelled':
        return 'বাতিল করা হয়েছে';
      default:
        return 'পেন্ডিং';
    }
  }

  // Cancel করার আগে নিশ্চিত হওয়ার ডায়ালগ
  void _confirmCancel(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('অভিযোগ বাতিল করবেন?'),
          content: const Text('এই অভিযোগটি বাতিল করলে আর ফিরিয়ে আনা যাবে না।'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('না'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final success = await context
                    .read<ComplaintProvider>()
                    .cancelComplaint(complaint.id);

                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext); // ডায়ালগ বন্ধ

                if (success) {
                  Navigator.pop(context); // ডিটেইলস স্ক্রিন থেকে ফিরে যাওয়া
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('অভিযোগ বাতিল করা হয়েছে'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('বাতিল করতে সমস্যা হয়েছে'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text('হ্যাঁ, বাতিল করুন'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(complaint.status);
    final canCancel = complaint.status == 'pending';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: const CommonAppBar(title: 'অভিযোগের বিস্তারিত'),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // ছবি থাকলে উপরে বড় করে দেখাবে
          if (complaint.imageUrl != null) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                complaint.imageUrl!,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 200,
                  color: const Color(0xFFE3ECFF),
                  child: const Icon(Icons.image_not_supported_outlined,
                      size: 40),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        complaint.complaintType,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _statusLabel(complaint.status),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _detailRow(Icons.numbers, 'একাউন্ট নম্বর', complaint.accountNumber),
                const Divider(height: 24),
                _detailRow(
                    Icons.location_on_outlined, 'ঠিকানা', complaint.address),
                const Divider(height: 24),
                _detailRow(Icons.description_outlined, 'বিবরণ',
                    complaint.description),
                const Divider(height: 24),
                _detailRow(
                  Icons.calendar_today_outlined,
                  'জমা দেওয়ার তারিখ',
                  DateFormat('MMM dd, yyyy - hh:mm a')
                      .format(complaint.createdAt),
                ),
              ],
            ),
          ),

          // শুধু pending অবস্থায় Cancel বাটন দেখাবে
          if (canCancel) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => _confirmCancel(context),
                icon: const Icon(Icons.cancel_outlined),
                label: const Text('অভিযোগ বাতিল করুন'),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.black45),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 12, color: Colors.black45)),
              const SizedBox(height: 4),
              Text(value,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }
}