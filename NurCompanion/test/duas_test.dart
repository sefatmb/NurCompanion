import 'package:flutter_test/flutter_test.dart';
import 'package:nur_companion/screens/duas_screen.dart';

void main() {
  final duas = allDuas();

  test('every dua has a unique number and its Arabic, meaning and name', () {
    final ids = duas.map((d) => d.id).toSet();
    expect(ids.length, duas.length);
    for (final d in duas) {
      expect(d.textArabic.trim(), isNotEmpty, reason: d.id);
      expect(d.translation.trim(), isNotEmpty, reason: d.id);
      expect(d.duaName.trim(), isNotEmpty, reason: d.id);
    }
  });

  test('the newly added duas (31 and up) each name their source', () {
    final added = duas.where((d) => int.parse(d.id) > 30).toList();
    expect(added.length, greaterThanOrEqualTo(15));
    for (final d in added) {
      expect(d.source, isNotEmpty, reason: d.duaName);
      expect(d.link, startsWith('https://'), reason: d.duaName);
    }
  });
}
