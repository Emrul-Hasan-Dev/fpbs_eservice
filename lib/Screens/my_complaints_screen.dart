import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/app_footer.dart';
import '../core/common_app_bar.dart';
import '../providers/complaint_provider.dart';
import '../models/complaint_model.dart';
import 'complaint_details_screen.dart';

class MyComplaintsScreen extends StatefulWidget {
  const MyComplaintsScreen({super.key});

  @override
  State<MyComplaintsScreen> createState() => _MyComplaintsScreenState();
}

class _MyComplaintsScreenState extends State<MyComplaintsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ComplaintProvider>().fetchMyComplaints();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: const CommonAppBar(title: 'আমার অভিযোগসমূহ'),
      body: Consumer<ComplaintProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.complaints.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined,
                      size: 60, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    'কোনো অভিযোগ নেই',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                context.read<ComplaintProvider>().fetchMyComplaints(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.complaints.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final complaint = provider.complaints[index];
                return _complaintCard(context, complaint);
              },
            ),
          );
        },
      ),
      bottomNavigationBar: const AppFooter(),
    );
  }

  // ===== একটা অভিযোগের কার্ড বানানোর জন্য reusable widget =====
  Widget _complaintCard(BuildContext context, ComplaintModel complaint) {
    final statusColor = _statusColor(complaint.status);
    final statusBg = statusColor.withOpacity(0.12);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ComplaintDetailsScreen(complaint: complaint),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(14),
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
        child: Row(
          children: [
            // ছবি থাকলে thumbnail দেখাবে, না থাকলে icon
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: complaint.imageUrl != null
                  ? Image.network(
                complaint.imageUrl!,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _placeholderIcon(),
              )
                  : _placeholderIcon(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    complaint.complaintType,
                    style: const TextStyle(
                        fontSize: 14.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    complaint.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                    const TextStyle(fontSize: 12.5, color: Colors.black54),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateFormat('MMM dd, yyyy').format(complaint.createdAt),
                    style:
                    const TextStyle(fontSize: 11.5, color: Colors.black38),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _statusLabel(complaint.status),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderIcon() {
    return Container(
      width: 56,
      height: 56,
      color: const Color(0xFFE3ECFF),
      child: const Icon(Icons.report_problem_outlined,
          color: Color(0xFF3D5CFF)),
    );
  }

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
        return 'বাতিল';
      default:
        return 'পেন্ডিং';
    }
  }
}