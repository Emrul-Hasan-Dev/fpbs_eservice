import 'package:flutter/material.dart';
import 'app_colors.dart';

enum AppLanguage { bn, en }

final ValueNotifier<AppLanguage> appLanguage =
ValueNotifier<AppLanguage>(AppLanguage.bn);

class AppStrings {
  static const Map<String, Map<AppLanguage, String>> _strings = {

    // ===== কমন =====
    'app_name': {
      AppLanguage.bn: 'ফরিদপুর পল্লী বিদ্যুৎ সমিতি',
      AppLanguage.en: 'Faridpur Palli Bidyut Samity',
    },
    'app_subtitle': {
      AppLanguage.bn: 'গ্রাহক সেবা অ্যাপ',
      AppLanguage.en: 'Customer Service App',
    },
    'breb_notice': {
      AppLanguage.bn:
      'ফরিদপুর পল্লী বিদ্যুৎ সমিতি, বাংলাদেশ পল্লীবিদ্যুতায়ন বোর্ডের (BREB) আওতাধীন একটি সেবাদানকারী প্রতিষ্ঠান',
      AppLanguage.en:
      'Faridpur Palli Bidyut Samity, a service provider under Bangladesh Rural Electrification Board (BREB)',
    },

    // ===== হোম স্ক্রিন =====
    'greeting_morning': {
      AppLanguage.bn: 'শুভ সকাল,',
      AppLanguage.en: 'Good Morning,',
    },
    'greeting_afternoon': {
      AppLanguage.bn: 'শুভ অপরাহ্ন,',
      AppLanguage.en: 'Good Afternoon,',
    },
    'greeting_evening': {
      AppLanguage.bn: 'শুভ সন্ধ্যা,',
      AppLanguage.en: 'Good Evening,',
    },
    'home_user_fallback': {
      AppLanguage.bn: 'ব্যবহারকারী',
      AppLanguage.en: 'User',
    },
    'home_banner_title': {
      AppLanguage.bn: 'বিদ্যুৎ সমস্যা?',
      AppLanguage.en: 'Electricity problem?',
    },
    'home_banner_subtitle': {
      AppLanguage.bn: 'আমরা আপনাকে সাহায্য করতে এখানে আছি।\nনিচে আপনার সমস্যা লিখুন।',
      AppLanguage.en: 'We are here to help you.\nPlease write down your problems below.',
    },
    'home_section_billing': {
      AppLanguage.bn: 'বিল ও সেবা',
      AppLanguage.en: 'Bills & Services',
    },
    'home_section_overview': {
      AppLanguage.bn: 'সংক্ষিপ্ত চিত্র',
      AppLanguage.en: 'Overview',
    },
    'home_section_notice': {
      AppLanguage.bn: 'সর্বশেষ নোটিশ',
      AppLanguage.en: 'Latest Notice',
    },
    'home_no_notice': {
      AppLanguage.bn: 'কোনো নোটিশ নেই',
      AppLanguage.en: 'No notices available',
    },
    // ===== Action Grid =====
    'action_report_complaint': {
      AppLanguage.bn: 'অভিযোগ দিন',
      AppLanguage.en: 'Report Complaint',
    },
    'action_my_complaints': {
      AppLanguage.bn: 'আমার অভিযোগ',
      AppLanguage.en: 'My Complaints',
    },
    'action_notices': {
      AppLanguage.bn: 'নোটিশ',
      AppLanguage.en: 'Notices',
    },
    'action_emergency': {
      AppLanguage.bn: 'জরুরি যোগাযোগ',
      AppLanguage.en: 'Emergency Contact',
    },
    // ===== Billing Services =====
    'billing_pay_title': {
      AppLanguage.bn: 'বিদ্যুৎ বিল পরিশোধ',
      AppLanguage.en: 'Pay Electricity Bill',
    },
    'billing_pay_subtitle': {
      AppLanguage.bn: 'Postpaid / Prepaid বিল দিন',
      AppLanguage.en: 'Pay Postpaid / Prepaid bill',
    },
    'billing_usage_title': {
      AppLanguage.bn: 'বিদ্যুৎ ব্যবহার (৬ মাস)',
      AppLanguage.en: 'Usage History (6 months)',
    },
    'billing_usage_subtitle': {
      AppLanguage.bn: 'মাস অনুযায়ী ইউনিট ও বিল দেখুন',
      AppLanguage.en: 'View monthly units and bills',
    },
    'billing_tariff_title': {
      AppLanguage.bn: 'বিদ্যুৎ বিলের ট্যারিফ',
      AppLanguage.en: 'Electricity Tariff',
    },
    'billing_tariff_subtitle': {
      AppLanguage.bn: 'ইউনিট অনুযায়ী রেট দেখুন',
      AppLanguage.en: 'View unit-wise rates',
    },
    'billing_terms_title': {
      AppLanguage.bn: 'পল্লী বিদ্যুৎ সমিতির বিধিমালা',
      AppLanguage.en: 'FPBS Rules & Regulations',
    },
    'billing_terms_subtitle': {
      AppLanguage.bn: 'সাধারণ নিয়মাবলী ও শর্তসমূহ',
      AppLanguage.en: 'General rules and conditions',
    },
    // ===== Overview Cards =====
    'overview_pending': {
      AppLanguage.bn: 'মুলতুবি অভিযোগ',
      AppLanguage.en: 'Pending Complaints',
    },
    'overview_resolved': {
      AppLanguage.bn: 'সমাধানকৃত অভিযোগ',
      AppLanguage.en: 'Resolved Complaints',
    },
    // ===== Bottom Nav =====
    'nav_home': {
      AppLanguage.bn: 'হোম',
      AppLanguage.en: 'Home',
    },
    'nav_complaints': {
      AppLanguage.bn: 'অভিযোগ',
      AppLanguage.en: 'Complaints',
    },
    'nav_notices': {
      AppLanguage.bn: 'নোটিশ',
      AppLanguage.en: 'Notices',
    },
    'nav_profile': {
      AppLanguage.bn: 'প্রোফাইল',
      AppLanguage.en: 'Profile',
    },

    // ===== লগইন স্ক্রিন =====
    'welcome': {
      AppLanguage.bn: 'স্বাগতম 👋',
      AppLanguage.en: 'Welcome 👋',
    },
    'login_subtitle': {
      AppLanguage.bn: 'আপনার অ্যাকাউন্টে লগইন করুন',
      AppLanguage.en: 'Login to your account',
    },
    'phone_label': {
      AppLanguage.bn: 'মোবাইল নাম্বার *',
      AppLanguage.en: 'Mobile Number *',
    },
    'phone_hint': {
      AppLanguage.bn: '01XXXXXXXXX',
      AppLanguage.en: '01XXXXXXXXX',
    },
    'password_label': {
      AppLanguage.bn: 'পাসওয়ার্ড *',
      AppLanguage.en: 'Password *',
    },
    'login_button': {
      AppLanguage.bn: 'লগইন করুন',
      AppLanguage.en: 'Login',
    },
    'or': {
      AppLanguage.bn: 'অথবা',
      AppLanguage.en: 'OR',
    },
    'no_account': {
      AppLanguage.bn: 'অ্যাকাউন্ট নেই? ',
      AppLanguage.en: "Don't have an account? ",
    },
    'signup_link': {
      AppLanguage.bn: 'নতুন অ্যাকাউন্ট খুলুন',
      AppLanguage.en: 'Sign Up',
    },
    'login_success': {
      AppLanguage.bn: '✅ সফলভাবে লগইন হয়েছে',
      AppLanguage.en: '✅ Login successful',
    },
    'login_failed': {
      AppLanguage.bn: 'লগইন ব্যর্থ হয়েছে। তথ্য যাচাই করুন',
      AppLanguage.en: 'Login failed. Please check your credentials',
    },
    'signup_coming_soon': {
      AppLanguage.bn: 'সাইন আপ স্ক্রিন শীঘ্রই আসছে',
      AppLanguage.en: 'Sign up screen coming soon',
    },

    // ===== ভ্যালিডেশন এরর =====
    'err_phone_required': {
      AppLanguage.bn: 'মোবাইল নাম্বার দেওয়া আবশ্যক',
      AppLanguage.en: 'Mobile number is required',
    },
    'err_phone_invalid': {
      AppLanguage.bn: 'সঠিক মোবাইল নাম্বার দিন (যেমন: 01712345678)',
      AppLanguage.en: 'Enter a valid mobile number (e.g. 01712345678)',
    },
    'err_password_required': {
      AppLanguage.bn: 'পাসওয়ার্ড দেওয়া আবশ্যক',
      AppLanguage.en: 'Password is required',
    },
    'err_password_short': {
      AppLanguage.bn: 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে',
      AppLanguage.en: 'Password must be at least 6 characters',
    },
    'err_password_weak': {
      AppLanguage.bn: 'পাসওয়ার্ডে অক্ষর ও সংখ্যা উভয়ই থাকতে হবে',
      AppLanguage.en: 'Password must contain both letters and numbers',
    },
    'err_password_mismatch': {
      AppLanguage.bn: 'পাসওয়ার্ড দুটো মিলছে না',
      AppLanguage.en: 'Passwords do not match',
    },
    'err_wrong_credentials': {
      AppLanguage.bn: 'ফোন নাম্বার বা পাসওয়ার্ড ভুল',
      AppLanguage.en: 'Wrong phone number or password',
    },
    'err_too_many_attempts': {
      AppLanguage.bn: 'অনেকবার চেষ্টা করা হয়েছে। কিছুক্ষণ পরে চেষ্টা করুন',
      AppLanguage.en: 'Too many attempts. Please try again later',
    },
    'err_no_internet': {
      AppLanguage.bn: 'ইন্টারনেট সংযোগ নেই',
      AppLanguage.en: 'No internet connection',
    },
    'err_phone_not_registered': {
      AppLanguage.bn: 'এই ফোন নাম্বারে কোনো অ্যাকাউন্ট নেই',
      AppLanguage.en: 'No account found with this phone number',
    },
    'err_token_expired': {
      AppLanguage.bn: 'রিসেট সেশন মেয়াদ শেষ। আবার চেষ্টা করুন',
      AppLanguage.en: 'Reset session expired. Please try again',
    },
    'err_password_update_failed': {
      AppLanguage.bn: 'পাসওয়ার্ড পরিবর্তন ব্যর্থ হয়েছে',
      AppLanguage.en: 'Failed to update password',
    },

    // ===== Forgot Password স্ক্রিন =====
    'forgot_password': {
      AppLanguage.bn: 'পাসওয়ার্ড ভুলে গেছেন?',
      AppLanguage.en: 'Forgot Password?',
    },
    'set_new_password': {
      AppLanguage.bn: 'নতুন পাসওয়ার্ড সেট করুন',
      AppLanguage.en: 'Set New Password',
    },
    'forgot_password_subtitle': {
      AppLanguage.bn: 'নিবন্ধিত ফোন নাম্বার দিয়ে যাচাই করুন',
      AppLanguage.en: 'Verify with your registered phone number',
    },
    'set_new_password_subtitle': {
      AppLanguage.bn: 'শক্তিশালী পাসওয়ার্ড দিয়ে অ্যাকাউন্ট সুরক্ষিত করুন',
      AppLanguage.en: 'Secure your account with a strong password',
    },
    'forgot_password_info': {
      AppLanguage.bn:
      'ফোন নাম্বারটি অবশ্যই আপনার নিবন্ধিত নাম্বার হতে হবে। অন্যথায় রিকোয়েস্ট গ্রহণযোগ্য হবে না।',
      AppLanguage.en:
      'The phone number must be your registered number. Otherwise the request will not be accepted.',
    },
    'verify_phone': {
      AppLanguage.bn: 'যাচাই করুন',
      AppLanguage.en: 'Verify',
    },
    'remember_password': {
      AppLanguage.bn: 'পাসওয়ার্ড মনে পড়েছে? ',
      AppLanguage.en: 'Remember password? ',
    },
    'login_link': {
      AppLanguage.bn: 'লগইন করুন',
      AppLanguage.en: 'Login',
    },
    'phone_verified': {
      AppLanguage.bn: '✅ যাচাই সম্পন্ন',
      AppLanguage.en: '✅ Verified',
    },
    'new_password_label': {
      AppLanguage.bn: 'নতুন পাসওয়ার্ড *',
      AppLanguage.en: 'New Password *',
    },
    'new_password_hint': {
      AppLanguage.bn: 'কমপক্ষে ৬ অক্ষর',
      AppLanguage.en: 'At least 6 characters',
    },
    'confirm_password_label': {
      AppLanguage.bn: 'পাসওয়ার্ড নিশ্চিত করুন *',
      AppLanguage.en: 'Confirm Password *',
    },
    'confirm_password_hint': {
      AppLanguage.bn: 'আবার লিখুন',
      AppLanguage.en: 'Re-enter password',
    },
    'update_password': {
      AppLanguage.bn: 'পাসওয়ার্ড পরিবর্তন করুন',
      AppLanguage.en: 'Update Password',
    },
    'password_reset_success': {
      AppLanguage.bn: '✅ পাসওয়ার্ড সফলভাবে পরিবর্তন হয়েছে',
      AppLanguage.en: '✅ Password updated successfully',
    },
    'password_rules_title': {
      AppLanguage.bn: 'পাসওয়ার্ডের শর্তাবলী:',
      AppLanguage.en: 'Password requirements:',
    },
    'rule_min_length': {
      AppLanguage.bn: 'কমপক্ষে ৬ অক্ষর',
      AppLanguage.en: 'At least 6 characters',
    },
    'rule_has_alpha': {
      AppLanguage.bn: 'একটি অক্ষর (A-Z বা a-z) থাকতে হবে',
      AppLanguage.en: 'Contains a letter (A-Z or a-z)',
    },
    'rule_has_number': {
      AppLanguage.bn: 'একটি সংখ্যা (0-9) থাকতে হবে',
      AppLanguage.en: 'Contains a number (0-9)',
    },
    'send_reset_link': {
      AppLanguage.bn: 'রিসেট লিংক পাঠান',
      AppLanguage.en: 'Send Reset Link',
    },
    'reset_email_sent': {
      AppLanguage.bn: '✅ পাসওয়ার্ড রিসেট লিংক পাঠানো হয়েছে',
      AppLanguage.en: '✅ Password reset link sent',
    },
    'forgot_password_subtitle_sheet': {
      AppLanguage.bn: 'ফোন নাম্বার দিন, রিসেট লিংক পাঠানো হবে',
      AppLanguage.en: 'Enter phone number to reset password',
    },

    // ===== Report Complaint স্ক্রিন =====
    'report_complaint_title': {
      AppLanguage.bn: 'অভিযোগ দিন',
      AppLanguage.en: 'Report Complaint',
    },
    'account_number': {
      AppLanguage.bn: 'একাউন্ট নম্বর',
      AppLanguage.en: 'Account Number',
    },
    'err_account_number_required': {
      AppLanguage.bn: 'একাউন্ট নম্বর দিন',
      AppLanguage.en: 'Please enter account number',
    },
    'complaint_type': {
      AppLanguage.bn: 'অভিযোগের ধরন',
      AppLanguage.en: 'Complaint Type',
    },
    'err_complaint_type_required': {
      AppLanguage.bn: 'অভিযোগের ধরন নির্বাচন করুন',
      AppLanguage.en: 'Please select a complaint type',
    },
    'address': {
      AppLanguage.bn: 'ঠিকানা',
      AppLanguage.en: 'Address',
    },
    'err_address_required': {
      AppLanguage.bn: 'ঠিকানা লিখুন',
      AppLanguage.en: 'Please enter address',
    },
    'detailed_description': {
      AppLanguage.bn: 'বিস্তারিত বিবরণ',
      AppLanguage.en: 'Detailed Description',
    },
    'err_description_required': {
      AppLanguage.bn: 'বিস্তারিত লিখুন',
      AppLanguage.en: 'Please enter description',
    },
    'add_image_optional': {
      AppLanguage.bn: 'ছবি যুক্ত করুন (ঐচ্ছিক)',
      AppLanguage.en: 'Add Image (Optional)',
    },
    'tap_to_add_image': {
      AppLanguage.bn: 'ছবি যুক্ত করতে ট্যাপ করুন',
      AppLanguage.en: 'Tap to add image',
    },
    'take_photo': {
      AppLanguage.bn: 'ক্যামেরা দিয়ে তুলুন',
      AppLanguage.en: 'Take a photo',
    },
    'choose_from_gallery': {
      AppLanguage.bn: 'গ্যালারি থেকে বাছাই করুন',
      AppLanguage.en: 'Choose from gallery',
    },
    'remove_image': {
      AppLanguage.bn: 'ছবি মুছে ফেলুন',
      AppLanguage.en: 'Remove image',
    },
    'submit': {
      AppLanguage.bn: 'জমা দিন',
      AppLanguage.en: 'Submit',
    },
    'complaint_submitted_success': {
      AppLanguage.bn: 'অভিযোগ সফলভাবে জমা হয়েছে',
      AppLanguage.en: 'Complaint submitted successfully',
    },
    'complaint_submit_failed': {
      AppLanguage.bn: 'জমা দিতে সমস্যা হয়েছে, আবার চেষ্টা করুন',
      AppLanguage.en: 'Failed to submit, please try again',
    },
    'complaint_type_loadshedding': {
      AppLanguage.bn: 'লোডশেডিং / বিদ্যুৎ নেই',
      AppLanguage.en: 'Load Shedding / No Power',
    },
    'complaint_type_voltage': {
      AppLanguage.bn: 'ভোল্টেজ সমস্যা',
      AppLanguage.en: 'Voltage Problem',
    },
    'complaint_type_meter': {
      AppLanguage.bn: 'মিটার সমস্যা',
      AppLanguage.en: 'Meter Problem',
    },
    'complaint_type_bill': {
      AppLanguage.bn: 'বিল সমস্যা',
      AppLanguage.en: 'Billing Issue',
    },
    'complaint_type_wire': {
      AppLanguage.bn: 'তার ছেঁড়া / বিপজ্জনক',
      AppLanguage.en: 'Broken / Dangerous Wire',
    },
    'complaint_type_other': {
      AppLanguage.bn: 'অন্যান্য',
      AppLanguage.en: 'Other',
    },
    // ===== Tariff Screen =====
    'tariff_title': {
      AppLanguage.bn: 'বিদ্যুৎ বিলের ট্যারিফ',
      AppLanguage.en: 'Electricity Tariff',
    },
    'tariff_tab_list': {
      AppLanguage.bn: 'ট্যারিফ তালিকা',
      AppLanguage.en: 'Tariff List',
    },
    'tariff_tab_calculator': {
      AppLanguage.bn: 'ক্যালকুলেটর',
      AppLanguage.en: 'Calculator',
    },
    'tariff_info': {
      AppLanguage.bn: 'গৃহস্থালি বিল ধাপে ধাপে হিসাব হয়। অন্যান্য শ্রেণীতে একক (ফ্ল্যাট) রেট প্রযোজ্য।',
      AppLanguage.en: 'Residential bills are calculated progressively. Other categories use a flat rate.',
    },
    'tariff_col_category': {
      AppLanguage.bn: 'শ্রেণী',
      AppLanguage.en: 'Category',
    },
    'tariff_col_rate': {
      AppLanguage.bn: 'রেট (৳/ইউনিট)',
      AppLanguage.en: 'Rate (৳/Unit)',
    },
    'tariff_col_rate_short': {
      AppLanguage.bn: 'রেট',
      AppLanguage.en: 'Rate',
    },
    'tariff_col_units': {
      AppLanguage.bn: 'ইউনিট',
      AppLanguage.en: 'Units',
    },
    'tariff_col_charge': {
      AppLanguage.bn: 'চার্জ (৳)',
      AppLanguage.en: 'Charge (৳)',
    },
    'tariff_footnote': {
      AppLanguage.bn: '* তথ্য পরিবর্তনযোগ্য। সর্বশেষ আপডেটের জন্য নিকটস্থ অফিসে যোগাযোগ করুন।',
      AppLanguage.en: '* Rates are subject to change. Contact the nearest office for the latest update.',
    },
    'tariff_calc_title': {
      AppLanguage.bn: 'ধাপভিত্তিক বিল ক্যালকুলেটর',
      AppLanguage.en: 'Progressive Slab Calculator',
    },
    'tariff_calc_subtitle': {
      AppLanguage.bn: 'মোট ইউনিট দিন — ট্যারিফ অনুযায়ী ধাপে ধাপে ভাগ করে চার্জ দেখাবে',
      AppLanguage.en: 'Enter total units — charges will be split across tariff slabs',
    },
    'tariff_unit_label': {
      AppLanguage.bn: 'মোট ইউনিট (kWh)',
      AppLanguage.en: 'Total Units (kWh)',
    },
    'tariff_unit_hint': {
      AppLanguage.bn: 'যেমন: ৩৩০',
      AppLanguage.en: 'e.g. 330',
    },
    'tariff_calc_button': {
      AppLanguage.bn: 'হিসাব করুন',
      AppLanguage.en: 'Calculate',
    },
    'tariff_calc_reset': {
      AppLanguage.bn: 'রিসেট',
      AppLanguage.en: 'Reset',
    },
    'tariff_slab_breakdown': {
      AppLanguage.bn: 'ধাপভিত্তিক বিভাজন',
      AppLanguage.en: 'slab breakdown',
    },
    'tariff_calc_notice': {
      AppLanguage.bn: 'নিচের হিসাব শুধুমাত্র ইউনিট চার্জের। প্রকৃত বিলে মিটার ভাড়া, ডিমান্ড চার্জ, ভ্যাট ও অন্যান্য চার্জ আলাদাভাবে যোগ হবে।',
      AppLanguage.en: 'The amounts below show unit charges only. Actual bills include meter rent, demand charge, VAT, and other charges.',
    },
    'tariff_total_unit_charge': {
      AppLanguage.bn: 'মোট ইউনিট চার্জ',
      AppLanguage.en: 'Total Unit Charge',
    },
    'tariff_total_notice': {
      AppLanguage.bn: '(শুধু ইউনিট চার্জ, অন্যান্য বাদে)',
      AppLanguage.en: '(Unit charge only, excl. others)',
    },
    'tariff_other_charges_title': {
      AppLanguage.bn: 'এর সাথে নিচের চার্জগুলো যোগ হবে:',
      AppLanguage.en: 'Additional charges will be added:',
    },
    'tariff_calc_disclaimer': {
      AppLanguage.bn: '* এই হিসাব আনুমানিক। বিস্তারিত জানতে নিকটস্থ অফিসে যোগাযোগ করুন।',
      AppLanguage.en: '* This is an estimate only. Contact the nearest office for details.',
    },
    'tariff_invalid_unit': {
      AppLanguage.bn: 'সঠিক ইউনিট সংখ্যা দিন',
      AppLanguage.en: 'Please enter a valid unit amount',
    },
    'complaint_type_no_electricity': {
      AppLanguage.bn: 'এলাকায় বিদ্যুৎ নেই',
      AppLanguage.en: 'No electricity in the area',
    },
    'complaint_type_broken_meter_wire': {
      AppLanguage.bn: 'মিটারের তার ছেড়া',
      AppLanguage.en: 'Meter wire broken',
    },
    'complaint_type_intermittent_power': {
      AppLanguage.bn: 'বিদ্যুৎ আসা যাওয়া করে',
      AppLanguage.en: 'Intermittent power supply',
    },
    'complaint_type_transformer_noise': {
      AppLanguage.bn: 'ট্রান্সফরমারে শব্দ হয়ে বিদ্যুৎ নেই',
      AppLanguage.en: 'Transformer noise / no electricity',
    },
    'complaint_type_tree_on_mainline': {
      AppLanguage.bn: 'মেইন লাইনের উপর বাঁশ/গাছ পড়েছে',
      AppLanguage.en: 'Bamboo/tree fallen on main line',
    },
    'complaint_type_broken_burnt_meter': {
      AppLanguage.bn: 'মিটার ভাঙ্গা/পুড়া',
      AppLanguage.en: 'Meter broken or burnt',
    },
    'complaint_type_low_voltage': {
      AppLanguage.bn: 'ভোল্টেজ কম',
      AppLanguage.en: 'Low voltage',
    },
    'complaint_type_high_voltage': {
      AppLanguage.bn: 'ভোল্টেজ বেশি',
      AppLanguage.en: 'High voltage',
    },
    'complaint_type_phase_missing': {
      AppLanguage.bn: '১ফেজ/২ফেজ এ বিদ্যুৎ নেই',
      AppLanguage.en: '1 phase / 2 phase power missing',
    },
    'complaint_type_electrified_house': {
      AppLanguage.bn: 'ঘর বিদ্যুতায়িত হয়ে গিয়েছে',
      AppLanguage.en: 'House electrified',
    },
    'complaint_type_fire': {
      AppLanguage.bn: 'আগুন লেগেছে',
      AppLanguage.en: 'Fire outbreak',
    },
    'complaint_type_broken_pole': {
      AppLanguage.bn: 'পোল/খুঁটি ভেঙ্গে গিয়েছে',
      AppLanguage.en: 'Pole/pillar broken',
    },
    'complaint_type_leaning_pole': {
      AppLanguage.bn: 'পোল হেলে গিয়েছে',
      AppLanguage.en: 'Pole leaning/tilted',
    },

    // ===== Signup স্ক্রিন =====
    'signup_title': {
      AppLanguage.bn: 'অ্যাকাউন্ট তৈরি করুন',
      AppLanguage.en: 'Create Account',
    },
    'signup_subtitle': {
      AppLanguage.bn: 'FPBS eService ব্যবহার করতে নিচের তথ্যগুলো পূরণ করুন',
      AppLanguage.en: 'Fill in the details below to use FPBS eService',
    },
    'signup_section_personal': {
      AppLanguage.bn: 'ব্যক্তিগত তথ্য',
      AppLanguage.en: 'Personal Information',
    },
    'signup_full_name': {
      AppLanguage.bn: 'পূর্ণ নাম *',
      AppLanguage.en: 'Full Name *',
    },
    'signup_full_name_hint': {
      AppLanguage.bn: 'আপনার পূর্ণ নাম লিখুন',
      AppLanguage.en: 'Enter your full name',
    },
    'signup_err_name': {
      AppLanguage.bn: 'নাম দিন',
      AppLanguage.en: 'Please enter your name',
    },
    'signup_err_name_short': {
      AppLanguage.bn: 'নাম অন্তত ৩ অক্ষরের হতে হবে',
      AppLanguage.en: 'Name must be at least 3 characters',
    },
    'signup_father_name': {
      AppLanguage.bn: 'পিতার নাম *',
      AppLanguage.en: "Father's Name *",
    },
    'signup_father_name_hint': {
      AppLanguage.bn: 'পিতার পূর্ণ নাম লিখুন',
      AppLanguage.en: "Enter father's full name",
    },
    'signup_err_father_name': {
      AppLanguage.bn: 'পিতার নাম দিন',
      AppLanguage.en: "Please enter father's name",
    },
    'signup_err_father_name_short': {
      AppLanguage.bn: 'পিতার নাম অন্তত ৩ অক্ষরের হতে হবে',
      AppLanguage.en: "Father's name must be at least 3 characters",
    },
    'signup_account_meter': {
      AppLanguage.bn: 'একাউন্ট নম্বর / মিটার নম্বর *',
      AppLanguage.en: 'Account No. / Meter No. *',
    },
    'signup_account_meter_hint': {
      AppLanguage.bn: 'একাউন্ট বা মিটার নম্বর লিখুন',
      AppLanguage.en: 'Enter account or meter number',
    },
    'signup_err_meter': {
      AppLanguage.bn: 'একাউন্ট / মিটার নম্বর দিন',
      AppLanguage.en: 'Please enter account/meter number',
    },
    'signup_err_meter_short': {
      AppLanguage.bn: 'সঠিক নম্বর দিন (কমপক্ষে ৪ সংখ্যা)',
      AppLanguage.en: 'Enter a valid number (at least 4 digits)',
    },
    'signup_email': {
      AppLanguage.bn: 'ইমেইল *',
      AppLanguage.en: 'Email *',
    },
    'signup_email_hint': {
      AppLanguage.bn: 'example@email.com',
      AppLanguage.en: 'example@email.com',
    },
    'signup_err_email': {
      AppLanguage.bn: 'ইমেইল দিন',
      AppLanguage.en: 'Please enter email',
    },
    'signup_err_email_invalid': {
      AppLanguage.bn: 'সঠিক ইমেইল ঠিকানা দিন',
      AppLanguage.en: 'Enter a valid email address',
    },
    'signup_section_office': {
      AppLanguage.bn: 'অফিস ও এলাকার তথ্য',
      AppLanguage.en: 'Office & Area Information',
    },
    'signup_office_subtitle': {
      AppLanguage.bn: 'আপনার জেলা ও সংশ্লিষ্ট অফিস নির্বাচন করুন',
      AppLanguage.en: 'Select your district and related office',
    },
    'signup_district': {
      AppLanguage.bn: 'জেলা *',
      AppLanguage.en: 'District *',
    },
    'signup_district_hint': {
      AppLanguage.bn: 'আপনার জেলা বাছাই করুন',
      AppLanguage.en: 'Select your district',
    },
    'signup_err_district': {
      AppLanguage.bn: 'জেলা বাছাই করুন',
      AppLanguage.en: 'Please select district',
    },
    'signup_office': {
      AppLanguage.bn: 'আপনার অফিস *',
      AppLanguage.en: 'Your Office *',
    },
    'signup_office_select_hint': {
      AppLanguage.bn: 'যে অফিসের আওতায় আপনার সংযোগ রয়েছে সেটি বাছাই করুন',
      AppLanguage.en: 'Select the office that covers your connection',
    },
    'signup_office_hint': {
      AppLanguage.bn: 'অফিস বাছাই করুন',
      AppLanguage.en: 'Select office',
    },
    'signup_err_office': {
      AppLanguage.bn: 'অনুগ্রহ করে আপনার সংশ্লিষ্ট অফিস বাছাই করুন',
      AppLanguage.en: 'Please select your related office',
    },
    'signup_office_assigned': {
      AppLanguage.bn: 'অফিস নির্ধারিত হয়েছে ✓',
      AppLanguage.en: 'Office assigned ✓',
    },
    'signup_office_code': {
      AppLanguage.bn: 'কোড',
      AppLanguage.en: 'Code',
    },
    'signup_address_section': {
      AppLanguage.bn: 'ঠিকানার বিস্তারিত লিখুন',
      AppLanguage.en: 'Enter Address Details',
    },
    'signup_thana': {
      AppLanguage.bn: 'থানা *',
      AppLanguage.en: 'Thana *',
    },
    'signup_thana_hint': {
      AppLanguage.bn: 'যেমন: ফরিদপুর সদর',
      AppLanguage.en: 'e.g. Faridpur Sadar',
    },
    'signup_err_thana': {
      AppLanguage.bn: 'থানার নাম লিখুন',
      AppLanguage.en: 'Please enter thana name',
    },
    'signup_union': {
      AppLanguage.bn: 'ইউনিয়ন / পৌরসভা *',
      AppLanguage.en: 'Union / Municipality *',
    },
    'signup_union_hint': {
      AppLanguage.bn: 'যেমন: নগরকান্দা ইউনিয়ন',
      AppLanguage.en: 'e.g. Nagarkanda Union',
    },
    'signup_err_union': {
      AppLanguage.bn: 'ইউনিয়ন বা পৌরসভার নাম লিখুন',
      AppLanguage.en: 'Please enter union or municipality name',
    },
    'signup_village': {
      AppLanguage.bn: 'গ্রাম / মহল্লা *',
      AppLanguage.en: 'Village / Locality *',
    },
    'signup_village_hint': {
      AppLanguage.bn: 'যেমন: উত্তর পাড়া',
      AppLanguage.en: 'e.g. North Para',
    },
    'signup_err_village': {
      AppLanguage.bn: 'গ্রাম বা মহল্লার নাম লিখুন',
      AppLanguage.en: 'Please enter village or locality name',
    },
    'signup_section_password': {
      AppLanguage.bn: 'পাসওয়ার্ড সেট করুন',
      AppLanguage.en: 'Set Password',
    },
    'signup_terms': {
      AppLanguage.bn: 'আমি শর্তাবলী ও গোপনীয়তা নীতিতে সম্মত',
      AppLanguage.en: 'I agree to the Terms & Privacy Policy',
    },
    'signup_err_terms': {
      AppLanguage.bn: 'শর্তাবলীতে সম্মত হওয়া প্রয়োজন',
      AppLanguage.en: 'You must agree to the terms',
    },
    'signup_button': {
      AppLanguage.bn: 'অ্যাকাউন্ট তৈরি করুন',
      AppLanguage.en: 'Create Account',
    },
    'signup_success': {
      AppLanguage.bn: 'অ্যাকাউন্ট সফলভাবে তৈরি হয়েছে! ইমেইল যাচাই করুন।',
      AppLanguage.en: 'Account created successfully! Please verify your email.',
    },
    'signup_badge_hq': {
      AppLanguage.bn: 'সদর',
      AppLanguage.en: 'HQ',
    },
    'signup_badge_zonal': {
      AppLanguage.bn: 'জোনাল',
      AppLanguage.en: 'Zonal',
    },
    'signup_badge_subzonal': {
      AppLanguage.bn: 'সাব-জোনাল',
      AppLanguage.en: 'Sub-Zonal',
    },
    'err_email_in_use': {
      AppLanguage.bn: 'এই ইমেইল দিয়ে আগেই অ্যাকাউন্ট আছে',
      AppLanguage.en: 'An account with this email already exists',
    },
    'err_unknown': {
      AppLanguage.bn: 'অপ্রত্যাশিত সমস্যা হয়েছে। আবার চেষ্টা করুন।',
      AppLanguage.en: 'An unexpected error occurred. Please try again.',
    },

    // ===== Profile স্ক্রিন =====
    'profile_title': {
      AppLanguage.bn: 'আমার প্রোফাইল',
      AppLanguage.en: 'My Profile',
    },
    'profile_edit_title': {
      AppLanguage.bn: 'প্রোফাইল সম্পাদনা',
      AppLanguage.en: 'Edit Profile',
    },
    'profile_update_success': {
      AppLanguage.bn: '✅ প্রোফাইল সফলভাবে আপডেট হয়েছে',
      AppLanguage.en: '✅ Profile updated successfully',
    },
    'account_info': {
      AppLanguage.bn: 'একাউন্ট তথ্য',
      AppLanguage.en: 'Account Information',
    },
    'quick_actions': {
      AppLanguage.bn: 'দ্রুত সেবা',
      AppLanguage.en: 'Quick Actions',
    },
    'save_changes': {
      AppLanguage.bn: 'পরিবর্তন সংরক্ষণ করুন',
      AppLanguage.en: 'Save Changes',
    },
    'current_password': {
      AppLanguage.bn: 'বর্তমান পাসওয়ার্ড *',
      AppLanguage.en: 'Current Password *',
    },
    'notification_settings': {
      AppLanguage.bn: 'নোটিফিকেশন',
      AppLanguage.en: 'Notifications',
    },
    'help_support': {
      AppLanguage.bn: 'সহায়তা ও যোগাযোগ',
      AppLanguage.en: 'Help & Support',
    },
    'help_email_error': {
      AppLanguage.bn: 'ইমেইল অ্যাপ খোলা যায়নি',
      AppLanguage.en: 'Could not open email app',
    },
    'terms_privacy': {
      AppLanguage.bn: 'শর্তাবলী ও গোপনীয়তা',
      AppLanguage.en: 'Terms & Privacy',
    },
    'logout': {
      AppLanguage.bn: 'লগআউট',
      AppLanguage.en: 'Logout',
    },
    'logout_confirm': {
      AppLanguage.bn: 'আপনি কি লগআউট করতে চান?',
      AppLanguage.en: 'Are you sure you want to logout?',
    },
    'cancel': {
      AppLanguage.bn: 'বাতিল',
      AppLanguage.en: 'Cancel',
    },

    // ===== Emergency Contact স্ক্রিন =====
    'emergency_contact_title': {
      AppLanguage.bn: 'জরুরি যোগাযোগ',
      AppLanguage.en: 'Emergency Contact',
    },
    'emergency_search_hint': {
      AppLanguage.bn: 'অফিস বা এলাকার নাম দিয়ে খুঁজুন...',
      AppLanguage.en: 'Search by office or area name...',
    },
    'emergency_result_found': {
      AppLanguage.bn: 'টি ফলাফল পাওয়া গেছে',
      AppLanguage.en: 'result(s) found',
    },
    'emergency_no_result': {
      AppLanguage.bn: 'কোনো ফলাফল পাওয়া যায়নি',
      AppLanguage.en: 'No results found',
    },
    'emergency_call_failed': {
      AppLanguage.bn: 'কল করা সম্ভব হয়নি',
      AppLanguage.en: 'Could not make the call',
    },
  }; // ← এখানেই _strings map শেষ


  static String get(String key) {
    return _strings[key]?[appLanguage.value] ?? key;
  }
}