import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toddlerspeech/l10n/app_localizations.dart';
import 'package:toddlerspeech/art.dart';
import 'package:toddlerspeech/ads/ad_config.dart';
import 'package:toddlerspeech/iap_config.dart';
import 'package:toddlerspeech/main.dart';
import 'package:toddlerspeech/pro.dart';
import 'package:toddlerspeech/speech.dart';
import 'package:toddlerspeech/ui_shared.dart';

/// Renders the app's own screens through its real widget tree and writes them
/// as PNGs. The store art places these files inside its frames, so a frame can
/// never show a picture of the app that the app does not actually draw.
///
/// Run with: flutter test --update-goldens test/capture_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Fixed date for the golden run: the daily plan rotates by day, the
    // progress chart is drawn by weekday and the age label moves with the
    // calendar, so goldens taken against the wall clock failed most days
    // (Gates runs 50267630073 / 50244570161). Every screen reads "today"
    // through appClock, pinned here; the seed below is relative to it.
    appClock = () => DateTime(2026, 12, 18, 12);
    // Ads off for the golden run, pinned here rather than inherited from
    // whether an AdMob id happens to exist: the store frames must be the same
    // picture whether or not the app has a record.
    AdConfig.forceAdsOff = true;
    await _loadFont('NotoLatin', ['NotoSans-Regular.ttf', 'NotoSans-Bold.ttf']);
    await _loadFont('Poppins', [
      'Poppins-Regular.ttf',
      'Poppins-Medium.ttf',
      'Poppins-SemiBold.ttf',
      'Poppins-Bold.ttf',
    ]);
    await _loadFont('Almarai', [
      'Almarai-Regular.ttf',
      'Almarai-Bold.ttf',
      'Almarai-ExtraBold.ttf',
    ]);
    await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
  });

  // The seeded words are demo data for the screenshots, so they follow the
  // capture's language: an Arabic parent should not see English words on the
  // progress screen. The app itself starts with no words at all.
  const seedWords = {
    'en': ['mama', 'ball', 'more', 'dog', 'up', 'water', 'book', 'duck', 'bubble'],
    'ar': ['ماما', 'بابا', 'ماء', 'حليب', 'لا', 'خلاص', 'كتاب', 'بطة', 'كرة'],
  };

  SpeechState seedFor(String locale, Content content) {
    final today = dayNumber(appClock());
    // A name in the frame's own script: an Arabic page must not carry a Latin
    // name, and a Latin page must not carry an Arabic one.
    final child = locale == 'ar' ? 'آدم' : 'Adam';
    final base = SpeechState(
      childName: child,
      birth: appClock().subtract(const Duration(days: 430)),
      bilingual: true,
      onboarded: true,
      done: const {'a003', 'a011', 'a019'},
      doneOn: {'a003': today, 'a011': today - 1, 'a019': today - 2},
      checked: const {'m0501', 'm0502', 'm0503'},
      // Nine words logged, five of them inside the last seven days, so the
      // progress chart has bars and the weekly goal on Today reads as a goal
      // being met rather than a count that overshoots it.
      words: [
        for (var i = 0; i < 9; i++)
          LoggedWord(
            word: seedWords[locale]![i],
            day: today - [0, 0, 1, 2, 3, 8, 9, 10, 11][i],
          ),
      ],
      wordsHintSeen: true,
      streak: 6,
      lastDay: today,
      activitiesDone: 12,
    );
    // One activity of today's own plan already done, so the Today frame does
    // not read "0 of 3 done" over three untouched activities: a parent with
    // nine words logged and nothing done today is a state the product does not
    // have. The plan rests what is done, so the candidate is checked against
    // the plan it produces rather than assumed to stay in it.
    final band = base.band(appClock());
    final open = openActivityIds(content, pro: false, rewardedExtra: 0);
    final pool = [
      for (final a in content.inBand(band))
        if (open.contains(a.id)) a,
    ];
    SpeechState withDone(String id) => SpeechState(
      childName: base.childName,
      birth: base.birth,
      bilingual: base.bilingual,
      onboarded: base.onboarded,
      done: {...base.done, id},
      doneOn: {...base.doneOn, id: today},
      checked: base.checked,
      words: base.words,
      streak: base.streak,
      lastDay: base.lastDay,
      activitiesDone: base.activitiesDone,
      wordsHintSeen: base.wordsHintSeen,
    );
    List<Activity> planOf(SpeechState s) => smartTodayPlan(
      pool,
      day: today,
      doneIds: s.done,
      milestonesCheckedShare:
          content.milestones.isEmpty ? 0 : s.checked.length / content.milestones.length,
      wordsLogged: s.words.length,
      bilingual: s.bilingual,
      size: IAPConfig.dailyPlanSize,
    );
    for (final a in pool) {
      final candidate = withDone(a.id);
      if (planOf(candidate).any((p) => p.id == a.id)) return candidate;
    }
    return base;
  }

  for (final locale in ['en', 'ar']) {
    testWidgets('captures the app screens in $locale', (tester) async {
      tester.view.physicalSize = const Size(1320, 3000);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      final content = await Content.load(_FileBundle());

      for (final (name, screen) in _shots(content)) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              speechProvider.overrideWith(() => _Seeded(seedFor(locale, content))),
              languageProvider.overrideWith(() => _FixedLanguage(locale)),
              contentProvider.overrideWith((ref) async => content),
              // The word list is the one screen whose header counts a free
              // allowance, and a store frame may not carry the word "free".
              // Pro for that shot only: the library keeps its locked rows.
              if (name == 'words')
                proActiveProvider.overrideWith(_FixedPro.new),
            ],
            // A fresh key per shot, so each screen builds its own State
            // instead of the previous shot's Shell being reused.
            child: _Frame(
              key: ValueKey('${name}_$locale'),
              locale: locale,
              child: screen,
            ),
          ),
        );
        // Two pumps: one for the async content provider, one to lay it out.
        // No pumpAndSettle here: the ad bar keeps a retry timer alive.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        final by = _scroll[name] ?? 0;
        if (by > 0) {
          // Scroll to the first row the free tier locks: a locked row is only
          // worth a frame with real content around it, and the free set is the
          // app's own computation, not a hand-picked id.
          final open = openActivityIds(content, pro: false, rewardedExtra: 0);
          final locked = content.activities.firstWhere(
            (a) => !open.contains(a.id),
          );
          await tester.scrollUntilVisible(
            find.text(locked.titleIn(locale)),
            by,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pump();
        }
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/${name}_$locale.png'),
        );
      }

      // Tear the tree down and let the ads SDK's init timeout expire, so no
      // timer outlives the test.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 30));
    });
  }

  // The iPad store set has to show the app laid out for a tablet, not a phone
  // capture enlarged. 2048x2732 at 2x is a 12.9" iPad's own 1024x1366 logical
  // surface, so the widget tree lays itself out for that width and the frames
  // are composed around a real tablet screen.
  for (final locale in ['en', 'ar']) {
    testWidgets('captures the app screens on a tablet in $locale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(2048, 2732);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);

      final content = await Content.load(_FileBundle());

      for (final (name, screen) in _shots(content)) {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              speechProvider.overrideWith(() => _Seeded(seedFor(locale, content))),
              languageProvider.overrideWith(() => _FixedLanguage(locale)),
              contentProvider.overrideWith((ref) async => content),
              // The word list is the one screen whose header counts a free
              // allowance, and a store frame may not carry the word "free".
              // Pro for that shot only: the library keeps its locked rows.
              if (name == 'words')
                proActiveProvider.overrideWith(_FixedPro.new),
            ],
            child: _Frame(
              key: ValueKey('tablet_${name}_$locale'),
              locale: locale,
              child: screen,
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));
        final by = _scroll[name] ?? 0;
        if (by > 0) {
          // Scroll to the first row the free tier locks: a locked row is only
          // worth a frame with real content around it, and the free set is the
          // app's own computation, not a hand-picked id.
          final open = openActivityIds(content, pro: false, rewardedExtra: 0);
          final locked = content.activities.firstWhere(
            (a) => !open.contains(a.id),
          );
          await tester.scrollUntilVisible(
            find.text(locked.titleIn(locale)),
            by,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pump();
        }
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tablet/${name}_$locale.png'),
        );
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 30));
    });
  }

  for (final locale in ['en', 'ar']) {
    testWidgets('picture-led Today and library fit a small $locale phone', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final content = await Content.load(_FileBundle());
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            speechProvider.overrideWith(() => _Seeded(seedFor(locale, content))),
            languageProvider.overrideWith(() => _FixedLanguage(locale)),
            contentProvider.overrideWith((ref) async => content),
          ],
          child: _Frame(locale: locale, scaler: 1.4, child: const Shell()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final l = AppLocalizations.of(tester.element(find.byType(Shell)))!;
      final start = find.widgetWithText(FilledButton, l.startActivity);
      expect(start, findsOneWidget);
      await tester.ensureVisible(start);
      await tester.pump();
      expect(start.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(l.activitiesTab).hitTestable());
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(ActivityArt).hitTestable(), findsWidgets);
      // If the whole library is eagerly mounted, hundreds of art widgets would
      // exist in the tree even though only a few cards fit the viewport.
      expect(find.byType(ActivityArt).evaluate().length, lessThan(30));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 30));
    });
  }
}

