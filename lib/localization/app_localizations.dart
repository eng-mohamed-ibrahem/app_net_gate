import 'package:flutter/widgets.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static const _localizedValues = <String, Map<String, String>>{
    'en': {
      'title': 'Net Blocker',
      'about': 'About AppNetGate',
      'about_content':
          'This app uses the Android VpnService to block internet access for selected apps.\n\nNote: Android allows only one active VPN at a time. Enabling this will disconnect other VPNs.\n\niOS does not support this feature due to sandboxing restrictions.',
      'total': 'Total',
      'blocked': 'Blocked',
      'allowed': 'Allowed',
      'global_control': 'Global Control',
      'unblock_all': 'Unblock All',
      'block_all': 'Block All',
      'search_hint': 'Search apps...',
      'status_allowed': 'Allowed',
      'status_blocked': 'Blocked',
      'vpn_permission_denied':
          'VPN permission denied. Please grant VPN permission to block apps.',
      'blocked_apps_list': 'Blocked Apps',
    },
    'ar': {
      'title': 'Net Blocker',
      'about': 'حول شبكة الحظر',
      'about_content':
          'يستخدم هذا التطبيق خدمة VpnService على Android لحظر الوصول إلى الإنترنت للتطبيقات المحددة.\n\nملاحظة: يسمح Android بوجود VPN نشط واحد فقط في الوقت نفسه. تمكين هذا سيقطع VPNs الأخرى.\n\nلا يدعم iOS هذه الميزة بسبب قيود العزل.',
      'total': 'الإجمالي',
      'blocked': 'محظور',
      'allowed': 'مسموح',
      'global_control': 'تحكم عام',
      'unblock_all': 'إلغاء الحظر للجميع',
      'block_all': 'حظر الجميع',
      'search_hint': 'ابحث عن التطبيقات...',
      'status_allowed': 'مسموح',
      'status_blocked': 'محظور',
      'vpn_permission_denied':
          'تم رفض إذن VPN. يرجى منح إذن VPN لحظر التطبيقات.',
      'blocked_apps_list': 'التطبيقات المحظورة',
    },
  };

  String get(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']![key] ??
        key;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
