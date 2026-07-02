import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/app_colors.dart';
import '../core/app_language.dart';
import '../core/language_toggle.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController        = TextEditingController();
  final _fatherNameController  = TextEditingController(); // ← নতুন
  final _emailController       = TextEditingController();
  final _phoneController       = TextEditingController();
  final _accountController     = TextEditingController();
  final _passwordController    = TextEditingController();
  final _confirmController     = TextEditingController();
  final _thanaController       = TextEditingController();
  final _unionController       = TextEditingController();
  final _villageController     = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm  = true;
  bool _isLoading       = false;
  bool _agreedToTerms   = false;

  String? _selectedDistrict;
  String? _selectedOffice;
  String? _officeCode;

  String s(String key) => AppStrings.get(key);

  static const List<String> _allDistricts = [
    'ঢাকা', 'ফরিদপুর', 'গাজীপুর', 'গোপালগঞ্জ', 'কিশোরগঞ্জ',
    'মাদারীপুর', 'মানিকগঞ্জ', 'মুন্সীগঞ্জ', 'নারায়ণগঞ্জ', 'নরসিংদী',
    'রাজবাড়ী', 'শরীয়তপুর', 'টাঙ্গাইল',
    'বান্দরবান', 'ব্রাহ্মণবাড়িয়া', 'চাঁদপুর', 'চট্টগ্রাম', 'কুমিল্লা',
    'কক্সবাজার', 'ফেনী', 'খাগড়াছড়ি', 'লক্ষ্মীপুর', 'নোয়াখালী', 'রাঙামাটি',
    'বগুড়া', 'জয়পুরহাট', 'নওগাঁ', 'নাটোর', 'চাঁপাইনবাবগঞ্জ',
    'পাবনা', 'রাজশাহী', 'সিরাজগঞ্জ',
    'বাগেরহাট', 'চুয়াডাঙ্গা', 'যশোর', 'ঝিনাইদহ', 'খুলনা',
    'কুষ্টিয়া', 'মাগুরা', 'মেহেরপুর', 'নড়াইল', 'সাতক্ষীরা',
    'বরগুনা', 'বরিশাল', 'ভোলা', 'ঝালকাঠি', 'পটুয়াখালী', 'পিরোজপুর',
    'হবিগঞ্জ', 'মৌলভীবাজার', 'সুনামগঞ্জ', 'সিলেট',
    'দিনাজপুর', 'গাইবান্ধা', 'কুড়িগ্রাম', 'লালমনিরহাট', 'নীলফামারী',
    'পঞ্চগড়', 'রংপুর', 'ঠাকুরগাঁও',
    'জামালপুর', 'ময়মনসিংহ', 'নেত্রকোণা', 'শেরপুর',
  ];

  static const Map<String, String> _officeList = {
    'সদর দপ্তর অভিযোগ কেন্দ্র'                       : 'OFFICE_001',
    'তালমা অভিযোগ কেন্দ্র'                            : 'OFFICE_002',
    'গজারিয়া অভিযোগ কেন্দ্র'                         : 'OFFICE_003',
    'খলিলমন্ডল হাট অভিযোগ কেন্দ্র'                   : 'OFFICE_004',
    'ধুলদী অভিযোগ কেন্দ্র'                            : 'OFFICE_005',
    'পিয়ারপুর অভিযোগ কেন্দ্র'                        : 'OFFICE_006',
    'কবিরপুর অভিযোগ কেন্দ্র'                          : 'OFFICE_007',
    'বোয়ালমারী জোনাল অফিস অভিযোগ কেন্দ্র'            : 'OFFICE_008',
    'মুজুরদিয়া অভিযোগ কেন্দ্র'                       : 'OFFICE_009',
    'ময়েনদিয়া অভিযোগ কেন্দ্র'                        : 'OFFICE_010',
    'খরসুতি অভিযোগ কেন্দ্র'                           : 'OFFICE_011',
    'নগরকান্দা জোনাল অফিস অভিযোগ কেন্দ্র'             : 'OFFICE_012',
    'হামিরদী অভিযোগ কেন্দ্র'                          : 'OFFICE_013',
    'চাদহাট অভিযোগ কেন্দ্র'                           : 'OFFICE_014',
    'মধুখালী জোনাল অফিস অভিযোগ কেন্দ্র'              : 'OFFICE_015',
    'কামারখালী অভিযোগ কেন্দ্র'                        : 'OFFICE_016',
    'বোয়ালিয়া অভিযোগ কেন্দ্র'                        : 'OFFICE_017',
    'ভাঙ্গা জোনাল অফিস অভিযোগ কেন্দ্র'               : 'OFFICE_018',
    'আড়িয়াল খা অভিযোগ কেন্দ্র'                       : 'OFFICE_019',
    'চরভদ্রাসন সাব জোনাল অফিস অভিযোগ কেন্দ্র'         : 'OFFICE_020',
    'চরশালিপুর অভিযোগ কেন্দ্র'                        : 'OFFICE_021',
    'সদরপুর সাব জোনাল অফিস অভিযোগ কেন্দ্র'            : 'OFFICE_022',
    'আলফাডাঙ্গা সাব জোনাল অফিস অভিযোগ কেন্দ্র'        : 'OFFICE_023',
    'বেড়িরহাট অভিযোগ কেন্দ্র'                         : 'OFFICE_024',
    'রুপাপাত অভিযোগ কেন্দ্র'                          : 'OFFICE_025',
    'সালথা সাব জোনাল অফিস অভিযোগ কেন্দ্র'             : 'OFFICE_026',
    'ফুলবাড়িয়া অভিযোগ কেন্দ্র'                       : 'OFFICE_027',
    'নকুলহাটি অভিযোগ কেন্দ্র'                         : 'OFFICE_028',
  };

  static const Set<String> _zonalOffices = {
    'বোয়ালমারী জোনাল অফিস অভিযোগ কেন্দ্র',
    'নগরকান্দা জোনাল অফিস অভিযোগ কেন্দ্র',
    'মধুখালী জোনাল অফিস অভিযোগ কেন্দ্র',
    'ভাঙ্গা জোনাল অফিস অভিযোগ কেন্দ্র',
  };

  static const Set<String> _subZonalOffices = {
    'চরভদ্রাসন সাব জোনাল অফিস অভিযোগ কেন্দ্র',
    'সদরপুর সাব জোনাল অফিস অভিযোগ কেন্দ্র',
    'আলফাডাঙ্গা সাব জোনাল অফিস অভিযোগ কেন্দ্র',
    'সালথা সাব জোনাল অফিস অভিযোগ কেন্দ্র',
  };

  @override
  void dispose() {
    _nameController.dispose();
    _fatherNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _accountController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _thanaController.dispose();
    _unionController.dispose();
    _villageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguage,
      builder: (context, _, __) {
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildAppBar(),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),

                    // ── Header ──
                    Text(s('signup_title'),
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark)),
                    const SizedBox(height: 6),
                    Text(s('signup_subtitle'),
                        style: const TextStyle(
                            fontSize: 13.5, color: AppColors.textGrey)),
                    const SizedBox(height: 28),

                    // ════════════════════════════════
                    //  ১. ব্যক্তিগত তথ্য
                    // ════════════════════════════════
                    _sectionHeader(
                        Icons.person_outline, s('signup_section_personal')),
                    const SizedBox(height: 12),

                    // পূর্ণ নাম
                    _label(s('signup_full_name')),
                    _buildField(
                      controller: _nameController,
                      hint: s('signup_full_name_hint'),
                      icon: Icons.person_outline,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return s('signup_err_name');
                        if (v.trim().length < 3) return s('signup_err_name_short');
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // পিতার নাম ← নতুন field
                    _label(s('signup_father_name')),
                    _buildField(
                      controller: _fatherNameController,
                      hint: s('signup_father_name_hint'),
                      icon: Icons.person_outline,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return s('signup_err_father_name');
                        if (v.trim().length < 3) return s('signup_err_father_name_short');
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // একাউন্ট নম্বর / মিটার নম্বর
                    _label(s('signup_account_meter')),
                    _buildField(
                      controller: _accountController,
                      hint: s('signup_account_meter_hint'),
                      icon: Icons.numbers_outlined,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return s('signup_err_meter');
                        if (v.trim().length < 4) return s('signup_err_meter_short');
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // মোবাইল নাম্বার
                    _label(s('phone_label')),
                    _buildField(
                      controller: _phoneController,
                      hint: s('phone_hint'),
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return s('err_phone_required');
                        if (!RegExp(r'^01[3-9]\d{8}$').hasMatch(v.trim()))
                          return s('err_phone_invalid');
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // ইমেইল
                    _label(s('signup_email')),
                    _buildField(
                      controller: _emailController,
                      hint: s('signup_email_hint'),
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return s('signup_err_email');
                        if (!RegExp(r'^[\w\.\-]+@[\w\-]+\.[\w\-\.]+$').hasMatch(v.trim()))
                          return s('signup_err_email_invalid');
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // ════════════════════════════════
                    //  ২. অফিস ও এলাকা
                    // ════════════════════════════════
                    _sectionHeader(
                        Icons.location_on_outlined, s('signup_section_office')),
                    const SizedBox(height: 4),
                    Text(s('signup_office_subtitle'),
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textGrey)),
                    const SizedBox(height: 14),

                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3ECFF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // জেলা
                          _label(s('signup_district')),
                          _buildDropdown(
                            value: _selectedDistrict,
                            hint: s('signup_district_hint'),
                            icon: Icons.location_city_outlined,
                            items: _allDistricts,
                            fillColor: Colors.white,
                            onChanged: (val) => setState(() {
                              _selectedDistrict = val;
                              _selectedOffice   = null;
                              _officeCode       = null;
                            }),
                            validator: (v) =>
                            v == null ? s('signup_err_district') : null,
                          ),
                          const SizedBox(height: 14),

                          // অফিস
                          _label(s('signup_office')),
                          Text(s('signup_office_select_hint'),
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.black54)),
                          const SizedBox(height: 6),
                          _buildOfficeDropdown(),

                          // Office assigned badge
                          if (_officeCode != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F8EE),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: const Color(0xFF1FAE57).withValues(alpha: 0.4)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.verified_outlined,
                                      color: Color(0xFF1FAE57), size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(s('signup_office_assigned'),
                                            style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF1FAE57))),
                                        Text(
                                          '${s('signup_office_code')}: $_officeCode',
                                          style: const TextStyle(
                                              fontSize: 11, color: Colors.black54),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 16),
                          const Divider(height: 1, color: Color(0xFFB0C4DE)),
                          const SizedBox(height: 14),

                          // ঠিকানা section header
                          Row(
                            children: [
                              const Icon(Icons.home_outlined,
                                  size: 16, color: Color(0xFF3D5CFF)),
                              const SizedBox(width: 6),
                              Text(s('signup_address_section'),
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF3D5CFF))),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // থানা
                          _label(s('signup_thana')),
                          _buildAddressField(
                            controller: _thanaController,
                            hint: s('signup_thana_hint'),
                            icon: Icons.account_balance_outlined,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return s('signup_err_thana');
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),

                          // ইউনিয়ন
                          _label(s('signup_union')),
                          _buildAddressField(
                            controller: _unionController,
                            hint: s('signup_union_hint'),
                            icon: Icons.villa_outlined,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return s('signup_err_union');
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),

                          // গ্রাম
                          _label(s('signup_village')),
                          _buildAddressField(
                            controller: _villageController,
                            hint: s('signup_village_hint'),
                            icon: Icons.house_outlined,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return s('signup_err_village');
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ════════════════════════════════
                    //  ৩. পাসওয়ার্ড
                    // ════════════════════════════════
                    _sectionHeader(
                        Icons.lock_outline, s('signup_section_password')),
                    const SizedBox(height: 12),

                    _label(s('password_label')),
                    _buildField(
                      controller: _passwordController,
                      hint: s('new_password_hint'),
                      icon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      suffixIcon: _eyeIcon(_obscurePassword,
                              () => setState(() => _obscurePassword = !_obscurePassword)),
                      validator: (v) {
                        if (v == null || v.isEmpty) return s('err_password_required');
                        if (v.length < 6) return s('err_password_short');
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    _label(s('confirm_password_label')),
                    _buildField(
                      controller: _confirmController,
                      hint: s('confirm_password_hint'),
                      icon: Icons.lock_outline,
                      obscureText: _obscureConfirm,
                      suffixIcon: _eyeIcon(_obscureConfirm,
                              () => setState(() => _obscureConfirm = !_obscureConfirm)),
                      validator: (v) {
                        if (v == null || v.isEmpty) return s('err_password_required');
                        if (v != _passwordController.text) return s('err_password_mismatch');
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Terms checkbox
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: Checkbox(
                            value: _agreedToTerms,
                            activeColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4)),
                            onChanged: (v) =>
                                setState(() => _agreedToTerms = v ?? false),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _agreedToTerms = !_agreedToTerms),
                            child: Text(s('signup_terms'),
                                style: const TextStyle(
                                    fontSize: 13, color: AppColors.textDark)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Signup button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _onSignup,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.4),
                        )
                            : Text(s('signup_button'),
                            style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Login link
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(s('no_account'),
                              style: const TextStyle(
                                  fontSize: 13.5, color: AppColors.textGrey)),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Text(s('login_link'),
                                style: const TextStyle(
                                    fontSize: 13.5,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar() => AppBar(
    backgroundColor: AppColors.primary,
    elevation: 0,
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.white),
      onPressed: () => Navigator.pop(context),
    ),
    title: Text(
      s('app_name'),
      style: const TextStyle(
          color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
    ),
    actions: const [
      Padding(
        padding: EdgeInsets.only(right: 12),
        child: Center(child: LanguageToggle()),
      ),
    ],
  );

  Widget _buildOfficeDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedOffice,
      isExpanded: true,
      decoration: InputDecoration(
        hintText: s('signup_office_hint'),
        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFA0A8B5)),
        prefixIcon: const Icon(Icons.business_outlined,
            size: 20, color: AppColors.textGrey),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.accent, width: 1.4)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.2)),
      ),
      items: _officeList.keys.map((office) {
        Color? badgeColor;
        String? badgeLabel;
        if (office == 'সদর দপ্তর অভিযোগ কেন্দ্র') {
          badgeColor = AppColors.primary;
          badgeLabel = s('signup_badge_hq');
        } else if (_zonalOffices.contains(office)) {
          badgeColor = const Color(0xFF6A1B9A);
          badgeLabel = s('signup_badge_zonal');
        } else if (_subZonalOffices.contains(office)) {
          badgeColor = const Color(0xFF00695C);
          badgeLabel = s('signup_badge_subzonal');
        }
        return DropdownMenuItem<String>(
          value: office,
          child: Row(
            children: [
              Expanded(
                child: Text(office,
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textDark),
                    overflow: TextOverflow.ellipsis),
              ),
              if (badgeLabel != null) ...[
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: badgeColor!.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: badgeColor.withValues(alpha: 0.4)),
                  ),
                  child: Text(badgeLabel,
                      style: TextStyle(
                          fontSize: 9,
                          color: badgeColor,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ],
          ),
        );
      }).toList(),
      onChanged: (val) => setState(() {
        _selectedOffice = val;
        _officeCode = val != null ? _officeList[val] : null;
      }),
      validator: (v) => v == null ? s('signup_err_office') : null,
    );
  }

  void _onSignup() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedOffice == null || _officeCode == null) {
      _snack(s('signup_err_office'));
      return;
    }
    if (!_agreedToTerms) {
      _snack(s('signup_err_terms'));
      return;
    }

    setState(() => _isLoading = true);
    try {
      // ✅ ফোন নাম্বার দিয়ে লগইন করানোর জন্য, Firebase Auth এ
      // ফোন নাম্বারকেই email format এ convert করে ব্যবহার করা হচ্ছে।
      // আসল ইমেইল (ব্যবহারকারীর দেওয়া) শুধু Firestore এ যোগাযোগের জন্য রাখা হচ্ছে।
      final String phone = _phoneController.text.trim();
      final String authEmail = '$phone@fpbs.app';

      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: authEmail,
        password: _passwordController.text,
      );
      final uid = cred.user!.uid;
      await cred.user!.updateDisplayName(_nameController.text.trim());

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid'           : uid,
        'name'          : _nameController.text.trim(),
        'fatherName'    : _fatherNameController.text.trim(),
        'email'         : _emailController.text.trim(), // আসল ইমেইল — যোগাযোগের জন্য
        'phone'         : phone,
        'accountNumber' : _accountController.text.trim(),
        'district'      : _selectedDistrict,
        'thana'         : _thanaController.text.trim(),
        'union'         : _unionController.text.trim(),
        'village'       : _villageController.text.trim(),
        'officeName'    : _selectedOffice,
        'officeCode'    : _officeCode,
        'role'          : 'customer',
        'isActive'      : true,
        'isVerified'    : false,
        'createdAt'     : FieldValue.serverTimestamp(),
        'updatedAt'     : FieldValue.serverTimestamp(),
      });

      // ⚠️ sendEmailVerification() বাদ দেওয়া হলো —
      // কারণ Auth email এখন fake (phone@fpbs.app), যেখানে verification mail পাঠানো যাবে না।
      // ব্যবহারকারীর আসল ইমেইল Firestore এ আলাদাভাবে save আছে, প্রয়োজনে অন্যভাবে verify করা যাবে।

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => LoginScreen(
            successMessage: s('signup_success'),
            prefillPhone: phone,
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use': _snack(s('err_email_in_use')); break;
        case 'invalid-email':        _snack(s('signup_err_email_invalid')); break;
        case 'weak-password':        _snack(s('err_password_weak')); break;
        case 'network-request-failed': _snack(s('err_no_internet')); break;
        default: _snack(s('err_unknown'));
      }
    } catch (_) {
      _snack(s('err_unknown'));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: Colors.red.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }

  Widget _sectionHeader(IconData icon, String title) => Row(
    children: [
      Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primary, size: 18),
      ),
      const SizedBox(width: 10),
      Text(title,
          style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark)),
    ],
  );

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textDark)),
  );

  Widget _eyeIcon(bool isObscure, VoidCallback onTap) => IconButton(
    icon: Icon(
      isObscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      size: 20,
      color: AppColors.textGrey,
    ),
    onPressed: onTap,
  );

  InputDecoration _fieldDeco(String hint, IconData icon,
      {Widget? suffix, Color fill = AppColors.white}) =>
      InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13.5, color: Color(0xFFA0A8B5)),
        prefixIcon: Icon(icon, size: 20, color: AppColors.textGrey),
        suffixIcon: suffix,
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.accent, width: 1.4)),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.2)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent, width: 1.4)),
      );

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) =>
      TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(fontSize: 14, color: AppColors.textDark),
        decoration: _fieldDeco(hint, icon, suffix: suffixIcon),
      );

  Widget _buildAddressField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: controller,
        validator: validator,
        textCapitalization: TextCapitalization.words,
        style: const TextStyle(fontSize: 14, color: AppColors.textDark),
        decoration: _fieldDeco(hint, icon, fill: Colors.white),
      );

  Widget _buildDropdown({
    required String? value,
    required String hint,
    required IconData icon,
    required List<String> items,
    required void Function(String?) onChanged,
    String? Function(String?)? validator,
    Color fillColor = AppColors.white,
  }) =>
      DropdownButtonFormField<String>(
        value: value,
        isExpanded: true,
        decoration: _fieldDeco(hint, icon, fill: fillColor),
        items: items
            .map((e) => DropdownMenuItem(
            value: e, child: Text(e, style: const TextStyle(fontSize: 14))))
            .toList(),
        onChanged: onChanged,
        validator: validator,
      );
}