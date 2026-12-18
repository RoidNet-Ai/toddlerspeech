import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

/// The app's data and its pure rules. Nothing here touches a widget, so the
/// whole of it is testable from `flutter test`.

/// The app's clock. Screens read "today" through this instead of calling
/// DateTime.now() directly, so the capture/golden tests can pin a fixed
/// date: the daily plan rotates by day and the progress chart is drawn by
/// weekday, so a golden taken against the wall clock fails most days.
DateTime Function() appClock = DateTime.now;

const _bands = <String>['b0_6', 'b6_12', 'b12_18', 'b18_24', 'b2_3', 'b3_4'];

/// The age band a child belongs to, from their age in whole months.
/// 24 months is the first day of the 2-to-3 band, and 36 the 3-to-4 one.
String bandForMonths(int months) {
  if (months < 0) return _bands.first;
  if (months < 6) return 'b0_6';
  if (months < 12) return 'b6_12';
  if (months < 18) return 'b12_18';
  if (months < 24) return 'b18_24';
  if (months < 36) return 'b2_3';
  return 'b3_4';
}

/// Whole months between a birth date and a day, counted on the calendar so a
/// child born on the 31st is not a month older on the 1st.
int monthsBetween(DateTime birth, DateTime now) {
  var months = (now.year - birth.year) * 12 + (now.month - birth.month);
  if (now.day < birth.day) months -= 1;
  return months < 0 ? 0 : months;
}

/// Days since the epoch, the app's day counter for streaks and rotation.
///
/// The calendar date is read from local time, which is the day the family is
/// living in, but the index is counted in UTC. Counting local midnight to
/// local midnight to a *local* epoch made the number depend on the device's
/// offset: the same instant was day 20802 in Istanbul and day 20803 on a UTC
/// machine, so the daily plan rotated on a different day and the golden
/// captures failed in CI.
int dayNumber(DateTime day) => DateTime.utc(
  day.year,
  day.month,
  day.day,
).difference(DateTime.utc(1970)).inDays;

class Activity {
  const Activity({
    required this.id,
    required this.band,
    required this.goal,
    required this.minutes,
    required this.title,
    required this.why,
    required this.steps,
    required this.tip,
  });

  final String id, band, goal;
  final int minutes;
  final Map<String, String> title, why, tip;
  final Map<String, List<String>> steps;

  String titleIn(String locale) => title[locale] ?? title['en']!;
  String whyIn(String locale) => why[locale] ?? why['en']!;
  String tipIn(String locale) => tip[locale] ?? tip['en']!;
  List<String> stepsIn(String locale) => steps[locale] ?? steps['en']!;

  factory Activity.fromJson(Map<String, dynamic> json) => Activity(
    id: json['id'] as String,
    band: json['band'] as String,
    goal: json['goal'] as String,
    minutes: json['min'] as int,
    title: _text(json['title']),
    why: _text(json['why']),
    steps: _lines(json['steps']),
    tip: _text(json['tip']),
  );
}

class Milestone {
  const Milestone({required this.id, required this.band, required this.en, required this.ar});
  final String id, band, en, ar;
  String text(String locale) => locale == 'ar' ? ar : en;
  factory Milestone.fromJson(Map<String, dynamic> j, String band) => Milestone(
    id: j['id'] as String,
    band: band,
    en: j['en'] as String,
    ar: j['ar'] as String,
  );
}

class MilestoneGroup {
  const MilestoneGroup({required this.band, required this.items});
  final String band;
  final List<Milestone> items;
}

class RedFlag {
  const RedFlag({
    required this.id,
    required this.en,
    required this.ar,
    this.advice = const {},
  });
  final String id, en, ar;
  final Map<String, String> advice;
  String text(String locale) => locale == 'ar' ? ar : en;
  String nextStep(String locale) => advice[locale] ?? '';
}

class WordSuggestion {
  const WordSuggestion({required this.id, required this.cat, required this.en, required this.ar});
  final String id, cat, en, ar;
  String text(String locale) => locale == 'ar' ? ar : en;
}

class Content {
  const Content({
    required this.activities,
    required this.groups,
    required this.flags,
    required this.words,
    this.sources = const {},
  });

  final List<Activity> activities;
  final List<MilestoneGroup> groups;
  final List<RedFlag> flags;
  final List<WordSuggestion> words;
  final Map<String, String> sources;

  String sourceNote(String locale) => sources[locale] ?? '';

  List<Milestone> get milestones =>
      [for (final g in groups) ...g.items];