class _Seeded extends SpeechNotifier {
  _Seeded(this.seed);
  final SpeechState seed;
  @override
  SpeechState build() => seed;
}

class _FixedPro extends ProActiveNotifier {
  @override
  bool build() => true;
}

class _FixedLanguage extends AppLanguage {
  _FixedLanguage(this.code);
  final String code;
  @override
  String build() => code;
}

class _Frame extends StatelessWidget {
  const _Frame({
    super.key,
    required this.locale,
    required this.child,
    this.scaler,
  });
  final String locale;
  final Widget child;
  final double? scaler;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: Locale(locale),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildTheme(Brightness.light, arabic: locale == 'ar'),
    builder: scaler == null
        ? null
        : (context, screen) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scaler!)),
            child: screen!,
          ),
    home: child,
  );
}

/// Reads the app's own asset JSON from the package directory. `rootBundle`
/// never answers inside `flutter test`, and the data is the same file.
class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());

  // Overridden because the inherited loadString hands large assets to an
  // isolate, and an isolate's result never arrives inside the fake-async
  // zone a widget test runs in.
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
}

/// The screens the store art shows, in the order the two stores display them.
/// Phone and tablet captures render the same list, so a set cannot drift from
/// the other by someone editing one of them.
/// Shots that need the list scrolled before the frame is taken.
const _scroll = {'activitieslocked': 300.0};

