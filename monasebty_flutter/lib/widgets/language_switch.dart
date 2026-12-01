import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/i18n/locale_provider.dart';
import '../core/theme/app_theme.dart';

class LanguageSwitch extends StatelessWidget {
  final bool compact;

  const LanguageSwitch({super.key, this.compact = false});

  static const _options = [
    (code: 'fr', label: 'FR', tooltip: 'Français'),
    (code: 'ar', label: 'ع', tooltip: 'العربية'),
    (code: 'en', label: 'EN', tooltip: 'English'),
  ];

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    final active = localeProvider.locale;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _options.map((opt) {
          final isSelected = active == opt.code;
          return Tooltip(
            message: opt.tooltip,
            child: InkWell(
              onTap: () => localeProvider.setLocale(opt.code),
              borderRadius: BorderRadius.circular(6),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                constraints: BoxConstraints(
                  minWidth: compact ? 32 : 38,
                  minHeight: compact ? 34 : 38,
                ),
                alignment: Alignment.center,
                padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.forest : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  opt.label,
                  style: TextStyle(
                    fontSize: compact ? 12 : 13,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? Colors.white : AppColors.ink,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