  List<Activity> inBand(String band) =>
      [for (final a in activities) if (a.band == band) a];

  static Future<Content> load(AssetBundle bundle) async {
    final activities = jsonDecode(await bundle.loadString('assets/activities.json'))
        as Map<String, dynamic>;
    final milestones = jsonDecode(await bundle.loadString('assets/milestones.json'))
        as Map<String, dynamic>;
    final words = jsonDecode(await bundle.loadString('assets/firstwords.json'))
        as Map<String, dynamic>;
    return Content(
      activities: [
        for (final a in (activities['activities'] as List))
          Activity.fromJson(a as Map<String, dynamic>),
      ],
      groups: [
        for (final g in (milestones['groups'] as List))
          MilestoneGroup(
            band: (g as Map<String, dynamic>)['band'] as String,
            items: [
              for (final m in (g['items'] as List))
                Milestone.fromJson(m as Map<String, dynamic>, g['band'] as String),
            ],
          ),
      ],
      flags: [
        for (final f in (milestones['redFlags'] as List))
          RedFlag(
            id: (f as Map<String, dynamic>)['id'] as String,
            en: f['en'] as String,
            ar: f['ar'] as String,
            advice: {
              for (final e in ((f['advice'] as Map?) ?? const {}).entries)
                e.key as String: e.value as String,
            },
          ),
      ],
      words: [
        for (final w in (words['words'] as List))
          WordSuggestion(
            id: (w as Map<String, dynamic>)['id'] as String,
            cat: w['cat'] as String,
            en: w['en'] as String,
            ar: w['ar'] as String,
          ),
      ],
      sources: {
        for (final e in ((milestones['sources'] as Map?) ?? const {}).entries)
          e.key as String: e.value as String,
      },
    );
  }
}

Map<String, String> _text(Object? value) {
  final map = value as Map<String, dynamic>;
  return {
    for (final entry in map.entries) entry.key: entry.value as String,
  };
}

Map<String, List<String>> _lines(Object? value) {
  final map = value as Map<String, dynamic>;
  return {
    for (final entry in map.entries)
      entry.key: [for (final line in entry.value as List) line as String],
  };
}

/// Three activities for the day: the same three all day, a different three
/// tomorrow, and none repeated before the band has been walked once.
List<Activity> todayPlan(
  List<Activity> bandActivities, {
  required int day,
  int size = 3,
}) {
  if (bandActivities.isEmpty) return const [];
  final take = size > bandActivities.length ? bandActivities.length : size;
  final start = (day * take) % bandActivities.length;
  return [
    for (var i = 0; i < take; i++) bandActivities[(start + i) % bandActivities.length],
  ];
}

/// The daily plan, chosen for this child instead of blind rotation:
/// goals tied to milestones not yet ticked come first, a low word count
/// boosts first-words activities, bilingual homes always see a bilingual
/// activity in the mix, and finished activities rest. Same three all day,
/// a different mix tomorrow (day seeds the order inside each goal).
List<Activity> smartTodayPlan(
  List<Activity> bandActivities, {
  required int day,
  required Set<String> doneIds,
  required double milestonesCheckedShare,
  required int wordsLogged,
  required bool bilingual,
  int size = 3,
}) {
  if (bandActivities.isEmpty) return const [];
  // Weakest area first: few milestones ticked -> listening/understanding;
  // few words logged -> first words and sounds; otherwise phrases and
  // conversation stretch the child.
  final goalRank = <String, int>{};
  void rank(List<String> goals) {
    for (var i = 0; i < goals.length; i++) {
      goalRank[goals[i]] = i;
    }
  }

  if (milestonesCheckedShare < 0.4) {
    rank(['listening', 'understanding', 'sounds', 'firstwords', 'phrases', 'conversation', 'bilingual']);
  } else if (wordsLogged < 10) {
    rank(['firstwords', 'sounds', 'understanding', 'listening', 'phrases', 'conversation', 'bilingual']);
  } else {
    rank(['phrases', 'conversation', 'firstwords', 'understanding', 'sounds', 'listening', 'bilingual']);
  }
  if (bilingual) goalRank['bilingual'] = 1;
  final sorted = [...bandActivities]..sort((a, b) {
      final doneA = doneIds.contains(a.id) ? 1 : 0;
      final doneB = doneIds.contains(b.id) ? 1 : 0;
      if (doneA != doneB) return doneA - doneB;
      final rankA = goalRank[a.goal] ?? 9;
      final rankB = goalRank[b.goal] ?? 9;
      if (rankA != rankB) return rankA - rankB;
      return a.id.compareTo(b.id);
    });
  // Rotate inside the shortlist by day so tomorrow differs, then take one
  // per goal first for variety.
  final shortlist = sorted.take(size * 6).toList();
  if (shortlist.isNotEmpty) {
    final shift = day % shortlist.length;
    final rotated = [...shortlist.sublist(shift), ...shortlist.sublist(0, shift)];
    final picked = <Activity>[];
    final usedGoals = <String>{};
    for (final a in rotated) {
      if (picked.length >= size) break;
      if (usedGoals.add(a.goal)) picked.add(a);
    }
    for (final a in rotated) {
      if (picked.length >= size) break;
      if (!picked.contains(a)) picked.add(a);
    }
    return picked;
  }
  return const [];
}

