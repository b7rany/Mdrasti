import 'book_download_option.dart';

class EnglishVocabularyItem {
  const EnglishVocabularyItem({
    required this.word,
    required this.meaning,
    this.pronunciation,
    this.example,
  });

  final String word;
  final String meaning;
  final String? pronunciation;
  final String? example;
}

enum BookCurriculumType { aden, shared }

class VerifiedBook {
  const VerifiedBook({
    required this.id,
    required this.title,
    required this.gradeNumber,
    required this.subjectId,
    this.track,
    required this.editionYear,
    required this.curriculumType,
    required this.sourceName,
    required this.sourceUrl,
    required this.pdfUrl,
    required this.fileSizeBytes,
    required this.approved,
    this.narrationText,
    this.englishText,
    this.arabicTranslation,
    this.vocabulary = const [],
    this.translationApproved = false,
    this.downloadOptions = const [],
  });

  final String id, title, subjectId, sourceName, sourceUrl, pdfUrl;
  final int gradeNumber, editionYear, fileSizeBytes;
  final BookCurriculumType curriculumType;
  /// مسار الثالث الثانوي فقط: علمي أو أدبي.
  final String? track;
  final bool approved;
  final String? narrationText;
  final String? englishText;
  final String? arabicTranslation;
  final List<EnglishVocabularyItem> vocabulary;
  final bool translationApproved;

  /// لا تظهر الجودة للمستخدم إلا إذا كان لها رابط HTTPS وحجم فعلي موثق.
  final List<BookDownloadOption> downloadOptions;

  List<BookDownloadOption> get availableDownloadOptions =>
      downloadOptions.where((option) => option.isValid).toList(growable: false);

  bool get hasApprovedTranslation =>
      isVerified && translationApproved &&
      (englishText?.trim().isNotEmpty ?? false) &&
      (arabicTranslation?.trim().isNotEmpty ?? false);

  String get curriculumRegion => switch (curriculumType) {
        BookCurriculumType.aden => 'عدن',
        BookCurriculumType.shared => 'مشترك',
      };

  bool get isVerified {
    final source = Uri.tryParse(sourceUrl);
    final pdf = Uri.tryParse(pdfUrl);
    return approved && id.trim().isNotEmpty && title.trim().isNotEmpty &&
        gradeNumber >= 1 && gradeNumber <= 12 &&
        (gradeNumber == 12
            ? (track == null
                ? curriculumType == BookCurriculumType.shared
                : const {'علمي', 'أدبي'}.contains(track))
            : track == null) &&
        subjectId.trim().isNotEmpty && editionYear > 0 &&
        sourceName.trim().isNotEmpty &&
        _isSecureWebUrl(source) && _isSecureWebUrl(pdf) &&
        fileSizeBytes > 0;
  }

  bool _isSecureWebUrl(Uri? uri) =>
      uri != null && uri.isAbsolute &&
      uri.scheme.toLowerCase() == 'https' && uri.host.isNotEmpty;

  String get gradeDisplayName => gradeNumber == 12
      ? 'الثالث الثانوي - ${track ?? (curriculumType == BookCurriculumType.shared ? 'مشترك' : '')}'
      : 'الصف $gradeNumber';

  String get formattedSize => fileSizeBytes >= 1048576
      ? '${(fileSizeBytes / 1048576).toStringAsFixed(1)} MB'
      : '${(fileSizeBytes / 1024).toStringAsFixed(0)} KB';
}
