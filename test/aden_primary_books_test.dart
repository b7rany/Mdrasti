import 'package:flutter_test/flutter_test.dart';
import 'package:mdrasti/data/aden_primary_books.dart';

void main() {
  group('Aden primary books catalogue', () {
    test('contains only the six primary grades', () {
      expect(adenPrimaryBooks, isNotEmpty);
      expect(adenPrimaryBooks.map((book) => book.grade).toSet(), {1, 2, 3, 4, 5, 6});
    });

    test('contains the 52 linked entries after excluding the broken source link', () {
      expect(adenPrimaryBooks, hasLength(52));
    });

    test('every entry has a unique id and a secure Google Drive link', () {
      final ids = adenPrimaryBooks.map((book) => book.id).toSet();
      expect(ids.length, adenPrimaryBooks.length);
      for (final book in adenPrimaryBooks) {
        expect(book.driveFileId, isNotEmpty);
        expect(Uri.parse(book.sourceUrl).scheme, 'https');
        expect(Uri.parse(book.pdfUrl).scheme, 'https');
        expect(book.sourceUrl, contains(book.driveFileId));
        expect(book.pdfUrl, contains(book.driveFileId));
      }
    });

    test('each grade has at least one listed book', () {
      for (var grade = 1; grade <= 6; grade++) {
        expect(
          adenPrimaryBooks.where((book) => book.grade == grade),
          isNotEmpty,
        );
      }
    });
  });
}
