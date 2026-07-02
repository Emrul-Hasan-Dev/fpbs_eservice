import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_colors.dart';
import '../core/app_language.dart';
import '../core/language_toggle.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String s(String key) => AppStrings.get(key);

  final _user = FirebaseAuth.instance.currentUser;
  Map<String, dynamic>? _userData;
  bool _isLoading = true;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (_user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_user!.uid)
          .get();
      if (doc.exists && mounted) {
        setState(() {
          _userData = doc.data();
          _notificationsEnabled =
              _userData?['notificationsEnabled'] ?? true;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ══════════════════════════════════════════
  //  LOGOUT
  // ══════════════════════════════════════════
  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(s('logout'), style: const TextStyle(fontWeight: FontWeight.w700)),
        content: Text(s('logout_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s('cancel'),
                style: const TextStyle(color: AppColors.textGrey)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(s('logout')),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════
  //  PROFILE EDIT (পেনসিল আইকন)
  // ══════════════════════════════════════════
  void _openEditProfile() {
    final nameCtrl =
    TextEditingController(text: _userData?['name'] ?? '');
    final fatherCtrl =
    TextEditingController(text: _userData?['fatherName'] ?? '');
    final thanaCtrl =
    TextEditingController(text: _userData?['thana'] ?? '');
    final unionCtrl =
    TextEditingController(text: _userData?['union'] ?? '');
    final villageCtrl =
    TextEditingController(text: _userData?['village'] ?? '');
    final formKey = GlobalKey<FormState>();
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(s('profile_edit_title'),
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700,
                          color: AppColors.textDark)),
                  const SizedBox(height: 20),

                  _editField(nameCtrl, s('signup_full_name'),
                      Icons.person_outline, (v) {
                        if (v == null || v.trim().isEmpty) return s('signup_err_name');
                        return null;
                      }),
                  const SizedBox(height: 14),
                  _editField(fatherCtrl, s('signup_father_name'),
                      Icons.person_outline, (v) {
                        if (v == null || v.trim().isEmpty) return s('signup_err_father_name');
                        return null;
                      }),
                  const SizedBox(height: 14),
                  _editField(thanaCtrl, s('signup_thana'),
                      Icons.account_balance_outlined, (v) {
                        if (v == null || v.trim().isEmpty) return s('signup_err_thana');
                        return null;
                      }),
                  const SizedBox(height: 14),
                  _editField(unionCtrl, s('signup_union'),
                      Icons.villa_outlined, (v) {
                        if (v == null || v.trim().isEmpty) return s('signup_err_union');
                        return null;
                      }),
                  const SizedBox(height: 14),
                  _editField(villageCtrl, s('signup_village'),
                      Icons.house_outlined, (v) {
                        if (v == null || v.trim().isEmpty) return s('signup_err_village');
                        return null;
                      }),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: saving
                          ? null
                          : () async {
                        if (!formKey.currentState!.validate()) return;
                        setModalState(() => saving = true);
                        try {
                          await FirebaseFirestore.instance
                              .collection('users')
                              .doc(_user!.uid)
                              .update({
                            'name': nameCtrl.text.trim(),
                            'fatherName': fatherCtrl.text.trim(),
                            'thana': thanaCtrl.text.trim(),
                            'union': unionCtrl.text.trim(),
                            'village': villageCtrl.text.trim(),
                            'updatedAt': FieldValue.serverTimestamp(),
                          });
                          await _user!.updateDisplayName(
                              nameCtrl.text.trim());
                          if (!mounted) return;
                          Navigator.pop(ctx);
                          _loadUserData();
                          _snack(s('profile_update_success'), isError: false);
                        } catch (_) {
                          _snack(s('err_unknown'));
                        } finally {
                          setModalState(() => saving = false);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: saving
                          ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                          : Text(s('save_changes'),
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════
  //  CHANGE PASSWORD
  // ══════════════════════════════════════════
  void _openChangePassword() {
    final currentCtrl = TextEditingController();
    final newCtrl     = TextEditingController();
    final confirmCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool saving = false;
    bool obscureCurrent = true;
    bool obscureNew     = true;
    bool obscureConfirm = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Text(s('change_password'),
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700,
                          color: AppColors.textDark)),
                  const SizedBox(height: 20),

                  // বর্তমান পাসওয়ার্ড
                  _passField(
                    ctrl: currentCtrl,
                    label: s('current_password'),
                    obscure: obscureCurrent,
                    toggle: () => setModalState(
                            () => obscureCurrent = !obscureCurrent),
                    validator: (v) {
                      if (v == null || v.isEmpty) return s('err_password_required');
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // নতুন পাসওয়ার্ড
                  _passField(
                    ctrl: newCtrl,
                    label: s('new_password_label'),
                    obscure: obscureNew,
                    toggle: () =>
                        setModalState(() => obscureNew = !obscureNew),
                    validator: (v) {
                      if (v == null || v.isEmpty) return s('err_password_required');
                      if (v.length < 6) return s('err_password_short');
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // নিশ্চিত পাসওয়ার্ড
                  _passField(
                    ctrl: confirmCtrl,
                    label: s('confirm_password_label'),
                    obscure: obscureConfirm,
                    toggle: () => setModalState(
                            () => obscureConfirm = !obscureConfirm),
                    validator: (v) {
                      if (v == null || v.isEmpty) return s('err_password_required');
                      if (v != newCtrl.text) return s('err_password_mismatch');
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: saving
                          ? null
                          : () async {
                        if (!formKey.currentState!.validate()) return;
                        setModalState(() => saving = true);
                        try {
                          // Re-authenticate
                          final cred = EmailAuthProvider.credential(
                            email: _user!.email!,
                            password: currentCtrl.text,
                          );
                          await _user!.reauthenticateWithCredential(cred);
                          await _user!.updatePassword(newCtrl.text);
                          if (!mounted) return;
                          Navigator.pop(ctx);
                          _snack(s('password_reset_success'), isError: false);
                        } on FirebaseAuthException catch (e) {
                          if (e.code == 'wrong-password') {
                            _snack(s('err_wrong_credentials'));
                          } else {
                            _snack(s('err_unknown'));
                          }
                        } finally {
                          setModalState(() => saving = false);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: saving
                          ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                          : Text(s('update_password'),
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════
  //  NOTIFICATION TOGGLE
  // ══════════════════════════════════════════
  Future<void> _toggleNotification(bool value) async {
    setState(() => _notificationsEnabled = value);
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(_user!.uid)
          .update({'notificationsEnabled': value});
    } catch (_) {
      setState(() => _notificationsEnabled = !value);
      _snack(s('err_unknown'));
    }
  }

  // ══════════════════════════════════════════
  //  HELP & SUPPORT — EMAIL
  // ══════════════════════════════════════════
  Future<void> _openHelpEmail() async {
    final email = Uri(
      scheme: 'mailto',
      path: 'support@fpbs.gov.bd',
      queryParameters: {
        'subject': 'FPBS eService — সহায়তা প্রয়োজন',
        'body':
        'গ্রাহকের নাম: ${_userData?['name'] ?? ''}\n'
            'একাউন্ট নম্বর: ${_userData?['accountNumber'] ?? ''}\n'
            'ফোন: ${_userData?['phone'] ?? ''}\n\n'
            'সমস্যার বিবরণ:\n',
      },
    );
    if (await canLaunchUrl(email)) {
      await launchUrl(email);
    } else {
      _snack(s('help_email_error'));
    }
  }

  // ══════════════════════════════════════════
  //  TERMS & PRIVACY
  // ══════════════════════════════════════════
  void _showTerms() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(s('terms_privacy'),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700,
                        color: AppColors.textDark)),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  controller: ctrl,
                  padding: const EdgeInsets.all(20),
                  children: [
                    _termsSection('১. সেবার শর্তাবলী',
                        'ফরিদপুর পল্লী বিদ্যুৎ সমিতি (FPBS) eService অ্যাপটি শুধুমাত্র নিবন্ধিত গ্রাহকদের জন্য। এই অ্যাপের মাধ্যমে প্রদত্ত তথ্য শুধুমাত্র সরকারি বিদ্যুৎ সেবা গ্রহণের জন্য ব্যবহারযোগ্য।'),
                    _termsSection('২. তথ্যের গোপনীয়তা',
                        'আপনার ব্যক্তিগত তথ্য, একাউন্ট নম্বর ও যোগাযোগের তথ্য সম্পূর্ণ গোপন রাখা হবে। তৃতীয় কোনো পক্ষের সাথে শেয়ার করা হবে না।'),
                    _termsSection('৩. ব্যবহারকারীর দায়িত্ব',
                        'অ্যাকাউন্টের নিরাপত্তার জন্য আপনি নিজেই দায়িত্বশীল। পাসওয়ার্ড কারো সাথে শেয়ার করবেন না এবং সন্দেহজনক কার্যক্রম দেখলে অবিলম্বে যোগাযোগ করুন।'),
                    _termsSection('৪. অভিযোগ নীতি',
                        'দাখিলকৃত অভিযোগ ৭২ কর্মঘণ্টার মধ্যে প্রক্রিয়া করা হবে। মিথ্যা বা বিভ্রান্তিকর অভিযোগের ক্ষেত্রে একাউন্ট স্থগিত করা হতে পারে।'),
                    _termsSection('৫. পরিবর্তন ও আপডেট',
                        'FPBS যেকোনো সময় এই শর্তাবলী পরিবর্তন করার অধিকার সংরক্ষণ করে। পরিবর্তনের ক্ষেত্রে ব্যবহারকারীকে অবহিত করা হবে।'),
                    _termsSection('৬. যোগাযোগ',
                        'যেকোনো প্রশ্নের জন্য: support@fpbs.gov.bd অথবা ০১XXX-XXXXXX নম্বরে যোগাযোগ করুন।'),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════
  //  BUILD
  // ══════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguage,
      builder: (context, _, __) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          title: Text(s('profile_title'),
              style: const TextStyle(
                  color: Colors.white, fontSize: 16,
                  fontWeight: FontWeight.w600)),
          actions: [
            // পেনসিল আইকন — প্রোফাইল এডিট
            IconButton(
              icon: const Icon(Icons.edit_outlined,
                  color: Colors.white, size: 22),
              onPressed: _openEditProfile,
              tooltip: s('profile_edit_title'),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 8),
              child: Center(child: LanguageToggle()),
            ),
          ],
        ),
        body: _isLoading
            ? const Center(
            child: CircularProgressIndicator(color: AppColors.primary))
            : SingleChildScrollView(
          child: Column(
            children: [
              // ── Avatar Header ──
              _buildHeader(),

              const SizedBox(height: 16),

              // ── Account Info ──
              _sectionCard(
                title: s('account_info'),
                children: [
                  _infoRow(Icons.badge_outlined,
                      s('account_number'), _userData?['accountNumber']),
                  _infoRow(Icons.email_outlined,
                      s('signup_email'), _userData?['email']),
                  _infoRow(Icons.phone_outlined,
                      s('phone_label'), _userData?['phone']),
                  _infoRow(Icons.person_outline,
                      s('signup_father_name'), _userData?['fatherName']),
                  _infoRow(Icons.location_on_outlined,
                      s('address'),
                      [
                        _userData?['village'],
                        _userData?['union'],
                        _userData?['thana'],
                        _userData?['district'],
                      ].where((e) => e != null && e.toString().isNotEmpty)
                          .join(', ')),
                  _infoRow(Icons.business_outlined,
                      s('signup_office'), _userData?['officeName']),
                ],
              ),

              const SizedBox(height: 12),

              // ── Quick Actions ──
              _sectionCard(
                title: s('quick_actions'),
                children: [
                  // পাসওয়ার্ড পরিবর্তন
                  _actionTile(
                    icon: Icons.lock_outline,
                    iconColor: AppColors.primary,
                    title: s('change_password'),
                    onTap: _openChangePassword,
                  ),

                  // নোটিফিকেশন
                  _notificationTile(),

                  // Help & Support
                  _actionTile(
                    icon: Icons.help_outline,
                    iconColor: const Color(0xFF0891B2),
                    title: s('help_support'),
                    subtitle: 'support@fpbs.gov.bd',
                    onTap: _openHelpEmail,
                  ),

                  // Terms & Privacy
                  _actionTile(
                    icon: Icons.description_outlined,
                    iconColor: const Color(0xFF059669),
                    title: s('terms_privacy'),
                    onTap: _showTerms,
                    showDivider: false,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // ── Logout Button ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _showLogoutDialog,
                    icon: const Icon(Icons.logout,
                        color: Colors.red, size: 20),
                    label: Text(s('logout'),
                        style: const TextStyle(
                            color: Colors.red,
                            fontSize: 15,
                            fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),
              Text('FPBS eService • v1.0.0',
                  style: TextStyle(
                      fontSize: 12, color: Colors.grey.shade400)),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ── Avatar Header Widget ──
  Widget _buildHeader() => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [AppColors.primary, AppColors.primaryLight],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
    child: Column(
      children: [
        CircleAvatar(
          radius: 38,
          backgroundColor: Colors.white.withValues(alpha: 0.2),
          child: Text(
            (_userData?['name'] ?? 'U').isNotEmpty
                ? (_userData?['name'] as String).substring(0, 1).toUpperCase()
                : 'U',
            style: const TextStyle(
                fontSize: 32, color: Colors.white,
                fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 12),
        Text(_userData?['name'] ?? '',
            style: const TextStyle(
                fontSize: 18, color: Colors.white,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(_userData?['officeName'] ?? '',
            style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.8)),
            textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _userData?['accountNumber'] ?? '',
            style: const TextStyle(
                fontSize: 12, color: Colors.white,
                fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  // ── Section Card ──
  Widget _sectionCard({
    required String title,
    required List<Widget> children,
  }) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textGrey,
                      letterSpacing: 0.5)),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(children: children),
            ),
          ],
        ),
      );

  // ── Info Row ──
  Widget _infoRow(IconData icon, String label, String? value) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textGrey)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textDark,
                        fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Action Tile ──
  Widget _actionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool showDivider = true,
  }) =>
      Column(
        children: [
          ListTile(
            onTap: onTap,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            title: Text(title,
                style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w500)),
            subtitle: subtitle != null
                ? Text(subtitle,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textGrey))
                : null,
            trailing: const Icon(Icons.chevron_right,
                color: AppColors.textGrey, size: 20),
          ),
          if (showDivider)
            const Divider(height: 1, indent: 60, endIndent: 16),
        ],
      );

  // ── Notification Tile ──
  Widget _notificationTile() => Column(
    children: [
      ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.notifications_outlined,
              size: 20, color: Color(0xFFF59E0B)),
        ),
        title: Text(s('notification_settings'),
            style: const TextStyle(
                fontSize: 14,
                color: AppColors.textDark,
                fontWeight: FontWeight.w500)),
        trailing: Switch(
          value: _notificationsEnabled,
          onChanged: _toggleNotification,
          activeColor: AppColors.primary,
        ),
      ),
      const Divider(height: 1, indent: 60, endIndent: 16),
    ],
  );

  // ── Helper: Edit Field ──
  Widget _editField(
      TextEditingController ctrl,
      String label,
      IconData icon,
      String? Function(String?)? validator,
      ) =>
      TextFormField(
        controller: ctrl,
        validator: validator,
        style: const TextStyle(fontSize: 14, color: AppColors.textDark),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 20, color: AppColors.textGrey),
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: AppColors.accent, width: 1.4)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
              const BorderSide(color: Colors.redAccent, width: 1.2)),
        ),
      );

  // ── Helper: Password Field ──
  Widget _passField({
    required TextEditingController ctrl,
    required String label,
    required bool obscure,
    required VoidCallback toggle,
    String? Function(String?)? validator,
  }) =>
      TextFormField(
        controller: ctrl,
        obscureText: obscure,
        validator: validator,
        style: const TextStyle(fontSize: 14, color: AppColors.textDark),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.lock_outline,
              size: 20, color: AppColors.textGrey),
          suffixIcon: IconButton(
            icon: Icon(
              obscure
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              size: 20,
              color: AppColors.textGrey,
            ),
            onPressed: toggle,
          ),
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                  color: AppColors.accent, width: 1.4)),
          errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
              const BorderSide(color: Colors.redAccent, width: 1.2)),
        ),
      );

  // ── Terms Section ──
  Widget _termsSection(String title, String content) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark)),
        const SizedBox(height: 6),
        Text(content,
            style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textGrey,
                height: 1.6)),
      ],
    ),
  );

  // ── Snackbar ──
  void _snack(String msg, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
    ));
  }
}