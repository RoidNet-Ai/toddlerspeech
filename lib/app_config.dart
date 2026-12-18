import 'package:material_ui/material_ui.dart';

/// Every value the app reads at run time. Nothing is spelled out in a screen.
abstract final class AppConfig {
  static const nameEn = 'Toddler Speech: First Words';
  static const nameAr = 'كلام طفلي: أول الكلمات';
  static const packageName = 'com.roidnet.toddlerspeech';
  static const packageSuffix = 'toddlerspeech';
  static const developerName = 'RoidNet';
  static const seed = Color(0xFFC8502D);
  static const pageWidth = 590.0;
  static const pagePadding = 22.0;
  static const pictureRadius = 16.0;
  static const todayPictureSize = 168.0;
  static const activityPictureSize = 72.0;
  static const localeKey = 'app.locale';
  static const appearanceKey = 'app.appearance';
  static const contactEmail = 'info@roidnet.com';
  // The owner's Syrian WhatsApp number. Never shown as text in the app: the
  // only contact entry is a WhatsApp button that opens a chat.
  static const whatsappNumber = '+963933025098';
  // Live App Store Connect app id (verified 2026-12-18, asc_state run
  // 50355470308); the iOS rate button needs it to open the store page.
  static const appStoreId = '6848825122';

  // Palette. Warm cream paper, terracotta for what a parent can act on, deep
  // slate ink for reading, sage for progress and sun for what is locked. One
  // source for both brightnesses so no screen invents a colour.
  static const primaryLight = Color(0xFFC8502D);
  static const onPrimaryLight = Colors.white;
  static const surfaceLight = Color(0xFFFFF7EE);
  static const onSurfaceLight = Color(0xFF22312E);
  static const containerHighLight = Color(0xFFFBEBDD);
  static const secondaryContainerLight = Color(0xFFDCEAE1);
  static const onSecondaryContainerLight = Color(0xFF1E4636);
  static const tertiaryContainerLight = Color(0xFFFDEBC0);
  static const onTertiaryContainerLight = Color(0xFF5C3B00);
  static const outlineVariantLight = Color(0xFFE7D3C0);
  static const cardLight = Color(0xFFFFFCF8);

  static const primaryDark = Color(0xFFFFB59B);
  static const onPrimaryDark = Color(0xFF4A1200);
  static const surfaceDark = Color(0xFF1E1A17);
  static const onSurfaceDark = Color(0xFFF6EBE2);
  static const containerHighDark = Color(0xFF2C2622);
  static const secondaryContainerDark = Color(0xFF2A3B33);
  static const onSecondaryContainerDark = Color(0xFFCFE9DA);
  static const tertiaryContainerDark = Color(0xFF4A3A18);
  static const onTertiaryContainerDark = Color(0xFFFFE0A6);
  static const outlineVariantDark = Color(0xFF4A3F37);
  static const cardDark = Color(0xFF262220);

  static Uri _utm(String path) =>
      Uri.https('roidnet.com', path, {'utm_source': packageSuffix});
  static Uri get terms => _utm('/links/app-terms.html');
  static Uri get portfolioPrivacy => _utm('/links/app-privacy.html');
  static Uri get ourApps => _utm('/links/apps.html');
  static Uri get whatsappChannel => _utm('/l/wa-channel/');
  static Uri get website => _utm('/');
  static Uri get playStore =>
      Uri.https('play.google.com', '/store/apps/details', {
        'id': packageName,
        'utm_source': packageSuffix,
      });

  /// The ready WhatsApp message from the RoidNet skill
  /// (flutter/reference/roidnet-standards.md, getWhatsappUrl), verbatim.
  static Uri getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final appName = isArabic ? nameAr : nameEn;
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق ($appName) وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.'
        : 'Hello, I need help with the ($appName) app.';
    return Uri.https('wa.me', '/${whatsappNumber.replaceAll('+', '')}', {
      'text': message,
    });
  }
}
