import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Permanent guard for Muhammad's fleet rules: Latin digits everywhere, no
/// visible phone number, and only the approved RoidNet-skill WhatsApp message.
/// The same checks run in CI via tools/rules_guard.py.
void main() {
  final eastern = RegExp('[\\u0660-\\u0669\\u06f0-\\u06f9]');
  final turkish = '+${90}5510185488';
  final phone = RegExp(r'\+\d[\d ]{9,}\d');

  Iterable<File> scanned() sync* {
    for (final root in ['lib', 'assets', 'fastlane/metadata', 'tool']) {
      final dir = Directory(root);
      if (!dir.existsSync()) continue;
      for (final entity in dir.listSync(recursive: true)) {
        if (entity is File &&
            RegExp(r'\.(dart|arb|json|txt|md|sh|xml|plist)$')
                .hasMatch(entity.path)) {
          yield entity;
        }
      }
    }
  }

  test('no eastern Arabic digits anywhere the user reads', () {
    for (final file in scanned()) {
      final text = file.readAsStringSync();
      expect(
        eastern.hasMatch(text),
        isFalse,
        reason: '${file.path} contains an eastern Arabic digit',
      );
    }
  });

  test('no Turkish or otherwise visible phone number in the UI', () {
    for (final file in scanned()) {
      for (final line in file.readAsLinesSync()) {
        expect(
          line.replaceAll(' ', '').contains(turkish),
          isFalse,
          reason: '${file.path}: Turkish number must not appear',
        );
        for (final match in phone.allMatches(line)) {
          final allowed =
              file.path.endsWith('lib/app_config.dart') &&
              line.contains('whatsappNumber');
          expect(
            allowed,
            isTrue,
            reason: '${file.path}: visible phone ${match.group(0)}',
          );
        }
      }
    }
  });

  test('iOS signing stays manual and pinned, never automatic', () {
    for (final rel in [
      '.github/workflows/ios-build.yml',
      '.github/workflows/ios_publish.yml',
      'codemagic.yaml',
      'ios/Runner.xcodeproj/project.pbxproj',
    ]) {
      final text = File(rel).readAsStringSync();
      expect(text, isNot(contains('allowProvisioningUpdates')), reason: rel);
      expect(text, isNot(contains('CODE_SIGN_STYLE = Automatic')), reason: rel);
      for (final line in text.split('\n')) {
        if (line.contains('fetch-signing-files')) {
          expect(line, isNot(contains('--create')), reason: rel);
        }
      }
    }
    final build = File('.github/workflows/ios-build.yml').readAsStringSync();
    expect(build, contains('ZJCMV85R8V'));
    expect(build, contains('com.roidnet.toddlerspeech appstore ci'));
  });

  test('parent-facing 18+: no child-directed ad tags, no tracking', () {
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final text = entity.readAsStringSync();
      expect(text, isNot(contains('AgeRestrictedTreatment.child')),
          reason: entity.path);
      expect(text, isNot(contains('tagForChildDirectedTreatment: true')),
          reason: entity.path);
      expect(text, isNot(contains('tagForUnderAgeOfConsent: true')),
          reason: entity.path);
    }
    final privacy =
        File('ios/Runner/PrivacyInfo.xcprivacy').readAsStringSync();
    expect(privacy, isNot(contains('NSPrivacyTrackingDomains')));
    final tracking = privacy.split('<key>NSPrivacyTracking</key>')[1];
    expect(tracking.split('<key>').first, contains('<false/>'));
  });

  test('the approved WhatsApp message is the one in AppConfig', () {
    final source = File('lib/app_config.dart').readAsStringSync();
    expect(source, contains('أنا قادم من تطبيق'));
    expect(source, contains('custom app development services'));
  });
}
