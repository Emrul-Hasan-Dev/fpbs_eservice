import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart'; // ← নতুন যোগ
import 'login_screen.dart';
import 'home_screen.dart'; // ← নতুন যোগ

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  late AnimationController _entryController;
  late AnimationController _pulseController;
  late AnimationController _currentFlowController;

  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();

    // ===== ১. এন্ট্রি অ্যানিমেশন (লোগো) =====
    _entryController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.4, end: 1.1)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 55,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.1, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
    ]).animate(_entryController);

    _rotateAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: -0.26, end: 0.09)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 55,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.09, end: 0.0)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
    ]).animate(_entryController);

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.easeIn),
    );

    // ===== ২. পালস রিং (সার্বক্ষণিক লুপ) =====
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    )..repeat();

    // ===== ৩. বিদ্যুৎ প্রবাহ (সার্বক্ষণিক লুপ) =====
    _currentFlowController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();

    // এন্ট্রি অ্যানিমেশন শুরু
    _entryController.forward();

    // ===== ৩ সেকেন্ড পর Firebase Auth check করে navigate =====
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;

      // Firebase Auth এ কেউ logged in আছে কিনা check করুন
      final User? currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser != null) {
        // ✅ আগে থেকে logged in → সরাসরি HomeScreen এ যাবে
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      } else {
        // ❌ Logged in নেই → LoginScreen এ যাবে
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    _pulseController.dispose();
    _currentFlowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1B4B),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // ===== ব্যাকগ্রাউন্ড (গ্লো + পোল + তার) =====
            Positioned.fill(
              child: AnimatedBuilder(
                animation: Listenable.merge(
                    [_entryController, _currentFlowController]),
                builder: (context, child) {
                  return CustomPaint(
                    painter: _SplashBackgroundPainter(
                      glowOpacity: _fadeAnimation.value,
                      flowProgress: _currentFlowController.value,
                    ),
                    size: size,
                  );
                },
              ),
            ),

            // ===== মূল কন্টেন্ট =====
            Column(
              children: [
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // ===== লোগো =====
                        AnimatedBuilder(
                          animation: Listenable.merge(
                              [_entryController, _pulseController]),
                          builder: (context, child) {
                            final ringScale =
                                0.6 + (_pulseController.value * 1.8);
                            final ringOpacity =
                                (1 - _pulseController.value)
                                    .clamp(0.0, 1.0) *
                                    0.7 *
                                    _fadeAnimation.value;

                            return Stack(
                              alignment: Alignment.center,
                              children: [
                                // পালস রিং
                                Opacity(
                                  opacity: ringOpacity,
                                  child: Container(
                                    width: 100 * ringScale,
                                    height: 100 * ringScale,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: const Color(0xFFFBBF24),
                                        width: 2,
                                      ),
                                    ),
                                  ),
                                ),

                                // মূল লোগো বক্স
                                Opacity(
                                  opacity: _fadeAnimation.value,
                                  child: Transform.rotate(
                                    angle: _rotateAnimation.value,
                                    child: Transform.scale(
                                      scale: _scaleAnimation.value,
                                      child: Container(
                                        width: 100,
                                        height: 100,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              Color(0xFFFBBF24),
                                              Color(0xFFF59E0B),
                                            ],
                                          ),
                                          borderRadius:
                                          BorderRadius.circular(28),
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFFFBBF24)
                                                  .withOpacity(0.35),
                                              blurRadius: 24,
                                              offset: const Offset(0, 8),
                                            ),
                                          ],
                                        ),
                                        // কাস্টম লোগো বসাতে নিচের child টা
                                        // uncomment করুন এবং Icon() টা সরান:
                                        // child: ClipRRect(
                                        //   borderRadius: BorderRadius.circular(28),
                                        //   child: Image.asset(
                                        //     'assets/images/logo.png',
                                        //     fit: BoxFit.cover,
                                        //   ),
                                        // ),
                                        child: const Icon(
                                          Icons.bolt,
                                          size: 52,
                                          color: Color(0xFF1E1B4B),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 24),

                        // ===== অ্যাপের নাম =====
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: Column(
                            children: [
                              const Text(
                                'ফরিদপুর পল্লী\nবিদ্যুৎ সমিতি',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 21,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.center,
                                children: [
                                  Container(
                                    height: 1,
                                    width: 28,
                                    color: const Color(0xFFFBBF24)
                                        .withOpacity(0.5),
                                  ),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8),
                                    child: Text(
                                      'গ্রাহক সেবা অ্যাপ',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Color(0xFFFBBF24),
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    height: 1,
                                    width: 28,
                                    color: const Color(0xFFFBBF24)
                                        .withOpacity(0.5),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 70),

                        // ===== লোডিং ইন্ডিকেটর =====
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: Column(
                            children: [
                              SizedBox(
                                width: 32,
                                height: 32,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                  valueColor:
                                  const AlwaysStoppedAnimation<Color>(
                                      Color(0xFFFBBF24)),
                                  backgroundColor:
                                  const Color(0xFFC7D2FE)
                                      .withOpacity(0.25),
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'লোড হচ্ছে...',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFFC7D2FE),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ===== BREB ফুটার ব্যাজ =====
                const _SplashBrebBadge(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// ব্যাকগ্রাউন্ড পেইন্টার — গ্লো সার্কেল + পোল + এনিমেটেড তার
// =====================================================================
class _SplashBackgroundPainter extends CustomPainter {
  final double glowOpacity;
  final double flowProgress;

  const _SplashBackgroundPainter({
    required this.glowOpacity,
    required this.flowProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // বেস ব্যাকগ্রাউন্ড
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFF1E1B4B),
    );

    // ===== গ্লো সার্কেল =====
    canvas.drawCircle(
      Offset(size.width * 0.8, size.height * 0.1),
      size.width * 0.55,
      Paint()
        ..color = const Color(0xFF4338CA)
            .withOpacity(0.5 * glowOpacity),
    );
    canvas.drawCircle(
      Offset(size.width * 0.13, size.height * 0.9),
      size.width * 0.65,
      Paint()
        ..color = const Color(0xFF312E81)
            .withOpacity(0.6 * glowOpacity),
    );
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.5),
      size.width * 0.85,
      Paint()
        ..color = const Color(0xFF4338CA).withOpacity(0.12),
    );

    // ===== ডেকোরেটিভ বোল্ট শেপ =====
    _drawBolt(
      canvas,
      Offset(size.width * 0.5, size.height * 0.08),
      0.7,
      Paint()
        ..color = const Color(0xFFFBBF24).withOpacity(0.15)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );

    // ===== পোল পজিশন =====
    final pole1Top = Offset(size.width * 0.13, size.height * 0.72);
    final pole2Top = Offset(size.width * 0.87, size.height * 0.75);

    // পোল আঁকা
    _drawPole(canvas, pole1Top, size.height - pole1Top.dy);
    _drawPole(canvas, pole2Top, size.height - pole2Top.dy);

    // ===== ঝুলন্ত তার (স্ট্যাটিক বেস লাইন) =====
    final crossY1 = pole1Top.dy + 16;
    final crossY2 = pole2Top.dy + 16;

    final wirePath = Path()
      ..moveTo(pole1Top.dx, crossY1)
      ..quadraticBezierTo(
        size.width / 2,
        math.max(crossY1, crossY2) + 35,
        pole2Top.dx,
        crossY2,
      );

    // স্ট্যাটিক তার (হালকা নীল)
    canvas.drawPath(
      wirePath,
      Paint()
        ..color = const Color(0xFFC7D2FE).withOpacity(0.4)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // ===== কারেন্ট ফ্লো অ্যানিমেশন (চলমান ড্যাশ) =====
    const double dashLength = 14.0;
    const double gapLength = 22.0;
    const double totalDash = dashLength + gapLength;

    final pathMetric = wirePath.computeMetrics().first;
    final totalPathLength = pathMetric.length;

    final flowPaint = Paint()
      ..color = const Color(0xFFFBBF24).withOpacity(0.9)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    double dist = -(flowProgress * totalDash);
    while (dist < totalPathLength) {
      final segStart = dist.clamp(0.0, totalPathLength);
      final segEnd = (dist + dashLength).clamp(0.0, totalPathLength);
      if (segEnd > segStart) {
        canvas.drawPath(
          pathMetric.extractPath(segStart, segEnd),
          flowPaint,
        );
      }
      dist += totalDash;
    }

    // ===== তারের মাঝে পালসিং গ্লো ডট =====
    final midTangent =
    pathMetric.getTangentForOffset(totalPathLength * 0.5);
    if (midTangent != null) {
      final glowPulse =
      (0.4 + 0.6 * (1 - (2 * flowProgress - 1).abs()))
          .clamp(0.0, 1.0);
      canvas.drawCircle(
        midTangent.position,
        6,
        Paint()
          ..color = const Color(0xFFFBBF24)
              .withOpacity(glowPulse * 0.8),
      );
    }
  }

  void _drawBolt(
      Canvas canvas, Offset center, double scale, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - 35 * scale)
      ..lineTo(center.dx - 15 * scale, center.dy + 5 * scale)
      ..lineTo(center.dx + 5 * scale, center.dy + 5 * scale)
      ..lineTo(center.dx - 10 * scale, center.dy + 55 * scale);
    canvas.drawPath(path, paint);
  }

  void _drawPole(Canvas canvas, Offset top, double height) {
    final color = const Color(0xFFC7D2FE).withOpacity(0.45);

    canvas.drawLine(
      top,
      Offset(top.dx, top.dy + height),
      Paint()
        ..color = color
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawLine(
      Offset(top.dx - 22, top.dy + 16),
      Offset(top.dx + 22, top.dy + 16),
      Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawLine(
      Offset(top.dx - 22, top.dy + 30),
      Offset(top.dx + 22, top.dy + 30),
      Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    for (final dx in [-22.0, 0.0, 22.0]) {
      canvas.drawCircle(
        Offset(top.dx + dx, top.dy + 16),
        2.5,
        Paint()
          ..color = const Color(0xFFFBBF24).withOpacity(0.5),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SplashBackgroundPainter old) =>
      old.glowOpacity != glowOpacity ||
          old.flowProgress != flowProgress;
}

// =====================================================================
// BREB ফুটার ব্যাজ — Splash Screen এর জন্য
// =====================================================================
class _SplashBrebBadge extends StatefulWidget {
  const _SplashBrebBadge();

  @override
  State<_SplashBrebBadge> createState() => _SplashBrebBadgeState();
}

class _SplashBrebBadgeState extends State<_SplashBrebBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmer;

  @override
  void initState() {
    super.initState();
    _shimmer = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmer,
      builder: (context, child) {
        final t = _shimmer.value;
        return Container(
          width: double.infinity,
          padding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + t * 2, 0),
              end: Alignment(1 + t * 2, 0),
              colors: const [
                Color(0xFF312E81),
                Color(0xFF4338CA),
                Color(0xFF312E81),
              ],
            ),
            border: const Border(
              top: BorderSide(color: Color(0x33FBBF24), width: 1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.verified_user_rounded,
                size: 13,
                color: const Color(0xFFFBBF24).withOpacity(0.85),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'ফরিদপুর পল্লী বিদ্যুৎ সমিতি, বাংলাদেশ পল্লীবিদ্যুতায়ন বোর্ডের (BREB) আওতাধীন একটি সেবাদানকারী প্রতিষ্ঠান',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFFC7D2FE),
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