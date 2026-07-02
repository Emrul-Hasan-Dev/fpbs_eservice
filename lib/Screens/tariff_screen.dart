import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/app_footer.dart';
import '../core/common_app_bar.dart';
import '../core/app_language.dart';

// =====================================================================
// TARIFF SLAB MODEL
// প্রতিটা ধাপের জন্য: শুরু ইউনিট, শেষ ইউনিট, রেট
// maxUnit = null মানে কোনো সীমা নেই (শেষ স্ল্যাব)
// =====================================================================
class TariffSlab {
  final String nameBn;
  final String nameEn;
  final int minUnit;
  final int? maxUnit; // null = unlimited (শেষ ধাপ)
  final double rate;

  const TariffSlab({
    required this.nameBn,
    required this.nameEn,
    required this.minUnit,
    this.maxUnit,
    required this.rate,
  });

  // এই স্ল্যাবে কত ইউনিট পড়ে তা হিসাব করে
  int slabUnits(double totalUnits) {
    final int total = totalUnits.floor();
    if (total < minUnit) return 0;
    final int start = minUnit;
    final int end = maxUnit != null ? maxUnit! : total;
    final int applicable = total.clamp(start, end);
    return applicable - start + 1;
  }
}

// =====================================================================
// RESIDENTIAL SLABS (গৃহস্থালি — ধাপে ধাপে হিসাব)
// ছবির বর্তমান দাম কলামের তথ্য
// =====================================================================
const List<TariffSlab> _residentialSlabs = [
  TariffSlab(nameBn: 'লাইফ লাইন (১–৫০ ইউনিট)', nameEn: 'Life Line (1–50 Units)', minUnit: 1, maxUnit: 50, rate: 3.94),
  TariffSlab(nameBn: 'প্রথম ধাপ (১–৭৫ ইউনিট)', nameEn: 'Step 1 (1–75 Units)', minUnit: 1, maxUnit: 75, rate: 4.40),
  TariffSlab(nameBn: 'দ্বিতীয় ধাপ (৭৬–২০০ ইউনিট)', nameEn: 'Step 2 (76–200 Units)', minUnit: 76, maxUnit: 200, rate: 6.01),
  TariffSlab(nameBn: 'তৃতীয় ধাপ (২০১–৩০০ ইউনিট)', nameEn: 'Step 3 (201–300 Units)', minUnit: 201, maxUnit: 300, rate: 6.30),
  TariffSlab(nameBn: 'চতুর্থ ধাপ (৩০১–৪০০ ইউনিট)', nameEn: 'Step 4 (301–400 Units)', minUnit: 301, maxUnit: 400, rate: 6.66),
  TariffSlab(nameBn: 'পঞ্চম ধাপ (৪০১–৬০০ ইউনিট)', nameEn: 'Step 5 (401–600 Units)', minUnit: 401, maxUnit: 600, rate: 10.88),
  TariffSlab(nameBn: 'ষষ্ঠ ধাপ (৬০০+ ইউনিট)', nameEn: 'Step 6 (600+ Units)', minUnit: 601, maxUnit: null, rate: 12.03),
];

// =====================================================================
// FLAT RATE CATEGORIES (একক রেট — ফ্ল্যাট)
// =====================================================================
class FlatCategory {
  final String nameBn;
  final String nameEn;
  final double rate;

  const FlatCategory({
    required this.nameBn,
    required this.nameEn,
    required this.rate,
  });
}

const List<FlatCategory> _flatCategories = [
  FlatCategory(nameBn: 'কৃষি (সেচ)', nameEn: 'Agriculture (Irrigation)', rate: 4.37),
  FlatCategory(nameBn: 'শিক্ষা, ধর্মীয়, দাতব্য ও হাসপাতাল', nameEn: 'Education, Religious, Charity & Hospital', rate: 6.32),
  FlatCategory(nameBn: 'রাস্তার বাতি এবং পানির পাম্প', nameEn: 'Street Light & Water Pump', rate: 6.09),
  FlatCategory(nameBn: 'ক্ষুদ্র শিল্প (ফ্ল্যাট)', nameEn: 'Small Industry (Flat)', rate: 8.96),
  FlatCategory(nameBn: 'নির্মাণ শিল্প', nameEn: 'Construction Industry', rate: 12.60),
  FlatCategory(nameBn: 'ব্যাটারি চার্জিং স্টেশন', nameEn: 'Battery Charging Station', rate: 8.02),
  FlatCategory(nameBn: 'বাণিজ্যিক ও অফিস (ফ্ল্যাট)', nameEn: 'Commercial & Office (Flat)', rate: 10.42),
  FlatCategory(nameBn: 'শিল্প', nameEn: 'Industry', rate: 8.89),
];

