import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Writes store/counts.json from the app's own content.
///
/// Every number a store frame prints is read from this file, so a frame cannot
/// say 200 activities while the app ships 569. Run it before store/make_art.py:
///   flutter test test/counts_test.dart
void main() {
  test('counts.json matches the content the app ships', () {
    final activities = jsonDecode(File('assets/activities.json').readAsStringSync())
        as Map<String, dynamic>;
    final milestones = jsonDecode(File('assets/milestones.json').readAsStringSync())
        as Map<String, dynamic>;

    final n = (activities['activities'] as List).length;
    final groups = milestones['groups'] as List;
    final m = groups.fold<int>(
        0, (sum, g) => sum + ((g as Map)['items'] as List).length);
    final r = (milestones['redFlags'] as List).length;

    expect(n, greaterThan(0));
    expect(m, greaterThan(0));

    File('store/counts.json').writeAsStringSync(
        '${const JsonEncoder.withIndent(' ').convert({'n': n, 'm': m, 'r': r})}\n');
  });
}
