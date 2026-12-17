import 'package:flutter_test/flutter_test.dart';
import 'package:mdrasti/features/library/models/book_download_option.dart';
import 'package:mdrasti/features/library/models/verified_book.dart';

void main() {
  VerifiedBook book({
    String sourceUrl = 'https://example.edu.ye/source',
    String pdfUrl = 'https://example.edu.ye/book.pdf',
    int editionYear = 2014,
    bool approved = true,
    List<BookDownloadOption> downloadOptions = const [],
    int gradeNumber = 1,
    String? track,
    BookCurriculumType curriculumType = BookCurriculumType.aden,
    String? englishText,
    String? arabicTranslation,
    bool translationApproved = false,
  }) => VerifiedBook(
    id: 'arabic-grade-1',
    title: 'كتاب اللغة العربية',
    gradeNumber: gradeNumber,
    subjectId: 'arabic',
    track: track,
    editionYear: editionYear,
    curriculumType: curriculumType,
    sourceName: 'وزارة التربية والتعليم',
    sourceUrl: sourceUrl,
    pdfUrl: pdfUrl,
    fileSizeBytes: 1024,
    approved: approved,
    downloadOptions: downloadOptions,
    englishText: englishText,
    arabicTranslation: arabicTranslation,
    translationApproved: translationApproved,
  );

  test('accepts approved HTTPS book and classifies 2014 as Aden', () {
    expect(book().isVerified, isTrue);
    expect(book().curriculumRegion, 'عدن');
  });

  test('curriculum type is explicit and independent from edition year', () {
    expect(book(editionYear: 2025).curriculumRegion, 'عدن');
    expect(book(editionYear: 2014, curriculumType: BookCurriculumType.shared).curriculumRegion, 'مشترك');
  });

  test('rejects unapproved books', () {
    expect(book(approved: false).isVerified, isFalse);
  });

  test('rejects insecure or non-web source and PDF URLs', () {
    expect(book(sourceUrl: 'http://example.edu.ye/source').isVerified, isFalse);
    expect(book(sourceUrl: '/relative/source').isVerified, isFalse);
    expect(book(pdfUrl: 'http://example.edu.ye/book.pdf').isVerified, isFalse);
    expect(book(pdfUrl: 'file:///book.pdf').isVerified, isFalse);
  });

  test('only exposes download qualities with secure links and known sizes', () {
    const valid = BookDownloadOption(
      quality: BookFileQuality.economy,
      downloadUrl: 'https://cdn.example.edu.ye/book-small.pdf',
      fileSizeBytes: 512,
    );
    const invalid = BookDownloadOption(
      quality: BookFileQuality.high,
      downloadUrl: 'http://cdn.example.edu.ye/book-high.pdf',
      fileSizeBytes: 1024,
    );
    expect(valid.isValid, isTrue);
    expect(invalid.isValid, isFalse);
    expect(book(downloadOptions: [valid, invalid]).availableDownloadOptions, [valid]);
  });

  test('requires a valid track for third secondary books only', () {
    expect(book(gradeNumber: 12).isVerified, isFalse);
    expect(book(gradeNumber: 12, curriculumType: BookCurriculumType.shared).isVerified, isTrue);
    expect(book(gradeNumber: 12, curriculumType: BookCurriculumType.shared).gradeDisplayName, 'الثالث الثانوي - مشترك');
    expect(book(gradeNumber: 12, track: 'علمي').isVerified, isTrue);
    expect(book(gradeNumber: 12, track: 'أدبي').isVerified, isTrue);
    expect(book(gradeNumber: 12, track: 'علمي').gradeDisplayName, 'الثالث الثانوي - علمي');
    expect(book(gradeNumber: 12, track: 'أدبي').gradeDisplayName, 'الثالث الثانوي - أدبي');
    expect(book(gradeNumber: 12, track: 'عام').isVerified, isFalse);
    expect(book(track: 'علمي').isVerified, isFalse);
  });

  test('only exposes translations when content and approval are present', () {
    expect(
      book(
        englishText: 'Hello',
        arabicTranslation: 'مرحباً',
        translationApproved: true,
      ).hasApprovedTranslation,
      isTrue,
    );
    expect(
      book(englishText: 'Hello', arabicTranslation: 'مرحباً')
          .hasApprovedTranslation,
      isFalse,
    );
    expect(
      book(englishText: 'Hello', translationApproved: true)
          .hasApprovedTranslation,
      isFalse,
    );
  });

  test('rejects a quality with a zero or negative size', () {
    const invalid = BookDownloadOption(
      quality: BookFileQuality.original,
      downloadUrl: 'https://cdn.example.edu.ye/book.pdf',
      fileSizeBytes: 0,
    );
    expect(invalid.isValid, isFalse);
  });
}
