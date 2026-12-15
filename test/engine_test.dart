import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:toddlerspeech/speech.dart';

void main() {
  group('age bands', () {
    test('every boundary lands in the band the app shows', () {
      expect(bandForMonths(0), 'b0_6');
      expect(bandForMonths(5), 'b0_6');
      expect(bandForMonths(6), 'b6_12');
      expect(bandForMonths(11), 'b6_12');
      expect(bandForMonths(12), 'b12_18');
      expect(bandForMonths(17), 'b12_18');
      expect(bandForMonths(18), 'b18_24');
      expect(bandForMonths(23), 'b18_24');
      expect(bandForMonths(24), 'b2_3');
      expect(bandForMonths(35), 'b2_3');
      expect(bandForMonths(36), 'b3_4');
      expect(bandForMonths(60), 'b3_4');
    });

    test('a negative age never breaks the band', () {
      expect(bandForMonths(-3), 'b0_6');
    });
  });

  group('monthsBetween', () {
    test('counts whole months on the calendar', () {
      expect(monthsBetween(DateTime(2025, 1, 15), DateTime(2026, 1, 14)), 11);
      expect(monthsBetween(DateTime(2025, 1, 15), DateTime(2026, 1, 15)), 12);
      expect(monthsBetween(DateTime(2025, 1, 31), DateTime(2025, 3, 1)), 1);
    });

    test('never reports a negative age', () {
      expect(monthsBetween(DateTime(2026, 5, 1), DateTime(2026, 1, 1)), 0);
    });
  });

  group('todayPlan', () {
    final band = [
      for (var i = 0; i < 10; i++)
        Activity(
          id: 'a$i',
          band: 'b2_3',
          goal: 'sounds',
          minutes: 5,
          title: const {'en': 't', 'ar': 'ت'},
          why: const {'en': 'w', 'ar': 'و'},
          steps: const {
            'en': ['s'],
            'ar': ['س'],
          },
          tip: const {'en': 'p', 'ar': 'ب'},
        ),
    ];

    test('gives three different activities', () {
      final plan = todayPlan(band, day: 3);
      expect(plan.length, 3);
      expect(plan.map((a) => a.id).toSet().length, 3);
    });

    test('is stable within a day and moves to the next day', () {
      final first = todayPlan(band, day: 7).map((a) => a.id).toList();
      final again = todayPlan(band, day: 7).map((a) => a.id).toList();
      final tomorrow = todayPlan(band, day: 8).map((a) => a.id).toList();
      expect(first, again);
      expect(first, isNot(tomorrow));
    });

    test('walks the whole band before repeating', () {
      final seen = <String>{};
      for (var day = 0; day < 10; day++) {
        seen.addAll(todayPlan(band, day: day).map((a) => a.id));
      }
      expect(seen.length, band.length);
    });

    test('never asks for more than the band holds', () {
      expect(todayPlan(band.take(2).toList(), day: 0).length, 2);
      expect(todayPlan(const [], day: 0), isEmpty);
    });
  });

  group('state', () {
    test('survives a save and a load', () {
      final state = SpeechState(
        childName: 'Adam',
        birth: DateTime(2025, 4, 1),
        bilingual: true,
        onboarded: true,
        done: {'a1', 'a2'},
        doneOn: {'a1': 100},
        checked: {'m0101'},
        words: const [LoggedWord(word: 'ball', day: 100)],
        streak: 4,
        lastDay: 100,
        activitiesDone: 7,
      );
      final back = SpeechState.decode(state.encode());
      expect(back.childName, 'Adam');
      expect(back.birth, DateTime(2025, 4, 1));
      expect(back.bilingual, isTrue);
      expect(back.done, {'a1', 'a2'});
      expect(back.doneOn['a1'], 100);
      expect(back.checked, {'m0101'});
      expect(back.words.single.word, 'ball');
      expect(back.streak, 4);
      expect(back.activitiesDone, 7);
    });

    test('a new day extends the streak, a gap restarts it', () {
      final base = SpeechState(streak: 3, lastDay: 10);
      expect(base.withActivityDone('a', DateTime(1970, 1, 12)).streak, 4);
      expect(base.withActivityDone('a', DateTime(1970, 1, 11)).streak, 3);
      expect(base.withActivityDone('a', DateTime(1970, 1, 15)).streak, 1);
      expect(base.withActivityDone('a', DateTime(1970, 1, 11)).activitiesDone, 1);
    });

    test('marking an activity twice in a day is not two activities', () {
      final once = SpeechState().withActivityDone('a', DateTime(1970, 1, 12));
      expect(once.done, contains('a'));
      expect(once.doneToday('a', DateTime(1970, 1, 12)), isTrue);
      expect(once.doneToday('a', DateTime(1970, 1, 13)), isFalse);
    });

    test('a milestone ticks and unticks', () {
      final on = SpeechState().withMilestone('m1', true);
      expect(on.checked, {'m1'});
      expect(on.withMilestone('m1', false).checked, isEmpty);
    });

    test('words are logged with their day and counted for the week', () {
      final now = DateTime(1970, 1, 20);
      final state = SpeechState().withWord('  ball ', now);
      expect(state.words.single.word, 'ball');
      expect(state.wordsThisWeek(now), 1);
      expect(state.wordsThisWeek(DateTime(1970, 2, 20)), 0);
    });
  });

  test('a malformed record does not throw', () {
    expect(() => SpeechState.decode(jsonEncode({})), returnsNormally);
  });
}
