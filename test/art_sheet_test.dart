import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toddlerspeech/art.dart';

/// Renders every drawing on a labelled sheet, so a picture can be looked at
/// full size instead of trusted because the code compiles.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Without a real font the labels render as blank boxes, which hides the
    // name under each drawing and reads like a warning.
    final loader = FontLoader('NotoLatin');
    for (final file in ['NotoSans-Regular.ttf', 'NotoSans-Bold.ttf']) {
      final path = 'assets/fonts/$file';
      if (!File(path).existsSync()) continue;
      loader.addFont(
        Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
      );
    }
    await loader.load();
  });

  test('every activity has a valid explicit drawing in the generated map', () {
    final content =
        jsonDecode(File('assets/activities.json').readAsStringSync())
            as Map<String, dynamic>;
    final activities = (content['activities'] as List)
        .cast<Map<String, dynamic>>();
    final ids = activities.map((a) => a['id'] as String).toSet();
    expect(ids.length, activities.length);
    expect(artByActivity.keys.toSet(), ids);
    final subjects = artSubjects.toSet();
    for (final a in activities) {
      final id = a['id'] as String;
      expect(subjects, contains(a['art']), reason: id);
      expect(artByActivity[id], a['art'], reason: id);
    }
  });

  testWidgets('drawing sheet', (tester) async {
    const perPage = 20;
    const cell = 260.0;
    const cols = 4;
    final pages = (artSubjects.length / perPage).ceil();
    for (var page = 0; page < pages; page++) {
      final names = artSubjects.skip(page * perPage).take(perPage).toList();
      tester.view.physicalSize = const Size(cols * cell, 5 * (cell + 34));
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            fontFamily: 'NotoLatin',
            colorSchemeSeed: const Color(0xFF6C4FD8),
          ),
          home: ColoredBox(
            color: Colors.white,
            child: Wrap(
              children: [
                for (final name in names)
                  SizedBox(
                    width: cell,
                    height: cell + 34,
                    child: Column(
                      children: [
                        SizedBox(
                          width: cell,
                          height: cell,
                          child: Center(
                            child: ActivityArt(name: name, size: cell - 16),
                          ),
                        ),
                        Text(
                          name,
                          style: const TextStyle(
                            fontFamily: 'NotoLatin',
                            fontSize: 15,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/sheet_$page.png'),
      );
    }
  });
}