/// Muhammad's free-tier rule (all lesson/question apps): 35% of every
/// section is free, capped at 100 open items per section, rounded up.
/// Here a section is an age band: 30 + 28 + 30 + 31 + 38 + 45 = 202 of
/// the 569 activities are free, and the rest is what Pro (or a rewarded
/// ad, 10 at a time) opens.
int freeCountForBand(int bandSize) {
  if (bandSize <= 0) return 0;
  final share = (bandSize * 35 + 99) ~/ 100; // ceil(35% of the band)
  return share > 100 ? 100 : share;
}

/// The free activities: the first [freeCountForBand] of every age band, in
/// the order the content authors them.
Set<String> freeActivityIds(Content content) {
  final sizes = <String, int>{};
  for (final a in content.activities) {
    sizes[a.band] = (sizes[a.band] ?? 0) + 1;
  }
  final seen = <String, int>{};
  final ids = <String>{};
  for (final a in content.activities) {
    final n = seen[a.band] ?? 0;
    if (n < freeCountForBand(sizes[a.band] ?? 0)) {
      ids.add(a.id);
      seen[a.band] = n + 1;
    }
  }
  return ids;
}

/// The locked activities a rewarded-ad balance opens: [extra] activities
/// beyond the free tier, taken round-robin across the age bands so one ad
/// helps a parent of any age instead of only the youngest band. The order
/// is fixed, so the same balance always opens the same activities and the
/// unlocks are permanent (no expiry).
Set<String> rewardedActivityIds(Content content, int extra) {
  if (extra <= 0) return const {};
  final free = freeActivityIds(content);
  final lockedByBand = <String, List<String>>{
    for (final band in bandOrder) band: [],
  };
  for (final a in content.activities) {
    if (!free.contains(a.id)) {
      lockedByBand.putIfAbsent(a.band, () => []).add(a.id);
    }
  }
  final ids = <String>{};
  var round = 0;
  while (ids.length < extra) {
    var tookAny = false;
    for (final band in lockedByBand.keys) {
      final locked = lockedByBand[band]!;
      if (round < locked.length && ids.length < extra) {
        ids.add(locked[round]);
        tookAny = true;
      }
    }
    if (!tookAny) break;
    round++;
  }
  return ids;
}

/// Every activity this install may open: all of them for Pro, otherwise
/// the free tier plus whatever rewarded ads have opened. Fail-closed by
/// construction: an unknown entitlement is simply "not Pro".
Set<String> openActivityIds(
  Content content, {
  required bool pro,
  required int rewardedExtra,
}) {
  if (pro) return {for (final a in content.activities) a.id};
  return {
    ...freeActivityIds(content),
    ...rewardedActivityIds(content, rewardedExtra),
  };
}

class LoggedWord {
  const LoggedWord({required this.word, required this.day});
  final String word;
  final int day;

  Map<String, dynamic> toJson() => {'w': word, 'd': day};
  factory LoggedWord.fromJson(Map<String, dynamic> j) =>
      LoggedWord(word: j['w'] as String, day: j['d'] as int);
}

class SpeechState {
  const SpeechState({
    this.childName = '',
    this.birth,
    this.bilingual = false,
    this.onboarded = false,
    this.done = const {},
    this.doneOn = const {},
    this.checked = const {},
    this.words = const [],
    this.streak = 0,
    this.lastDay = 0,
    this.activitiesDone = 0,
    this.wordsHintSeen = false,
  });

  final String childName;
  final DateTime? birth;
  final bool bilingual;
  final bool onboarded;
  final Set<String> done;
  final Map<String, int> doneOn;
  final Set<String> checked;
  final List<LoggedWord> words;
  final int streak;
  final int lastDay;
  final int activitiesDone;

