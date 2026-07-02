import 'package:flutter/material.dart';
import 'app_colors.dart';

class BrebFooterBadge extends StatefulWidget {
  const BrebFooterBadge({super.key});

  @override
  State<BrebFooterBadge> createState() => _BrebFooterBadgeState();
}

class _BrebFooterBadgeState extends State<BrebFooterBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController =
    AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        final t = _shimmerController.value;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + t * 2, 0),
              end: Alignment(1 + t * 2, 0),
              colors: const [
                AppColors.primaryLight,
                AppColors.primary,
                AppColors.primaryLight,
              ],
            ),
            border: const Border(
              top: BorderSide(color: Color(0x33FBBF24), width: 1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PulseDot(controller: _shimmerController),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'ফরিদপুর পল্লী বিদ্যুৎ সমিতি, বাংলাদেশ পল্লীবিদ্যুতায়ন বোর্ডের '
                      '(BREB) আওতাধীন একটি সেবাদানকারী প্রতিষ্ঠান',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textLight,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PulseDot extends StatelessWidget {
  final AnimationController controller;
  const _PulseDot({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final opacity = 0.7 + 0.3 * (1 - (2 * controller.value - 1).abs());
        return Icon(Icons.verified_user_rounded,
            size: 14, color: AppColors.accent.withOpacity(opacity));
      },
    );
  }
}