import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toddlerspeech/iap_config.dart';
import 'package:toddlerspeech/l10n/app_localizations.dart';
import 'package:toddlerspeech/main.dart';
import 'package:toddlerspeech/pro.dart';
import 'package:toddlerspeech/speech.dart';
import 'package:toddlerspeech/ui_shared.dart';

/// The monetisation rules, pinned: 35% of every age band free (cap 100),
/// one rewarded ad opens 10 more locked activities permanently, the
/// 30-word free limit is enforced, and a locked activity shows no steps.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Content realContent() {
    final raw =
        jsonDecode(File('assets/activities.json').readAsStringSync())
            as Map<String, dynamic>;
    return Content(
      activities: [
        for (final a in (raw['activities'] as List))
          Activity.fromJson(a as Map<String, dynamic>),
      ],
      groups: const [],
      flags: const [],
      words: const [],
    );
  }

  group('free tier is 35% per band, capped at 100', () {
    test('ceil of 35%, with the 100 cap', () {
      expect(freeCountForBand(0), 0);
      expect(freeCountForBand(1), 1);
      expect(freeCountForBand(79), 28);
      expect(freeCountForBand(85), 30);
      expect(freeCountForBand(127), 45);
      expect(freeCountForBand(286), 100);
      expect(freeCountForBand(400), 100);
    });

    test('the shipped library: 202 of 569 free', () {
      final content = realContent();
      expect(content.activities.length, 569);
      final free = freeActivityIds(content);
      expect(free.length, 202);
      final perBand = <String, int>{};
      for (final a in content.activities) {
        if (free.contains(a.id)) perBand[a.band] = (perBand[a.band] ?? 0) + 1;
      }
      expect(perBand, {
        'b0_6': 30,
        'b6_12': 28,
        'b12_18': 30,
        'b18_24': 31,
        'b2_3': 38,
        'b3_4': 45,
      });
    });
  });

  group('rewarded opens 10 more, permanently', () {
    test('exactly 10 locked activities, none already free', () {
      final content = realContent();
      final free = freeActivityIds(content);
      final extra = rewardedActivityIds(content, IAPConfig.rewardedUnlockSize);
      expect(extra.length, 10);
      expect(extra.intersection(free), isEmpty);
      // Round-robin across bands: the first unlock helps every age.
      final bands = {
        for (final a in content.activities)
          if (extra.contains(a.id)) a.band,
      };
      expect(bands.length, 6);
    });

    test('open counts follow the balance and cap at the library', () {
      final content = realContent();
      int open(int extra, {bool pro = false}) => openActivityIds(
        content,
        pro: pro,
        rewardedExtra: extra,
      ).length;
      expect(open(0), 202);
      expect(open(10), 212);
      expect(open(20), 222);
      expect(open(100000), 569);
      expect(open(0, pro: true), 569);
    });

    test('the counter only grows, by 10 at a time', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(rewardedUnlocksProvider.notifier);
      expect(container.read(rewardedUnlocksProvider).activities, 0);
      await notifier.unlockActivities();
      expect(container.read(rewardedUnlocksProvider).activities, 10);
      await notifier.unlockActivities();
      await notifier.unlockWords();
      final state = container.read(rewardedUnlocksProvider);
      expect(state.activities, 20);
      expect(state.words, 10);
    });
  });

  group('word limit', () {
    test('addWord enforces the limit, Pro (null) is unlimited', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(speechProvider.notifier);
      expect(notifier.addWord('mama', limit: 2), isTrue);
      expect(notifier.addWord('ball', limit: 2), isTrue);
      expect(notifier.addWord('dog', limit: 2), isFalse);
      expect(container.read(speechProvider).words.length, 2);
      expect(notifier.addWord('dog', limit: null), isTrue);
      // Duplicates still refused, editing keeps the day.
      expect(notifier.addWord('MAMA', limit: null), isFalse);
      expect(notifier.editWord(0, 'baba'), isTrue);
      expect(container.read(speechProvider).words.first.word, 'baba');
      expect(notifier.editWord(0, 'ball'), isFalse);
    });
  });

  testWidgets('a locked activity shows no why, steps or tip', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    final content = await Content.load(_FileBundle());
    final open = openActivityIds(content, pro: false, rewardedExtra: 0);
    final locked = content.activities.firstWhere((a) => !open.contains(a.id));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          speechProvider.overrideWith(
            () => _Seeded(
              SpeechState(
                childName: 'Adam',
                birth: DateTime(2025, 10, 1),
                onboarded: true,
              ),
            ),
          ),
          languageProvider.overrideWith(() => _FixedLanguage('en')),
          contentProvider.overrideWith((ref) async => content),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildTheme(Brightness.light, arabic: false),
          home: ActivityPage(id: locked.id),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Title and lock card with counts are there...
    expect(find.text(locked.titleIn('en')), findsOneWidget);
    expect(find.textContaining('202 of 569'), findsWidgets);
    expect(find.textContaining('367'), findsWidgets);
    // ...and none of the paid content is.
    expect(find.text(locked.whyIn('en')), findsNothing);
    for (final step in locked.stepsIn('en')) {
      expect(find.text(step), findsNothing);
    }
    expect(find.text(locked.tipIn('en')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

class _Seeded extends SpeechNotifier {
  _Seeded(this.seed);
  final SpeechState seed;
  @override
  SpeechState build() => seed;
}

class _FixedLanguage extends AppLanguage {
  _FixedLanguage(this.code);
  final String code;
  @override
  String build() => code;
}

class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
}
