import 'package:flutter/material.dart';
import 'package:fpbs_eservice/Screens/profile_screen.dart';
import 'package:fpbs_eservice/Screens/terms_screen.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../core/app_language.dart';
import '../core/notice_provide.dart';
import '../providers/user_provider.dart';
import '../providers/complaint_provider.dart';

import 'report_complaint_screen.dart';
import 'my_complaints_screen.dart';
import 'notices_screen.dart';
import 'emergency_contact_screen.dart';

import 'bill_payment_screen.dart';
import 'usage_history_screen.dart';
import 'tariff_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const _HomeContent(),
    const MyComplaintsScreen(),
    const NoticesScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().fetchUserData();
      context.read<ComplaintProvider>().fetchComplaintCounts();
      context.read<NoticeProvider>().fetchNotices();
    });
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // *** FIX: ValueListenableBuilder দিয়ে পুরো Scaffold wrap করা হয়েছে
    // যাতে ভাষা পরিবর্তন হলে BottomNavigationBar-এর label গুলোও বদলায় ***
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguage,
      builder: (context, lang, _) {
        return Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _onTabTapped,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.blue,
            unselectedItemColor: Colors.grey,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home),
                label: AppStrings.get('nav_home'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.description_outlined),
                label: AppStrings.get('nav_complaints'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.article_outlined),
                label: AppStrings.get('nav_notices'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person_outline),
                label: AppStrings.get('nav_profile'),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ================= HOME TAB CONTENT =================
