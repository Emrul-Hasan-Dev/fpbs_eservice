import 'package:flutter/material.dart';
import 'app_language.dart';
import 'language_toggle.dart';

// =====================================================================
// COMMON APP BAR
// সব স্ক্রিনে একই ধরনের AppBar ব্যবহার করার জন্য (Login Screen ছাড়া)
// Title + Notification Bell + Language Toggle — সব একসাথে
// স্টাইল (রং, ফন্ট) app.dart এর ThemeData থেকে অটো আসছে
// =====================================================================
class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBellIcon;
  final VoidCallback? onBellTap;

  const CommonAppBar({
    super.key,
    required this.title,
    this.showBellIcon = true,
    this.onBellTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    // ভাষা বদলালে সাথে সাথে আপডেট হওয়ার জন্য ValueListenableBuilder
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguage,
      builder: (context, lang, child) {
        return AppBar(
          title: Text(title),
          actions: [
            if (showBellIcon)
              Stack(
                clipBehavior: Clip.none,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: onBellTap ?? () {},
                  ),
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: LanguageToggle(),
            ),
          ],
        );
      },
    );
  }
}