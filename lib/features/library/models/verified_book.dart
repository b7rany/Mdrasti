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

class VerifiedBook {
  const VerifiedBook({
    required this.id,
    required this.title,
    required this.gradeNumber,
    required this.subjectId,
    required this.editionYear,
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
  });

  final String id, title, subjectId, sourceName, sourceUrl, pdfUrl;
  final int gradeNumber, editionYear, fileSizeBytes;
  final bool approved;
  /// نص مطابق للكتاب يرفعه المسؤول بعد مراجعته، لا يُخمن من ملف PDF.
  final String? narrationText;

  /// النص الإنجليزي والترجمة العربية يضافان لكل مقطع بعد المراجعة.
  final String? englishText;
  final String? arabicTranslation;
  final List<EnglishVocabularyItem> vocabulary;
  final bool translationApproved;

  bool get hasApprovedTranslation =>
      isVerified &&
      translationApproved &&
      (englishText?.trim().isNotEmpty ?? false) &&
      (arabicTranslation?.trim().isNotEmpty ?? false);

  bool get isVerified =>
      approved &&
      title.trim().isNotEmpty &&
      editionYear > 0 &&
      sourceName.trim().isNotEmpty &&
      Uri.tryParse(sourceUrl)?.hasAbsolutePath == true &&
      Uri.tryParse(pdfUrl)?.hasAbsolutePath == true &&
      fileSizeBytes > 0;

  String get formattedSize => fileSizeBytes >= 1048576
      ? '${(fileSizeBytes / 1048576).toStringAsFixed(1)} MB'
      : '${(fileSizeBytes / 1024).toStringAsFixed(0)} KB';
}
