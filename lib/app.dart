import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'Screens/splash_screen.dart';
import 'core/app_colors.dart';

// ===== সব Provider import =====
import 'core/notice_provide.dart';
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'providers/complaint_provider.dart';

import 'providers/usage_provider.dart';
import 'providers/emergency_contact_provider.dart';

class FpbseService extends StatelessWidget {
  const FpbseService({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider দিয়ে পুরো অ্যাপকে wrap করা হচ্ছে
    // যাতে যেকোনো screen থেকে context.read<XProvider>() / context.watch<XProvider>() ব্যবহার করা যায়
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => ComplaintProvider()),
        ChangeNotifierProvider(create: (_) => NoticeProvider()),
        ChangeNotifierProvider(create: (_) => UsageProvider()),
        ChangeNotifierProvider(create: (_) => EmergencyContactProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'FPBS eSERVICE',
        theme: ThemeData(
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: AppColors.primary,
          //fontFamily: 'NotoSansBengali',
        ),
        home: const SplashScreen(),
      ),
    );
  }
}