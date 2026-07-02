import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';
import 'package:fpbs_eservice/Screens/signup_screen.dart';
import '../core/app_colors.dart';
import '../core/app_language.dart';
import '../core/breb_footer-badge.dart';
import '../core/language_toggle.dart';
import '../providers/auth_provider.dart';
import 'forgot_ password_screen.dart';
import 'home_screen.dart';

// =====================================================================
// LOGIN SCREEN
// AuthProvider এর মাধ্যমে লগইন হ্যান্ডেল করা হয়েছে।
// এখন ডামি লজিক দিয়ে কাজ করছে (auth_provider.dart ফাইলে)।
// Firebase Console সেটাপ করার পর auth_provider.dart ফাইলে গিয়ে
// commented অংশগুলো uncomment করলেই Firebase Auth যুক্ত হয়ে যাবে।
// এই ফাইলে কোনো পরিবর্তন লাগবে না।
// =====================================================================
class LoginScreen extends StatefulWidget {
  final String? successMessage;
  final String? prefillPhone;

  const LoginScreen({
    super.key,
    this.successMessage,
    this.prefillPhone,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  // Card slide-in animation
  late AnimationController _cardController;
  late Animation<Offset> _cardSlideAnimation;
  late Animation<double> _cardFadeAnimation;

  @override
  void initState() {
    super.initState();

    // SignupScreen থেকে ফোন নাম্বার পাঠানো হলে auto-fill করা হচ্ছে
    if (widget.prefillPhone != null) {
      _phoneCtrl.text = widget.prefillPhone!;
    }

    // কার্ড এন্ট্রি অ্যানিমেশন
    _cardController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _cardSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cardController,
      curve: Curves.easeOutCubic,
    ));

    _cardFadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _cardController,
        curve: Curves.easeIn,
      ),
    );

    _cardController.forward();

    // SignupScreen থেকে success message এলে দেখানো হচ্ছে
    if (widget.successMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showSuccessSnackbar(widget.successMessage!);
      });
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _cardController.dispose();
    super.dispose();
  }

  // ===== লগইন হ্যান্ডলার =====
  // সব Firebase/Auth লজিক AuthProvider এর ভেতরে আছে (lib/providers/auth_provider.dart)।
  // এখানে শুধু ফলাফল (success/fail) অনুযায়ী UI আপডেট হচ্ছে।
  Future<void> _handleLogin() async {
    // সব ফিল্ড ভ্যালিডেট করে
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final phone = _phoneCtrl.text.trim();
    final password = _passwordCtrl.text;

    // AuthProvider এর মাধ্যমে লগইন করা হচ্ছে
    final success = await context.read<AuthProvider>().login(
      phone: phone,
      password: password,
    );

    if (!mounted) return;

    if (success) {
      _showSuccessSnackbar(
        AppStrings.get('login_success'),
      );

      // লগইন সফল হলে HomeScreen এ চলে যাবে
      // pushReplacement ব্যবহার করা হয়েছে যাতে ব্যাক বাটনে আবার লগইন স্ক্রিনে ফিরে না আসে
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      // AuthProvider থেকে error code নিয়ে বাংলা/ইংলিশ মেসেজ বানানো হচ্ছে
      final errorCode = context.read<AuthProvider>().errorCode ?? '';
      _showErrorSnackbar(_getFirebaseErrorMessage(errorCode));
    }

    if (mounted) setState(() => _isLoading = false);
  }

  // ===== Firebase Error → বাংলা/ইংলিশ Message =====
  String _getFirebaseErrorMessage(String errorCode) {
    if (errorCode.contains('user-not-found') ||
        errorCode.contains('wrong-password') ||
        errorCode.contains('invalid-credential')) {
      return AppStrings.get('err_wrong_credentials');
    } else if (errorCode.contains('too-many-requests')) {
      return AppStrings.get('err_too_many_attempts');
    } else if (errorCode.contains('network-request-failed')) {
      return AppStrings.get('err_no_internet');
    }
    return AppStrings.get('login_failed');
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(12),
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline,
                color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguage,
      builder: (context, lang, child) {
        return Scaffold(
          backgroundColor: AppColors.primaryDark,
          body: SafeArea(
            child: Column(
              children: [
                // ===== হেডার =====
                _buildHeader(),

                // ===== ফর্ম কার্ড =====
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(28),
                        topRight: Radius.circular(28),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 28, 22, 16),
                      child: SlideTransition(
                        position: _cardSlideAnimation,
                        child: FadeTransition(
                          opacity: _cardFadeAnimation,
                          child: Form(
                            key: _formKey,
                            autovalidateMode:
                            AutovalidateMode.onUserInteraction,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // ===== ফর্ম কার্ড =====
                                _buildFormCard(),
                                const SizedBox(height: 16),

                                // ===== লগইন বাটন =====
                                _buildLoginButton(),
                                const SizedBox(height: 20),

                                // ===== ডিভাইডার =====
                                _buildDivider(),
                                const SizedBox(height: 16),

                                // ===== সাইন আপ লিংক =====
                                _buildSignupLink(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ===== BREB ব্যাজ =====
                const BrebFooterBadge(),
              ],
            ),
          ),
        );
      },
    );
  }

  // ==================== হেডার ====================
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 36),
      color: AppColors.primaryDark,
      child: Stack(
        children: [
          // ব্যাকগ্রাউন্ড গ্লো
          Positioned(
            top: -30,
            right: -30,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.4),
              ),
            ),
          ),
          Positioned(
            bottom: -40,
            left: -30,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryLight.withOpacity(0.5),
              ),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // লোগো + নাম + ভাষা টগল
              Row(
                children: [
                  // লোগো
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.accent, AppColors.accentDark],
                      ),
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withOpacity(0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    // কাস্টম লোগো বসাতে:
                    // child: ClipRRect(
                    //   borderRadius: BorderRadius.circular(13),
                    //   child: Image.asset('assets/images/logo.png',
                    //       fit: BoxFit.cover),
                    // ),
                    child: const Icon(Icons.bolt,
                        size: 24, color: AppColors.primaryDark),
                  ),
                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.get('app_name'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.white,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppStrings.get('app_subtitle'),
                          style: const TextStyle(
                            fontSize: 10.5,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // ভাষা টগল
                  const LanguageToggle(),
                ],
              ),
              const SizedBox(height: 22),

              Text(
                AppStrings.get('welcome'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.get('login_subtitle'),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==================== ফর্ম কার্ড ====================
  Widget _buildFormCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ===== ফোন নাম্বার ফিল্ড =====
          _buildLabel(AppStrings.get('phone_label')),
          const SizedBox(height: 6),
          TextFormField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            maxLength: 11,
            decoration: _inputDecoration(
              hint: AppStrings.get('phone_hint'),
              icon: Icons.phone_outlined,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return AppStrings.get('err_phone_required');
              }
              // বাংলাদেশি ফোন নাম্বার ফরম্যাট: 01X-XXXXXXXX
              final regex = RegExp(r'^01[3-9]\d{8}$');
              if (!regex.hasMatch(value.trim())) {
                return AppStrings.get('err_phone_invalid');
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          // ===== পাসওয়ার্ড ফিল্ড =====
          _buildLabel(AppStrings.get('password_label')),
          const SizedBox(height: 6),
          TextFormField(
            controller: _passwordCtrl,
            obscureText: _obscurePassword,
            decoration: _inputDecoration(
              hint: '••••••••',
              icon: Icons.lock_outline,
            ).copyWith(
              counterText: '',
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                  color: const Color(0xFF94A3B8),
                ),
                onPressed: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return AppStrings.get('err_password_required');
              }
              if (value.length < 6) {
                return AppStrings.get('err_password_short');
              }
              return null;
            },
          ),
          const SizedBox(height: 10),

          // ===== ফরগট পাসওয়ার্ড বাটন =====
          // বাটনের মতো দেখতে কিন্তু underline text style
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () {
                // ForgotPasswordScreen এ navigate করা হচ্ছে
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ForgotPasswordScreen(),
                  ),
                );

                // বিকল্প হিসেবে নিচে bottom sheet ও আছে, চাইলে এটাও ব্যবহার করতে পারেন:
                // _showForgotPasswordBottomSheet();
              },
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_reset,
                        size: 14, color: AppColors.primary),
                    const SizedBox(width: 5),
                    Text(
                      AppStrings.get('forgot_password'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== ফরগট পাসওয়ার্ড Bottom Sheet (ঐচ্ছিক — চাইলে ব্যবহার করুন) =====
  // Firebase Password Reset এর জন্য ফোন নাম্বার নেবে
  // ignore: unused_element
  void _showForgotPasswordBottomSheet() {
    final resetPhoneCtrl = TextEditingController(
      text: _phoneCtrl.text, // লগইন ফিল্ডে যা আছে auto-fill
    );
    final resetFormKey = GlobalKey<FormState>();
    bool isSending = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: resetFormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // হ্যান্ডেল বার
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // আইকন + শিরোনাম
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.lock_reset,
                                color: AppColors.primary, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.get('forgot_password'),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                              Text(
                                AppStrings.get('forgot_password_subtitle'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textGrey,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // ফোন নাম্বার ফিল্ড
                      TextFormField(
                        controller: resetPhoneCtrl,
                        keyboardType: TextInputType.phone,
                        maxLength: 11,
                        decoration: _inputDecoration(
                          hint: AppStrings.get('phone_hint'),
                          icon: Icons.phone_outlined,
                        ).copyWith(counterText: ''),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return AppStrings.get('err_phone_required');
                          }
                          final regex = RegExp(r'^01[3-9]\d{8}$');
                          if (!regex.hasMatch(value.trim())) {
                            return AppStrings.get('err_phone_invalid');
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // পাঠান বাটন
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.primary,
                              AppColors.primaryLight
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding:
                            const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: isSending
                              ? null
                              : () async {
                            if (!resetFormKey.currentState!
                                .validate()) {
                              return;
                            }

                            setSheetState(() => isSending = true);

                            // AuthProvider এর মাধ্যমে পাসওয়ার্ড রিসেট
                            final success = await context
                                .read<AuthProvider>()
                                .sendPasswordResetEmail(
                              resetPhoneCtrl.text.trim(),
                            );

                            if (!mounted) return;

                            if (success) {
                              Navigator.pop(ctx);
                              _showSuccessSnackbar(
                                AppStrings.get('reset_email_sent'),
                              );
                            } else {
                              setSheetState(() => isSending = false);
                              final errorCode = context
                                  .read<AuthProvider>()
                                  .errorCode ??
                                  '';
                              _showErrorSnackbar(
                                _getFirebaseErrorMessage(errorCode),
                              );
                            }
                          },
                          child: isSending
                              ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                              : Text(
                            AppStrings.get('send_reset_link'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ==================== লগইন বাটন ====================
  Widget _buildLoginButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryLight],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
          height: 22,
          width: 22,
          child: CircularProgressIndicator(
            color: AppColors.white,
            strokeWidth: 2,
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              AppStrings.get('login_button'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward,
                size: 18, color: AppColors.white),
          ],
        ),
      ),
    );
  }

  // ==================== ডিভাইডার ====================
  Widget _buildDivider() {
    return Row(
      children: [
        const Expanded(
            child: Divider(color: AppColors.border, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            AppStrings.get('or'),
            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
          ),
        ),
        const Expanded(
            child: Divider(color: AppColors.border, thickness: 1)),
      ],
    );
  }

  // ==================== সাইন আপ লিংক ====================
  Widget _buildSignupLink() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          children: [
            TextSpan(
              text: AppStrings.get('no_account'),
              style:
              const TextStyle(fontSize: 13.5, color: AppColors.textGrey),
            ),
            TextSpan(
              text: AppStrings.get('signup_link'),
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  // SignupScreen এ navigate করা হচ্ছে
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SignupScreen(),
                    ),
                  );
                },
            ),
          ],
        ),
      ),
    );
  }

  // ==================== Helper Widgets ====================
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        color: AppColors.textGrey,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 14),
      prefixIcon: Icon(icon, size: 20, color: const Color(0xFF94A3B8)),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      counterText: '',
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }
}