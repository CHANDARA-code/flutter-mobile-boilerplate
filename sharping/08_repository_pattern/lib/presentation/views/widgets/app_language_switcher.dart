import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../view_models/locale_view_model.dart';

/// A 3-way language switcher widget (EN / ខ្មែរ / 中文)
/// providing quick locale toggling via PopupMenuButton.
class AppLanguageSwitcher extends StatelessWidget {
  const AppLanguageSwitcher({
    super.key,
    this.iconColor,
  });

  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final localeVm = Provider.of<LocaleViewModel?>(context, listen: true);
    final currentCode = localeVm?.currentLanguageCode ?? 'en';
    final currentLocale = localeVm?.locale ?? const Locale('en');

    return PopupMenuButton<Locale>(
      key: const Key('btn_language_switcher'),
      tooltip: 'Change Language',
      padding: const EdgeInsets.all(AppSpacing.xs),
      icon: Icon(
        Icons.language_rounded,
        key: const Key('language_switcher'),
        color: iconColor,
      ),
      initialValue: currentLocale,
      onSelected: (Locale locale) {
        localeVm?.setLocale(locale);
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<Locale>>[
        PopupMenuItem<Locale>(
          key: const Key('btn_locale_en'),
          value: const Locale('en'),
          child: Row(
            key: const Key('menu_locale_en'),
            children: [
              Text(
                'English (EN)',
                style: TextStyle(
                  fontWeight: currentCode == 'en' ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const Spacer(),
              if (currentCode == 'en')
                const Icon(Icons.check_rounded, size: 18, color: Colors.green),
            ],
          ),
        ),
        PopupMenuItem<Locale>(
          key: const Key('btn_locale_km'),
          value: const Locale('km'),
          child: Row(
            key: const Key('menu_locale_km'),
            children: [
              Text(
                'ខ្មែរ (KM)',
                style: TextStyle(
                  fontWeight: currentCode == 'km' ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const Spacer(),
              if (currentCode == 'km')
                const Icon(Icons.check_rounded, size: 18, color: Colors.green),
            ],
          ),
        ),
        PopupMenuItem<Locale>(
          key: const Key('btn_locale_zh'),
          value: const Locale('zh'),
          child: Row(
            key: const Key('menu_locale_zh'),
            children: [
              Text(
                '中文 (ZH)',
                style: TextStyle(
                  fontWeight: currentCode == 'zh' ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const Spacer(),
              if (currentCode == 'zh')
                const Icon(Icons.check_rounded, size: 18, color: Colors.green),
            ],
          ),
        ),
      ],
    );
  }
}
