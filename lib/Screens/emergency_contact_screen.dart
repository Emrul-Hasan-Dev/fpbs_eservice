import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_footer.dart';
import '../core/common_app_bar.dart';
import '../core/app_language.dart';
import '../models/emergency_contact_model.dart';

class EmergencyContactScreen extends StatefulWidget {
  const EmergencyContactScreen({super.key});

  @override
  State<EmergencyContactScreen> createState() =>
      _EmergencyContactScreenState();
}

class _EmergencyContactScreenState extends State<EmergencyContactScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<EmergencyContact> _filteredContacts = List.from(allContacts);
  String _searchQuery = '';

  // =====================================================================
  // Firebase যোগ করার সময় এই মেথড দিয়ে Firestore থেকে ডেটা আনুন:
  // Future<void> _loadFromFirestore() async {
  //   final snapshot = await FirebaseFirestore.instance
  //       .collection('emergency_contacts')
  //       .get();
  //   setState(() {
  //     _allContacts = snapshot.docs
  //         .map((doc) => EmergencyContact.fromFirestore(doc.data()))
  //         .toList();
  //     _filteredContacts = List.from(_allContacts);
  //   });
  // }
  // =====================================================================

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  // সার্চ পরিবর্তন হলে ফিল্টার করা হচ্ছে
  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _filteredContacts = List.from(allContacts);
      } else {
        _filteredContacts = allContacts.where((contact) {
          return contact.officeNameBn.toLowerCase().contains(query) ||
              contact.officeNameEn.toLowerCase().contains(query) ||
              contact.zoneNameBn.toLowerCase().contains(query) ||
              contact.zoneNameEn.toLowerCase().contains(query) ||
              contact.phoneNumber.contains(query);
        }).toList();
      }
    });
  }

  // ফোন কল করার ফাংশন
  Future<void> _callNumber(String phoneNumber) async {
    final Uri uri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.get('emergency_call_failed')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // জোন অনুযায়ী কন্টাক্ট গ্রুপ করা
  Map<String, List<EmergencyContact>> _groupByZone(
      List<EmergencyContact> contacts, bool isBn) {
    final Map<String, List<EmergencyContact>> grouped = {};
    for (final contact in contacts) {
      final zone = isBn ? contact.zoneNameBn : contact.zoneNameEn;
      grouped.putIfAbsent(zone, () => []).add(contact);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguage,
      builder: (context, lang, _) {
        final isBn = lang == AppLanguage.bn;
        final grouped = _groupByZone(_filteredContacts, isBn);

        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),
          appBar: CommonAppBar(
            title: AppStrings.get('emergency_contact_title'),
          ),
          body: Column(
            children: [
              // ===== সার্চ বার =====
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: AppStrings.get('emergency_search_hint'),
                    hintStyle: const TextStyle(
                        fontSize: 13.5, color: Colors.black38),
                    prefixIcon: const Icon(Icons.search, color: Colors.black38),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.black38),
                      onPressed: () {
                        _searchController.clear();
                      },
                    )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF5F6FA),
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: Color(0xFF3D5CFF), width: 1.4),
                    ),
                  ),
                ),
              ),

              // ===== রেজাল্ট কাউন্ট =====
              if (_searchQuery.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  color: const Color(0xFFEAF2FF),
                  child: Text(
                    '${_filteredContacts.length} ${AppStrings.get('emergency_result_found')}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFF3D5CFF),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

              // ===== কন্টাক্ট লিস্ট =====
              Expanded(
                child: _filteredContacts.isEmpty
                    ? _buildEmptyState(isBn)
                    : _searchQuery.isNotEmpty
                    ? _buildFlatList(isBn) // সার্চে flat list দেখাবে
                    : _buildGroupedList(grouped, isBn), // স্বাভাবিকে grouped
              ),
            ],
          ),
          bottomNavigationBar: const AppFooter(),
        );
      },
    );
  }

  // ===== গ্রুপ করা লিস্ট (জোন অনুযায়ী) =====
  Widget _buildGroupedList(
      Map<String, List<EmergencyContact>> grouped, bool isBn) {
    final zones = grouped.keys.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: zones.length,
      itemBuilder: (context, index) {
        final zone = zones[index];
        final contacts = grouped[zone]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // জোন হেডার
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 18,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3D5CFF),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      zone,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // কন্টাক্ট কার্ড গুলো
            ...contacts
                .map((contact) => _buildContactCard(contact, isBn, ''))
                .toList(),

            const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  // ===== ফ্ল্যাট লিস্ট (সার্চ রেজাল্টে) =====
  Widget _buildFlatList(bool isBn) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredContacts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        return _buildContactCard(_filteredContacts[index], isBn, _searchQuery);
      },
    );
  }

  // ===== একটা কন্টাক্ট কার্ড =====
  Widget _buildContactCard(
      EmergencyContact contact, bool isBn, String query) {
    final officeName = isBn ? contact.officeNameBn : contact.officeNameEn;
    final zoneName = isBn ? contact.zoneNameBn : contact.zoneNameEn;

    return Container(
      padding: const EdgeInsets.all(14),
      margin: const EdgeInsets.only(bottom: 2),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // আইকন
          Container(
            padding: const EdgeInsets.all(11),
            decoration: const BoxDecoration(
              color: Color(0xFFFFE3E3),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.support_agent,
              color: Color(0xFFFF4D4D),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),

          // অফিসের নাম ও নাম্বার
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // অফিসের নাম (সার্চ query হাইলাইট করা হচ্ছে)
                _highlightText(officeName, query),
                const SizedBox(height: 3),

                // জোন ট্যাগ (সার্চ মোডে দেখাবে)
                // *** FIX: zone tag কে Wrap দিয়ে রাখা হয়েছে যাতে
                // লম্বা zone নামে horizontal overflow না হয় ***
                if (query.isNotEmpty)
                  Wrap(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF2FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          zoneName,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF3D5CFF),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),

                // ফোন নাম্বার — ক্লিক করলে কল যাবে
                // *** FIX: Row এর ভেতরে Text/RichText কে Flexible দিয়ে wrap করা হয়েছে,
                // যাতে লম্বা নাম্বার বা ছোট স্ক্রিনে overflow না হয় ***
                GestureDetector(
                  onTap: () => _callNumber(contact.phoneNumber),
                  child: Row(
                    children: [
                      const Icon(Icons.phone_outlined,
                          size: 13, color: Color(0xFF1FAE57)),
                      const SizedBox(width: 4),
                      Flexible(
                        child: _highlightText(
                          contact.phoneNumber,
                          query,
                          baseStyle: const TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF1FAE57),
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // কল বাটন
          InkWell(
            onTap: () => _callNumber(contact.phoneNumber),
            borderRadius: BorderRadius.circular(30),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xFF1FAE57),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.call, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  // ===== সার্চ query অনুযায়ী টেক্সট হাইলাইট করা =====
  // *** FIX: overflow ও softWrap সেট করা হয়েছে যাতে লম্বা টেক্সট ellipsis দিয়ে কাটে, overflow না করে ***
  Widget _highlightText(
      String text,
      String query, {
        TextStyle? baseStyle,
      }) {
    final defaultStyle = baseStyle ??
        const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: Color(0xFF1A1A2E),
        );

    if (query.isEmpty) {
      return Text(
        text,
        style: defaultStyle,
        overflow: TextOverflow.ellipsis,
        softWrap: true,
      );
    }

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final int matchIndex = lowerText.indexOf(lowerQuery);

    if (matchIndex < 0) {
      return Text(
        text,
        style: defaultStyle,
        overflow: TextOverflow.ellipsis,
        softWrap: true,
      );
    }

    return RichText(
      overflow: TextOverflow.ellipsis,
      softWrap: true,
      text: TextSpan(
        children: [
          TextSpan(
            text: text.substring(0, matchIndex),
            style: defaultStyle,
          ),
          TextSpan(
            text: text.substring(matchIndex, matchIndex + query.length),
            style: defaultStyle.copyWith(
              backgroundColor: const Color(0xFFFFEB3B).withOpacity(0.6),
              color: const Color(0xFF1A1A2E),
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(
            text: text.substring(matchIndex + query.length),
            style: defaultStyle,
          ),
        ],
      ),
    );
  }

  // ===== কিছু না পাওয়া গেলে =====
  Widget _buildEmptyState(bool isBn) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_outlined,
              size: 60, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            AppStrings.get('emergency_no_result'),
            style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
          ),
          const SizedBox(height: 6),
          Text(
            '"$_searchQuery"',
            style: const TextStyle(
                color: Color(0xFF3D5CFF), fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}