List<(String, Widget)> _shots(Content content) => [
  ('today', const Shell(tab: 0)),
  ('activities', const Shell(tab: 1)),
  // The same list further down, where a locked row sits among real ones: the
  // free tier's own screen, with content under the lock rather than an empty
  // page under a card.
  ('activitieslocked', const Shell(tab: 1)),
  ('milestones', const Shell(tab: 2)),
  ('words', const Shell(tab: 3)),
  ('settings', const Shell(tab: 4)),
  ('flags', const RedFlagsPage()),
  ('progress', const ProgressPage()),
  ('welcome', const Onboarding()),
  ('terms', const PolicyPage(terms: true)),
  ('detail', ActivityPage(id: _childActivity(content))),
  // The Pro-only side of the same screen: a family on the free tier reads the
  // plan, the minutes and what Pro opens, which is the app's own paywall path
  // without a price in it.
  ('prodetail', ActivityPage(id: _lockedActivity(content))),
  // The same screen for a later age band: the store set needs a frame that
  // carries no developer name, and the settings footer and the terms button
  // both print one, so the second detail frame shows the plan at 2-3 years
  // instead of repeating the toddler's.
  ('detail2', ActivityPage(id: _bandActivity(content, 'b2_3'))),
  // The paywall is the other screen a parent reads before paying, so it is
  // captured with real offers rather than left to be judged by eye.
  (
    'pro',
    ProPage(
      offers: [
        StoreOffer(
          id: 'pro_yearly',
          price: r'$19.99',
          benefits: const [],
          openPurchase: () async {},
        ),
        StoreOffer(
          id: 'pro_monthly',
          price: r'$3.99',
          benefits: const [],
          openPurchase: () async {},
        ),
      ],
    ),
  ),
];

/// An activity in the child's own band, so the detail screen shows the plan
/// a family on the free tier actually sees.
String _childActivity(Content content) {
  // The seeded child is about 14 months old; the first activity of that
  // band is inside the free tier, so the detail screen is the open one.
  final band = content.inBand('b12_18');
  return (band.isEmpty ? content.activities : band).first.id;
}

/// The first activity of a later age band, so the second detail frame shows a
/// different plan rather than the toddler's own one twice.
String _bandActivity(Content content, String band) {
  final list = content.inBand(band);
  return (list.isEmpty ? content.activities : list).first.id;
}

/// A Pro-only activity, so the detail screen shows the locked state rather
/// than the free one the seeded child can open.
String _lockedActivity(Content content) {
  final open = openActivityIds(content, pro: false, rewardedExtra: 0);
  final band = content.inBand('b12_18');
  final pool = band.isEmpty ? content.activities : band;
  return pool.firstWhere((a) => !open.contains(a.id),
      orElse: () => content.activities.last).id;
}

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final path = 'assets/fonts/$file';
    if (!File(path).existsSync()) continue;
    loader.addFont(
      Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
    );
  }
  await loader.load();
}
