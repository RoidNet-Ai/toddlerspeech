import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:toddlerspeech/art.dart';

/// Renders every drawing on a labelled sheet, so a picture can be looked at
/// full size instead of trusted because the code compiles.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
          theme: ThemeData(colorSchemeSeed: const Color(0xFF6C4FD8)),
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
                        Text(name, style: const TextStyle(fontSize: 15)),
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