// =====================================================================
// CALCULATION RESULT MODEL
// প্রতিটা স্ল্যাবের হিসাব ধরে রাখে
// =====================================================================
class SlabResult {
  final String nameBn;
  final String nameEn;
  final double units;
  final double rate;
  final double charge;

  const SlabResult({
    required this.nameBn,
    required this.nameEn,
    required this.units,
    required this.rate,
    required this.charge,
  });
}

// =====================================================================
// TARIFF SCREEN
// =====================================================================
class TariffScreen extends StatefulWidget {
  const TariffScreen({super.key});

  @override
  State<TariffScreen> createState() => _TariffScreenState();
}

class _TariffScreenState extends State<TariffScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _unitController = TextEditingController();

  double? _enteredUnits;
  List<SlabResult> _slabResults = [];
  double _totalCharge = 0;
  bool _hasCalculated = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  // =====================================================================
  // PROGRESSIVE SLAB CALCULATION
  // ইউনিটকে স্ল্যাব অনুযায়ী ভাগ করে প্রতিটার চার্জ হিসাব করে
  // উদাহরণ: ৩৩০ ইউনিট →
  //   ১–৫০: ৫০ ইউনিট × ৩.৯৪ = ১৯৭.০০
  //   ৫১–৭৫: ২৫ ইউনিট × ৪.৪০ = ১১০.০০
  //   ৭৬–২০০: ১২৫ ইউনিট × ৬.০১ = ৭৫১.২৫
  //   ২০১–৩০০: ১০০ ইউনিট × ৬.৩০ = ৬৩০.০০
  //   ৩০১–৩৩০: ৩০ ইউনিট × ৬.৬৬ = ১৯৯.৮০
  //   মোট = ১৮৮৮.০৫
  // =====================================================================
  List<SlabResult> _calculateSlabs(double totalUnits) {
    final List<SlabResult> results = [];
    double remaining = totalUnits;

    for (final slab in _residentialSlabs) {
      if (remaining <= 0) break;

      // এই স্ল্যাবে কত ইউনিট ধরবে
      final double slabCapacity = slab.maxUnit != null
          ? (slab.maxUnit! - slab.minUnit + 1).toDouble()
          : remaining; // শেষ স্ল্যাব — বাকি সব

      final double applicableUnits =
      remaining > slabCapacity ? slabCapacity : remaining;

      if (applicableUnits > 0) {
        final double charge = applicableUnits * slab.rate;
        results.add(SlabResult(
          nameBn: slab.nameBn,
          nameEn: slab.nameEn,
          units: applicableUnits,
          rate: slab.rate,
          charge: charge,
        ));
      }

      remaining -= applicableUnits;
    }

    return results;
  }

  void _calculate() {
    final text = _unitController.text.trim();
    if (text.isEmpty) return;

    final units = double.tryParse(text);
    if (units == null || units <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.get('tariff_invalid_unit')),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final results = _calculateSlabs(units);
    final total = results.fold<double>(0, (sum, r) => sum + r.charge);

    setState(() {
      _enteredUnits = units;
      _slabResults = results;
      _totalCharge = total;
      _hasCalculated = true;
    });

    FocusScope.of(context).unfocus();
  }

  void _resetCalculator() {
    setState(() {
      _unitController.clear();
      _enteredUnits = null;
      _slabResults = [];
      _totalCharge = 0;
      _hasCalculated = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguage,
      builder: (context, lang, _) {
        final isBn = lang == AppLanguage.bn;

        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),
          appBar: CommonAppBar(title: AppStrings.get('tariff_title')),
          body: Column(
            children: [
              // ট্যাব বার
              Container(
                color: Colors.white,
                child: TabBar(
                  controller: _tabController,
                  indicatorColor: const Color(0xFF3D5CFF),
                  labelColor: const Color(0xFF3D5CFF),
                  unselectedLabelColor: Colors.grey,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                  tabs: [
                    Tab(text: AppStrings.get('tariff_tab_list')),
                    Tab(text: AppStrings.get('tariff_tab_calculator')),
                  ],
                ),
              ),

              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildTariffList(isBn),
                    _buildCalculator(isBn),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: const AppFooter(),
        );
      },
    );
  }

  // =====================================================================
  // TAB ১: ট্যারিফ তালিকা
  // =====================================================================
  Widget _buildTariffList(bool isBn) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ইনফো ব্যানার
        _infoBanner(AppStrings.get('tariff_info')),
        const SizedBox(height: 14),

        // গৃহস্থালি — ধাপভিত্তিক
        _sectionTitle(isBn ? 'গৃহস্থালি (ধাপভিত্তিক)' : 'Residential (Progressive Slab)'),
        const SizedBox(height: 8),
        _buildTable(
          rows: _residentialSlabs.map((s) => _TableRow(
            label: isBn ? s.nameBn : s.nameEn,
            value: '৳ ${s.rate.toStringAsFixed(2)}',
            highlight: false,
          )).toList(),
        ),
        const SizedBox(height: 16),

        // অন্যান্য — একক রেট
        _sectionTitle(isBn ? 'অন্যান্য শ্রেণী (একক রেট)' : 'Other Categories (Flat Rate)'),
        const SizedBox(height: 8),
        _buildTable(
          rows: _flatCategories.map((c) => _TableRow(
            label: isBn ? c.nameBn : c.nameEn,
            value: '৳ ${c.rate.toStringAsFixed(2)}',
            highlight: false,
          )).toList(),
        ),
        const SizedBox(height: 12),

        Text(
          AppStrings.get('tariff_footnote'),
          style: const TextStyle(
            fontSize: 11.5,
            color: Colors.black45,
            fontStyle: FontStyle.italic,
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // =====================================================================
  // TAB ২: ক্যালকুলেটর (Progressive Slab)
  // =====================================================================
  Widget _buildCalculator(bool isBn) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ইনপুট কার্ড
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
                Text(
                  AppStrings.get('tariff_calc_title'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.get('tariff_calc_subtitle'),
                  style: const TextStyle(fontSize: 12.5, color: Colors.black54),
                ),
                const SizedBox(height: 14),

                // ইউনিট ইনপুট
                TextField(
                  controller: _unitController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],
                  decoration: InputDecoration(
                    labelText: AppStrings.get('tariff_unit_label'),
                    hintText: AppStrings.get('tariff_unit_hint'),
                    prefixIcon: const Icon(Icons.electric_bolt, color: Color(0xFF3D5CFF)),
                    suffixText: 'kWh',
                    filled: true,
                    fillColor: const Color(0xFFF5F6FA),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFDDE3EE)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFF3D5CFF), width: 1.5),
                    ),
                  ),
                  onSubmitted: (_) => _calculate(),
                ),
                const SizedBox(height: 14),

                // বাটন
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3D5CFF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _calculate,
                        icon: const Icon(Icons.calculate_outlined, size: 18),
                        label: Text(AppStrings.get('tariff_calc_button')),
                      ),
                    ),
                    if (_hasCalculated) ...[
                      const SizedBox(width: 10),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey,
                          side: const BorderSide(color: Colors.grey),
                          padding: const EdgeInsets.symmetric(
                              vertical: 13, horizontal: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: _resetCalculator,
                        child: Text(AppStrings.get('tariff_calc_reset')),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // =====================================================================
          // ফলাফল সেকশন
          // =====================================================================
          if (_hasCalculated && _slabResults.isNotEmpty) ...[
            const SizedBox(height: 16),

            // হলুদ warning
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.withOpacity(0.4)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: Colors.amber, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.get('tariff_calc_notice'),
                      style: const TextStyle(
                          fontSize: 12, color: Colors.black87, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // ইউনিট সারসংক্ষেপ
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF3D5CFF).withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: const Color(0xFF3D5CFF).withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.electric_bolt,
                      color: Color(0xFF3D5CFF), size: 16),
                  const SizedBox(width: 8),
                  Text(
                    '${_enteredUnits!.toStringAsFixed(1)} kWh — ${AppStrings.get('tariff_slab_breakdown')}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3D5CFF),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // স্ল্যাব ব্রেকডাউন কার্ড
            Container(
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
                children: [
                  // হেডার
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    decoration: const BoxDecoration(
                      color: Color(0xFF1FAE57),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(14),
                        topRight: Radius.circular(14),
                      ),
                    ),
                    child: Row(
                      children: [
                        // ধাপ
                        Expanded(
                          flex: 3,
                          child: Text(
                            AppStrings.get('tariff_col_category'),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12),
                          ),
                        ),
                        // ইউনিট
                        SizedBox(
                          width: 55,
                          child: Text(
                            AppStrings.get('tariff_col_units'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12),
                          ),
                        ),
                        // রেট
                        SizedBox(
                          width: 48,
                          child: Text(
                            AppStrings.get('tariff_col_rate_short'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12),
                          ),
                        ),
                        // চার্জ
                        SizedBox(
                          width: 68,
                          child: Text(
                            AppStrings.get('tariff_col_charge'),
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // প্রতিটা স্ল্যাব রো
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _slabResults.length,
                    separatorBuilder: (_, __) =>
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    itemBuilder: (context, index) {
                      final r = _slabResults[index];
                      final isLast = index == _slabResults.length - 1;

                      return Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          // শেষ (সর্বোচ্চ) স্ল্যাব হালকা হাইলাইট
                          color: isLast
                              ? const Color(0xFFF0FFF4)
                              : Colors.transparent,
                          borderRadius: isLast
                              ? const BorderRadius.only(
                            bottomLeft: Radius.circular(14),
                            bottomRight: Radius.circular(14),
                          )
                              : null,
                        ),
                        child: Row(
                          children: [
                            // ধাপের নাম
                            Expanded(
                              flex: 3,
                              child: Text(
                                isBn ? r.nameBn : r.nameEn,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: isLast
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            // ইউনিট
                            SizedBox(
                              width: 55,
                              child: Text(
                                '${r.units.toStringAsFixed(0)} u',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.black54),
                              ),
                            ),
                            // রেট
                            SizedBox(
                              width: 48,
                              child: Text(
                                r.rate.toStringAsFixed(2),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.black54),
                              ),
                            ),
                            // চার্জ
                            SizedBox(
                              width: 68,
                              child: Text(
                                '৳ ${r.charge.toStringAsFixed(2)}',
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: isLast
                                      ? const Color(0xFF1FAE57)
                                      : const Color(0xFF3D5CFF),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  // ডিভাইডার + মোট চার্জ
                  const Divider(height: 1, thickness: 1.5),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 14, horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.get('tariff_total_unit_charge'),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppStrings.get('tariff_total_notice'),
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.black45),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '৳ ${_totalCharge.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1FAE57),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // নোট: অন্যান্য চার্জ যোগ হবে
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.info_outline, color: Colors.redAccent, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        AppStrings.get('tariff_other_charges_title'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.redAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _chargeItem(isBn ? 'মিটার ভাড়া' : 'Meter Rent'),
                  _chargeItem(isBn ? 'ডিমান্ড চার্জ' : 'Demand Charge'),
                  _chargeItem(isBn ? 'ভ্যাট (মূল্য সংযোজন কর)' : 'VAT'),
                  _chargeItem(isBn ? 'সার্ভিস চার্জ' : 'Service Charge'),
                  _chargeItem(isBn ? 'অন্যান্য প্রযোজ্য চার্জ' : 'Other Applicable Charges'),
                ],
              ),
            ),
            const SizedBox(height: 8),

            Text(
              AppStrings.get('tariff_calc_disclaimer'),
              style: const TextStyle(
                fontSize: 11.5,
                color: Colors.black45,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }

  // =====================================================================
  // HELPER WIDGETS
  // =====================================================================
  Widget _infoBanner(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Color(0xFF3D5CFF), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12.5, color: Colors.black87, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildTable({required List<_TableRow> rows}) {
    return Container(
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
        children: [
          // টেবিল হেডার
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF3D5CFF),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(14),
                topRight: Radius.circular(14),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    AppStrings.get('tariff_col_category'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  AppStrings.get('tariff_col_rate'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // রো গুলো
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: rows.length,
            separatorBuilder: (_, __) =>
            const Divider(height: 1, indent: 16, endIndent: 16),
            itemBuilder: (context, index) {
              final row = rows[index];
              return Padding(
                padding:
                const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        row.label,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                    Text(
                      row.value,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3D5CFF),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _chargeItem(String label) {
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        children: [
          const Icon(Icons.add_circle_outline, size: 14, color: Colors.redAccent),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12.5, color: Colors.black87)),
        ],
      ),
    );
  }
}

// ===== Helper class for table rows =====
class _TableRow {
  final String label;
  final String value;
  final bool highlight;

  const _TableRow({
    required this.label,
    required this.value,
    required this.highlight,
  });
}