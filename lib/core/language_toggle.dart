import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_language.dart';

// ===== ভাষা পরিবর্তনের টগল বাটন (বাং / EN) =====
// যেকোনো স্ক্রিনের হেডারে বসানো যাবে
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: appLanguage,
      builder: (context, currentLang, child) {
        return Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.accent.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildOption(
                  context, 'বাং', AppLanguage.bn, currentLang),
              _buildOption(
                  context, 'EN', AppLanguage.en, currentLang),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOption(
      BuildContext context,
      String label,
      AppLanguage value,
      AppLanguage current,
      ) {
    final bool isSelected = current == value;
    return GestureDetector(
      onTap: () => appLanguage.value = value,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight:
            isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected
                ? AppColors.primaryDark
                : AppColors.textLight,
          ),
        ),
      ),
    );
  }
}