import 'package:flutter/material.dart';

class BillPaymentScreen extends StatelessWidget {
  const BillPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('বিদ্যুৎ বিল পরিশোধ'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Column(
          children: [
            const Text(
              'বিল পরিশোধের ধরন বেছে নিন',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildBillTypeCard(
                    context,
                    title: 'Postpaid',
                    subtitle: 'মাসিক বিল',
                    icon: Icons.receipt_long,
                    color: const Color(0xFF3D5CFF),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _buildBillTypeCard(
                    context,
                    title: 'Prepaid',
                    subtitle: 'রিচার্জ',
                    icon: Icons.bolt,
                    color: const Color(0xFFFF7A00),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillTypeCard(
      BuildContext context, {
        required String title,
        required String subtitle,
        required IconData icon,
        required Color color,
      }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _showServiceUnavailableDialog(context),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }

  // সেবা বন্ধ থাকার ডায়ালগ - Postpaid/Prepaid যেকোনো একটায় ক্লিক করলে দেখাবে
  void _showServiceUnavailableDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          icon: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.info_outline,
              color: Colors.red,
              size: 36,
            ),
          ),
          title: const Text(
            'দুঃখিত!',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'আপাতত সেবাটি বন্ধ আছে। অনুগ্রহ করে পার্শ্ববর্তী ব্যাংক বা বিকাশ/নগদ/রকেট এ পরিশোধ করুন।',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.5, height: 1.5),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3D5CFF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('বুঝেছি'),
              ),
            ),
          ],
        );
      },
    );
  }
}