import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toddlerspeech/l10n/app_localizations.dart';
import 'package:toddlerspeech/main.dart';
import 'package:toddlerspeech/pro.dart';
import 'package:toddlerspeech/speech.dart';
import 'package:toddlerspeech/ui_shared.dart';

/// Reads every string the Arabic build actually paints on the reading screens
/// and fails on English text.
///
/// This checks the rendered tree, not the ARB files: a string can be fully
/// translated and still reach the screen in English through a fallback, a
/// hard-coded literal, or a content asset. Latin letters are allowed only for
/// proper names: the app, the CDC, the plan, the two stores.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Same fixed date as the capture goldens, so the screens audited
    // here are the same every day.
    appClock = () => DateTime(2026, 12, 18, 12);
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

  // Latin runs that are names, not English prose.
  // Latin runs that are names, not English prose: the app's own name, the
  // CDC's acronym, the plan name, and the two stores the plan is sold through.
  const allowed = ['ROIDNET', 'RoidNet', 'CDC', 'Pro', 'Google Play', 'App Store'];

  testWidgets('the Arabic screens paint no English', (tester) async {
    tester.view.physicalSize = const Size(1320, 6000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final content = await Content.load(_FileBundle());

    final screens = <(String, Widget)>[
      ('today', const Shell(tab: 0)),
      ('activities', const Shell(tab: 1)),
      ('milestones', const Shell(tab: 2)),
      ('words', const Shell(tab: 3)),
      ('settings', const Shell(tab: 4)),
      ('progress', const ProgressPage()),
      ('flags', const RedFlagsPage()),
      ('welcome', const Onboarding()),
      ('terms', const PolicyPage(terms: true)),
      ('detail', ActivityPage(id: _childActivity(content))),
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
          ],
        ),
      ),
    ];

    final offenders = <String>[];
    for (final (name, screen) in screens) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            speechProvider.overrideWith(() => _Seeded(_seed)),
            languageProvider.overrideWith(() => _FixedLanguage('ar')),
            contentProvider.overrideWith((ref) async => content),
          ],
          child: _Frame(key: ValueKey(name), child: screen),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
        final text = rich.text.toPlainText();
        if (!RegExp('[A-Za-z]').hasMatch(text)) continue;
        var rest = text;
        for (final ok in allowed) {
          rest = rest.replaceAll(ok, '');
        }
        if (RegExp('[A-Za-z]').hasMatch(rest)) {
          offenders.add('$name: $text');
        }
      }
    }

    // Tear down before the ads SDK's init timer fires into a dead tree.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 30));

    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}

final _seed = SpeechState(
  childName: 'آدم',
  birth: DateTime(2026, 12, 18, 12).subtract(const Duration(days: 430)),
  bilingual: true,
  onboarded: true,
  done: const {'a003', 'a011', 'a019'},
  doneOn: {'a003': 3, 'a011': 2, 'a019': 1},
  checked: const {'m0501', 'm0502', 'm0503'},
  words: [
    for (var i = 0; i < 9; i++)
      LoggedWord(
        word: ['ماما', 'بابا', 'ماء', 'حليب', 'لا', 'خلاص'][i % 6],
        day: dayNumber(DateTime(2026, 12, 18, 12)) - [0, 0, 1, 2, 2, 3, 4, 5, 6][i],
      ),
  ],
  streak: 6,
  lastDay: 3,
  activitiesDone: 12,
);

String _childActivity(Content content) {
  final band = content.inBand('b12_18');
  return (band.isEmpty ? content.activities : band).first.id;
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

class _Frame extends StatelessWidget {
  const _Frame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildTheme(Brightness.light, arabic: true),
    home: child,
  );
}

class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
}

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}