class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    // *** FIX: পুরো _HomeContent কে ValueListenableBuilder দিয়ে wrap করা হয়েছে
    // যাতে appLanguage.value পরিবর্তন হলে এই widget সম্পূর্ণ rebuild হয়
    // এবং AppStrings.get() দিয়ে নেওয়া সব text নতুন ভাষায় দেখায় ***
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguage,
      builder: (context, lang, _) {
        return SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              await context.read<UserProvider>().fetchUserData();
              await context.read<ComplaintProvider>().fetchComplaintCounts();
              await context.read<NoticeProvider>().fetchNotices();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopBar(context, lang),
                  const SizedBox(height: 18),
                  _buildBannerCard(),
                  const SizedBox(height: 22),

                  _buildActionGrid(context),
                  const SizedBox(height: 26),

                  Text(
                    AppStrings.get('home_section_billing'),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildBillingServicesSection(context),
                  const SizedBox(height: 24),

                  Text(
                    AppStrings.get('home_section_overview'),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildOverviewCards(),
                  const SizedBox(height: 24),

                  Text(
                    AppStrings.get('home_section_notice'),
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildLatestNotice(context),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------- Top bar ----------
  Widget _buildTopBar(BuildContext context, AppLanguage lang) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getGreeting(),
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 2),
                userProvider.isLoading
                    ? const SizedBox(
                  width: 100,
                  height: 18,
                  child: LinearProgressIndicator(),
                )
                    : Text(
                  userProvider.userName.isEmpty
                      ? AppStrings.get('home_user_fallback')
                      : userProvider.userName,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Row(
              children: [
                // ✅ Language Toggle Button
                GestureDetector(
                  onTap: () {
                    appLanguage.value = lang == AppLanguage.bn
                        ? AppLanguage.en
                        : AppLanguage.bn;
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3ECFF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      lang == AppLanguage.bn ? 'EN' : 'বাং',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF3D5CFF),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),

                // Notification icon
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined, size: 26),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const NoticesScreen()),
                        );
                      },
                    ),
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppStrings.get('greeting_morning');
    if (hour < 17) return AppStrings.get('greeting_afternoon');
    return AppStrings.get('greeting_evening');
  }

  // ---------- Banner card ----------
  Widget _buildBannerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.get('home_banner_title'),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.get('home_banner_subtitle'),
                  style: const TextStyle(fontSize: 13, color: Colors.black54),
                ),
              ],
            ),
          ),
          Image.asset(
            'assets/images/electrician.png',
            height: 80,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.electrical_services,
                  size: 60, color: Colors.orange);
            },
          ),
        ],
      ),
    );
  }

  // ---------- মূল ৪টা Action Grid ----------
  Widget _buildActionGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 14,
      mainAxisSpacing: 14,
      childAspectRatio: 1.2,
      children: [
        _actionCard(
          icon: Icons.report_problem_outlined,
          label: AppStrings.get('action_report_complaint'),
          bgColor: const Color(0xFFFCE4F1),
          iconColor: const Color(0xFFE91E8C),
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ReportComplaintScreen()));
          },
        ),
        _actionCard(
          icon: Icons.assignment_outlined,
          label: AppStrings.get('action_my_complaints'),
          bgColor: const Color(0xFFFFF3DE),
          iconColor: const Color(0xFFFFA726),
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const MyComplaintsScreen()));
          },
        ),
        _actionCard(
          icon: Icons.description_outlined,
          label: AppStrings.get('action_notices'),
          bgColor: const Color(0xFFE3ECFF),
          iconColor: const Color(0xFF3D5CFF),
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const NoticesScreen()));
          },
        ),
        _actionCard(
          icon: Icons.phone_in_talk_outlined,
          label: AppStrings.get('action_emergency'),
          bgColor: const Color(0xFFFFE3E3),
          iconColor: const Color(0xFFFF4D4D),
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const EmergencyContactScreen()));
          },
        ),
      ],
    );
  }

  Widget _buildBillingServicesSection(BuildContext context) {
    return Column(
      children: [
        _wideServiceCard(
          context,
          icon: Icons.payments_outlined,
          title: AppStrings.get('billing_pay_title'),
          subtitle: AppStrings.get('billing_pay_subtitle'),
          bgColor: const Color(0xFFE8F8EE),
          iconColor: const Color(0xFF1FAE57),
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const BillPaymentScreen()));
          },
        ),
        const SizedBox(height: 12),
        _wideServiceCard(
          context,
          icon: Icons.show_chart,
          title: AppStrings.get('billing_usage_title'),
          subtitle: AppStrings.get('billing_usage_subtitle'),
          bgColor: const Color(0xFFEFE8FF),
          iconColor: const Color(0xFF7B3FF2),
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const UsageHistoryScreen()));
          },
        ),
        const SizedBox(height: 12),
        _wideServiceCard(
          context,
          icon: Icons.list_alt,
          title: AppStrings.get('billing_tariff_title'),
          subtitle: AppStrings.get('billing_tariff_subtitle'),
          bgColor: const Color(0xFFFFF3DE),
          iconColor: const Color(0xFFFFA726),
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const TariffScreen()));
          },
        ),
        const SizedBox(height: 12),
        _wideServiceCard(
          context,
          icon: Icons.gavel_outlined,
          title: AppStrings.get('billing_terms_title'),
          subtitle: AppStrings.get('billing_terms_subtitle'),
          bgColor: const Color(0xFFE3ECFF),
          iconColor: const Color(0xFF3D5CFF),
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const TermsScreen()));
          },
        ),
      ],
    );
  }

  Widget _wideServiceCard(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        required Color bgColor,
        required Color iconColor,
        required VoidCallback onTap,
      }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: Colors.black54)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.black26),
          ],
        ),
      ),
    );
  }

  Widget _actionCard({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 10),
            // ✅ Fix: maxLines ও overflow যোগ করা হয়েছে
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13, // 13.5 → 13
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
  // ---------- Overview ----------
  Widget _buildOverviewCards() {
    return Consumer<ComplaintProvider>(
      builder: (context, complaintProvider, _) {
        return Row(
          children: [
            Expanded(
              child: _overviewCard(
                title: AppStrings.get('overview_pending'),
                count: complaintProvider.pendingCount,
                bgColor: const Color(0xFFFFF1E0),
                textColor: const Color(0xFFFF7A00),
                isLoading: complaintProvider.isLoading,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _overviewCard(
                title: AppStrings.get('overview_resolved'),
                count: complaintProvider.resolvedCount,
                bgColor: const Color(0xFFE3F7E9),
                textColor: const Color(0xFF1FAE57),
                isLoading: complaintProvider.isLoading,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _overviewCard({
    required String title,
    required int count,
    required Color bgColor,
    required Color textColor,
    required bool isLoading,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      decoration:
      BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
                fontSize: 12.5,
                color: textColor.withOpacity(0.9),
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          isLoading
              ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
                strokeWidth: 2, color: textColor),
          )
              : Text(
            '$count',
            style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor),
          ),
        ],
      ),
    );
  }

  // ---------- Latest Notice ----------
  Widget _buildLatestNotice(BuildContext context) {
    return Consumer<NoticeProvider>(
      builder: (context, noticeProvider, _) {
        if (noticeProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final notice = noticeProvider.latestNotice;

        if (notice == null) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                    color: Colors.grey.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 3)),
              ],
            ),
            child: Text(
              AppStrings.get('home_no_notice'),
              style: const TextStyle(color: Colors.grey),
            ),
          );
        }

        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            Navigator.push(context,
                MaterialPageRoute(builder: (_) => const NoticesScreen()));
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
                    offset: const Offset(0, 3)),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: const Color(0xFFE3ECFF),
                      borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.bolt,
                      color: Color(0xFF3D5CFF), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(notice.title,
                          style: const TextStyle(
                              fontSize: 14.5, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(
                        notice.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12.5, color: Colors.black54),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${notice.startTime} - ${notice.endTime}, ${DateFormat('MMM dd, yyyy').format(notice.date)}',
                        style: const TextStyle(
                            fontSize: 11.5, color: Colors.black38),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}