import 'package:flutter_test/flutter_test.dart';
import 'package:mdrasti/features/library/models/verified_book.dart';

void main() {
  VerifiedBook book({
    String sourceUrl = 'https://example.edu.ye/source',
    String pdfUrl = 'https://example.edu.ye/book.pdf',
    int editionYear = 2014,
    bool approved = true,
  }) => VerifiedBook(
    id: 'arabic-grade-1',
    title: 'كتاب اللغة العربية',
    gradeNumber: 1,
    subjectId: 'arabic',
    editionYear: editionYear,
    sourceName: 'وزارة التربية والتعليم',
    sourceUrl: sourceUrl,
    pdfUrl: pdfUrl,
    fileSizeBytes: 1024,
    approved: approved,
  );

  test('accepts a fully described approved book with HTTPS sources', () {
    expect(book().isVerified, isTrue);
    expect(book().curriculumRegion, 'عدن');
  });

  test('classifies editions after 2014 as requiring curriculum confirmation', () {
    expect(book(editionYear: 2015).curriculumRegion, 'تحتاج تحديد المنهج');
  });

  test('rejects unapproved books', () {
    expect(book(approved: false).isVerified, isFalse);
  });

  test('rejects insecure or non-web source URLs', () {
    expect(book(sourceUrl: 'http://example.edu.ye/source').isVerified, isFalse);
    expect(book(sourceUrl: '/relative/source').isVerified, isFalse);
  });

  test('rejects insecure or non-web PDF URLs', () {
    expect(book(pdfUrl: 'http://example.edu.ye/book.pdf').isVerified, isFalse);
    expect(book(pdfUrl: 'file:///book.pdf').isVerified, isFalse);
  });
}
