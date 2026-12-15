import 'package:material_ui/material_ui.dart';

/// Every value the app reads at run time. Nothing is spelled out in a screen.
abstract final class AppConfig {
  static const nameEn = 'Toddler Speech: First Words';
  static const nameAr = 'كلام طفلي: أول الكلمات';
  static const packageName = 'com.roidnet.toddlerspeech';
  static const packageSuffix = 'toddlerspeech';
  static const developerName = 'RoidNet';
  static const seed = Color(0xFF6D28D9);
  static const pageWidth = 590.0;
  static const pagePadding = 22.0;
  static const localeKey = 'app.locale';
  static const appearanceKey = 'app.appearance';
  static const contactEmail = 'info@roidnet.com';
  // The owner's Syrian WhatsApp number. Never shown as text in the app: the
  // only contact entry is a WhatsApp button that opens a chat.
  static const whatsappNumber = '+963933025098';
  static const appStoreId = '';

  // Palette. Light and dark are chosen here so every screen reads one source.
  static const primaryLight = Color(0xFF6D28D9);
  static const onPrimaryLight = Colors.white;
  static const surfaceLight = Color(0xFFFFF9F4);
  static const onSurfaceLight = Color(0xFF2E2540);
  static const containerHighLight = Color(0xFFF3EAFE);
  static const secondaryContainerLight = Color(0xFFF0E2FF);
  static const onSecondaryContainerLight = Color(0xFF3F2C63);
  static const tertiaryContainerLight = Color(0xFFFFE6C7);
  static const onTertiaryContainerLight = Color(0xFF6A3F00);
  static const outlineVariantLight = Color(0xFFD8C9F0);

  static const primaryDark = Color(0xFFC4B5FD);
  static const onPrimaryDark = Color(0xFF2A1065);
  static const surfaceDark = Color(0xFF221B2E);
  static const onSurfaceDark = Color(0xFFF1E9FF);
  static const containerHighDark = Color(0xFF322843);
  static const secondaryContainerDark = Color(0xFF3F2F5C);
  static const onSecondaryContainerDark = Color(0xFFEADBFF);
  static const tertiaryContainerDark = Color(0xFF5A4020);
  static const onTertiaryContainerDark = Color(0xFFFFE3BD);
  static const outlineVariantDark = Color(0xFF55466E);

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
        : 'Hello, I am coming from ($appName) app and I want to inquire about custom app development services.';
    return Uri.https('wa.me', '/${whatsappNumber.replaceAll('+', '')}', {
      'text': message,
    });
  }
}
