import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toddlerspeech/speech.dart';

/// Reads the app's own asset JSON from the package directory; `rootBundle`
/// does not answer inside a widget test.
class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Content content;

  setUpAll(() async {
    content = await Content.load(_FileBundle());
  });

  group('content depth', () {
    test('the reference material is the size the listing promises', () {
      expect(content.activities.length, greaterThanOrEqualTo(200));
      expect(content.milestones.length, greaterThanOrEqualTo(74));
      expect(content.flags.length, greaterThanOrEqualTo(12));
      expect(content.words.length, greaterThanOrEqualTo(160));
    });

    test('every milestone is written in both languages', () {
      for (final m in content.milestones) {
        expect(m.en.trim(), isNotEmpty, reason: m.id);
        expect(m.ar.trim(), isNotEmpty, reason: m.id);
      }
    });

    test('every band holds at least six milestones', () {
      for (final group in content.groups) {
        expect(
          group.items.length,
          greaterThanOrEqualTo(6),
          reason: group.band,
        );
      }
    });

    test('every starter word is written in both languages', () {
      for (final w in content.words) {
        expect(w.en.trim(), isNotEmpty, reason: w.id);
        expect(w.ar.trim(), isNotEmpty, reason: w.id);
      }
    });

    test('starter words do not repeat inside a category', () {
      final seen = <String>{};
      for (final w in content.words) {
        expect(seen.add('${w.cat}/${w.en.toLowerCase()}'), isTrue,
            reason: '${w.cat} ${w.en}');
      }
    });

    test('every red flag says what to do next, in both languages', () {
      for (final flag in content.flags) {
        expect(flag.nextStep('en').trim(), isNotEmpty, reason: flag.id);
        expect(flag.nextStep('ar').trim(), isNotEmpty, reason: flag.id);
      }
    });

    test('the red flag list names where it comes from', () {
      expect(content.sourceNote('en').toLowerCase(), contains('cdc'));
      expect(content.sourceNote('ar'), contains('CDC'));
    });

    test('every activity is written in both languages', () {
      for (final a in content.activities) {
        expect(a.title['en']!.trim(), isNotEmpty, reason: a.id);
        expect(a.title['ar']!.trim(), isNotEmpty, reason: a.id);
        expect(a.steps['en']!.length, greaterThanOrEqualTo(2), reason: a.id);
        expect(a.steps['ar']!.length, a.steps['en']!.length, reason: a.id);
      }
    });
  });

  group('progress', () {
    final now = DateTime(2026, 12, 16);
    final today = dayNumber(now);

    test('a week holds seven days, oldest first', () {
      final counts = SpeechState(
        words: [
          LoggedWord(word: 'mama', day: today),
          LoggedWord(word: 'ball', day: today),
          LoggedWord(word: 'more', day: today - 3),
          LoggedWord(word: 'dog', day: today - 9),
        ],
      ).weekCounts(now);
      expect(counts.length, 7);
      expect(counts.last, 2);
      expect(counts[3], 1);
      expect(counts.reduce((a, b) => a + b), 3);
    });

    test('an empty week is seven zeros, not a crash', () {
      expect(const SpeechState().weekCounts(now), everyElement(0));
    });
  });
}
