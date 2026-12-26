import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/domain/quick_access.dart';

void main() {
  test('every default shortcut is read back from its id', () {
    for (final item in QuickAccessItem.defaults) {
      expect(QuickAccessItem.tryParse(item.id), item);
    }
  });

  test('unknown or damaged ids are dropped', () {
    for (final id in ['', 'surah', 'surah:0', 'surah:115', 'verse:2', 'x:1']) {
      expect(QuickAccessItem.tryParse(id), isNull, reason: id);
    }
  });
}