  /// The one-line "you can edit or delete a word" hint has been dismissed.
  final bool wordsHintSeen;

  int months(DateTime now) =>
      birth == null ? 12 : monthsBetween(birth!, now);
  String band(DateTime now) => bandForMonths(months(now));

  bool doneToday(String id, DateTime now) =>
      doneOn[id] == dayNumber(now);

  /// Words logged on each of the last seven days, oldest first.
  List<int> weekCounts(DateTime now) {
    final today = dayNumber(now);
    return [
      for (var i = 6; i >= 0; i--)
        words.where((w) => w.day == today - i).length,
    ];
  }

  int wordsThisWeek(DateTime now) {
    final cutoff = dayNumber(now) - 6;
    return words.where((w) => w.day >= cutoff).length;
  }

  SpeechState copyWith({
    String? childName,
    DateTime? birth,
    bool? bilingual,
    bool? onboarded,
    Set<String>? done,
    Map<String, int>? doneOn,
    Set<String>? checked,
    List<LoggedWord>? words,
    int? streak,
    int? lastDay,
    int? activitiesDone,
    bool? wordsHintSeen,
  }) => SpeechState(
    childName: childName ?? this.childName,
    birth: birth ?? this.birth,
    bilingual: bilingual ?? this.bilingual,
    onboarded: onboarded ?? this.onboarded,
    done: done ?? this.done,
    doneOn: doneOn ?? this.doneOn,
    checked: checked ?? this.checked,
    words: words ?? this.words,
    streak: streak ?? this.streak,
    lastDay: lastDay ?? this.lastDay,
    activitiesDone: activitiesDone ?? this.activitiesDone,
    wordsHintSeen: wordsHintSeen ?? this.wordsHintSeen,
  );

  String encode() => jsonEncode({
    'name': childName,
    'birth': birth?.toIso8601String(),
    'bilingual': bilingual,
    'onboarded': onboarded,
    'done': done.toList(),
    'doneOn': doneOn,
    'checked': checked.toList(),
    'words': [for (final w in words) w.toJson()],
    'streak': streak,
    'lastDay': lastDay,
    'activitiesDone': activitiesDone,
    'wordsHintSeen': wordsHintSeen,
  });

  factory SpeechState.decode(String raw) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final birth = j['birth'] as String?;
    return SpeechState(
      childName: j['name'] as String? ?? '',
      birth: birth == null ? null : DateTime.tryParse(birth),
      bilingual: j['bilingual'] as bool? ?? false,
      onboarded: j['onboarded'] as bool? ?? false,
      done: {...(j['done'] as List? ?? const []).cast<String>()},
      doneOn: {
        for (final e in (j['doneOn'] as Map? ?? const {}).entries)
          e.key as String: e.value as int,
      },
      checked: {...(j['checked'] as List? ?? const []).cast<String>()},
      words: [
        for (final w in (j['words'] as List? ?? const []))
          LoggedWord.fromJson(w as Map<String, dynamic>),
      ],
      streak: j['streak'] as int? ?? 0,
      lastDay: j['lastDay'] as int? ?? 0,
      activitiesDone: j['activitiesDone'] as int? ?? 0,
      wordsHintSeen: j['wordsHintSeen'] as bool? ?? false,
    );
  }

  /// Marking an activity done moves the streak: one day later continues it,
  /// the same day keeps it, a gap restarts it at one.
  SpeechState withActivityDone(String id, DateTime now) {
    final today = dayNumber(now);
    final nextStreak = lastDay == today
        ? (streak == 0 ? 1 : streak)
        : (lastDay == today - 1 ? streak + 1 : 1);
    return copyWith(
      done: {...done, id},
      doneOn: {...doneOn, id: today},
      streak: nextStreak,
      lastDay: today,
      activitiesDone: activitiesDone + 1,
    );
  }

  SpeechState withMilestone(String id, bool value) => copyWith(
    checked: value ? {...checked, id} : ({...checked}..remove(id)),
  );

  SpeechState withWord(String word, DateTime now) =>
      copyWith(words: [...words, LoggedWord(word: word.trim(), day: dayNumber(now))]);

  /// Fix a logged word in place, keeping the day it was first said.
  SpeechState withWordEdited(int index, String word) {
    final next = [...words];
    next[index] = LoggedWord(word: word.trim(), day: next[index].day);
    return copyWith(words: next);
  }
}

/// The band list, in the order the app shows it.
List<String> get bandOrder => List.unmodifiable(_bands);
