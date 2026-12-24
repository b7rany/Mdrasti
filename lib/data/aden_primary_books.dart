class AdenPrimaryBook {
  const AdenPrimaryBook({
    required this.id,
    required this.grade,
    required this.subject,
    required this.part,
    required this.driveFileId,
  });

  final String id;
  final int grade;
  final String subject;
  final String part;
  final String driveFileId;

  /// رابط Google Drive الأصلي الذي يعرض صفحة الملف.
  String get sourceUrl =>
      'https://drive.google.com/file/d/$driveFileId/view?usp=drivesdk';

  /// رابط التنزيل الذي يعيده Google Drive للملف نفسه.
  String get pdfUrl =>
      'https://drive.google.com/uc?export=download&id=$driveFileId';

  String get title => '$subject - الصف $grade $part'.trim();
}

/// روابط الكتب المنشورة في صفحة الأمجاد التعليمية لمنهج عدن الابتدائي.
/// لم تُنسخ ملفات PDF إلى التطبيق؛ يجري جلب الملف فقط عند القراءة أو التنزيل.
const adenPrimaryBooks = <AdenPrimaryBook>[
  // الصف الأول
  AdenPrimaryBook(id: 'aden-g1-quran-1', grade: 1, subject: 'القرآن الكريم والتربية الإسلامية', part: 'الجزء الأول', driveFileId: '1GP04uyq9Ywaz8tRjZGMvk0BaZSu0n3RS'),
  AdenPrimaryBook(id: 'aden-g1-quran-2', grade: 1, subject: 'القرآن الكريم والتربية الإسلامية', part: 'الجزء الثاني', driveFileId: '12zVGhf43cs2KWItOrd65Nkh3jcY3I5xw'),
  AdenPrimaryBook(id: 'aden-g1-reading-1', grade: 1, subject: 'القراءة', part: 'الجزء الأول', driveFileId: '15fdL3M6Sv_SQ8vxIcwtrIFTN86i8bExq'),
  AdenPrimaryBook(id: 'aden-g1-reading-2', grade: 1, subject: 'القراءة', part: 'الجزء الثاني', driveFileId: '1nZpemJdgriyrW7-YKDtcCy-BPSSirrE6'),
  AdenPrimaryBook(id: 'aden-g1-math-1', grade: 1, subject: 'الرياضيات', part: 'الجزء الأول', driveFileId: '1_xsKNOGbIyuxZecjTEJJjFneJmsWVSTf'),
  AdenPrimaryBook(id: 'aden-g1-science-1', grade: 1, subject: 'العلوم', part: 'الجزء الأول', driveFileId: '1Sk0Sop7seogocepZVIV3SSKznaknZ11q'),
  AdenPrimaryBook(id: 'aden-g1-science-2', grade: 1, subject: 'العلوم', part: 'الجزء الثاني', driveFileId: '1b1TeAvEB8wmWHAaN_o2lf4mHNf2igl3B'),

  // الصف الثاني
  AdenPrimaryBook(id: 'aden-g2-quran-1', grade: 2, subject: 'القرآن الكريم والتربية الإسلامية', part: 'الجزء الأول', driveFileId: '1WfudmfsbTepSeT5NMdlhvvaojyAJ1WNK'),
  AdenPrimaryBook(id: 'aden-g2-quran-2', grade: 2, subject: 'القرآن الكريم والتربية الإسلامية', part: 'الجزء الثاني', driveFileId: '1chkkeH1rY6OviY4Uksl3e5txEw5uqlPJ'),
  AdenPrimaryBook(id: 'aden-g2-reading-1', grade: 2, subject: 'القراءة', part: 'الجزء الأول', driveFileId: '130ugFBoGQ2S33K8ky22vF-b-v1HJBTtb'),
  AdenPrimaryBook(id: 'aden-g2-math-1', grade: 2, subject: 'الرياضيات', part: 'الجزء الأول', driveFileId: '1JiblV_lfhSy4aPEU0RSFWMK2Kropv4Cr'),
  AdenPrimaryBook(id: 'aden-g2-math-2', grade: 2, subject: 'الرياضيات', part: 'الجزء الثاني', driveFileId: '16RCwrBzOni1lBWrGFspYUv2j50Fv62fZ'),
  AdenPrimaryBook(id: 'aden-g2-science', grade: 2, subject: 'العلوم', part: '', driveFileId: '1BCbpSRxm2mRRtyDc8I-0uV-ZC2QvTWaY'),

  // الصف الثالث
  AdenPrimaryBook(id: 'aden-g3-quran-1', grade: 3, subject: 'القرآن الكريم', part: 'الجزء الأول', driveFileId: '1FHHHK1_w-uAwm4sNJfKq5ZUhGdM48RxC'),
  AdenPrimaryBook(id: 'aden-g3-quran-2', grade: 3, subject: 'القرآن الكريم', part: 'الجزء الثاني', driveFileId: '1lP921dToCctzooXEHrGxn9eZsxMuoDKw'),
  AdenPrimaryBook(id: 'aden-g3-reading-1', grade: 3, subject: 'القراءة', part: 'الجزء الأول', driveFileId: '14wZYlt65iiraEFSy6WUYtaT3O4-SwPdc'),
  AdenPrimaryBook(id: 'aden-g3-reading-2', grade: 3, subject: 'القراءة', part: 'الجزء الثاني', driveFileId: '1M4fCKbLyLSlJkPFAE36PuvVzBW0kb9KR'),
  AdenPrimaryBook(id: 'aden-g3-math-1', grade: 3, subject: 'الرياضيات', part: 'الجزء الأول', driveFileId: '1xlLk-WlgxiEjM23qfefBiJIYhrQtqVrz'),
  AdenPrimaryBook(id: 'aden-g3-math-2', grade: 3, subject: 'الرياضيات', part: 'الجزء الثاني', driveFileId: '1ZPT4BwA9zx3-du74u_J1Bo6PiXuVBoL5'),
  AdenPrimaryBook(id: 'aden-g3-science', grade: 3, subject: 'العلوم', part: '', driveFileId: '10shxenUd6wUt9CXIF0skThzRsQ9GxuU0'),
  AdenPrimaryBook(id: 'aden-g3-social', grade: 3, subject: 'التربية الاجتماعية', part: '', driveFileId: '1HT8fqadb7-rrf1z8fmM8o6UfrlgnkFF7'),

  // الصف الرابع
  AdenPrimaryBook(id: 'aden-g4-quran', grade: 4, subject: 'القرآن الكريم وعلومه', part: '', driveFileId: '1P0iJPpdyyVu3EJyyM5XsJN42Zi1l4-7y'),
  AdenPrimaryBook(id: 'aden-g4-islamic', grade: 4, subject: 'التربية الإسلامية', part: '', driveFileId: '1U22Amf4FLxyIjLni_SiiKvm-H7bLmX6V'),
  AdenPrimaryBook(id: 'aden-g4-arabic-1', grade: 4, subject: 'اللغة العربية', part: 'الجزء الأول', driveFileId: '1Fr7W5Thk3oCIVrhmgFJPh8g8VVAmNDKm'),
  AdenPrimaryBook(id: 'aden-g4-arabic-2', grade: 4, subject: 'اللغة العربية', part: 'الجزء الثاني', driveFileId: '141FmlQI9Mo32A3Op2uf2EO5SH8em6h1y'),
  AdenPrimaryBook(id: 'aden-g4-math-1', grade: 4, subject: 'الرياضيات', part: 'الجزء الأول', driveFileId: '1IIdj5XF-A6GJJkYdLfY8Yvt0RRdOibU_'),
  AdenPrimaryBook(id: 'aden-g4-math-2', grade: 4, subject: 'الرياضيات', part: 'الجزء الثاني', driveFileId: '1KRY2Wk87LDNR2lEQtDmaLNuA3qZ2kft1'),
  AdenPrimaryBook(id: 'aden-g4-science-1', grade: 4, subject: 'العلوم', part: 'الجزء الأول', driveFileId: '1Qc6KmGVL6eE5lnBktsT4AqWn7GU1Vh8v'),
  AdenPrimaryBook(id: 'aden-g4-science-2', grade: 4, subject: 'العلوم', part: 'الجزء الثاني', driveFileId: '1FBEOGEsxsKZqx1YfYR1S0JWXIKOlTNsI'),
  AdenPrimaryBook(id: 'aden-g4-social', grade: 4, subject: 'التربية الاجتماعية', part: '', driveFileId: '1g7OQzTWhbARZt8Vbiq2hvqpiwpyJPEkc'),

  // الصف الخامس
  AdenPrimaryBook(id: 'aden-g5-quran', grade: 5, subject: 'القرآن الكريم وعلومه', part: '', driveFileId: '1RUzF56b8E9jIo3cFwrj8y9CpI7MfHCaS'),
  AdenPrimaryBook(id: 'aden-g5-islamic', grade: 5, subject: 'التربية الإسلامية', part: '', driveFileId: '1HYoznr_vKVs6S6Yy3SSbUX7EEPxuvaUy'),
  AdenPrimaryBook(id: 'aden-g5-arabic-1', grade: 5, subject: 'اللغة العربية', part: 'الجزء الأول', driveFileId: '1FgWBdPGjXEQ4K6gnw4WMZpEpu7MCx-Ux'),
  AdenPrimaryBook(id: 'aden-g5-arabic-2', grade: 5, subject: 'اللغة العربية', part: 'الجزء الثاني', driveFileId: '1Frng_Idk4u0qyYSYsoiA8ErTBzWzS8QJ'),
  AdenPrimaryBook(id: 'aden-g5-math-1', grade: 5, subject: 'الرياضيات', part: 'الجزء الأول', driveFileId: '1u5205HCh9IvbVe43T1Qiyk8m4sxiPHSU'),
  AdenPrimaryBook(id: 'aden-g5-math-2', grade: 5, subject: 'الرياضيات', part: 'الجزء الثاني', driveFileId: '1s3KTLcuF_xCb4Op9R6Q-KlrOaICN4VBp'),
  AdenPrimaryBook(id: 'aden-g5-history', grade: 5, subject: 'التاريخ', part: '', driveFileId: '1qdw5HLX9aiZq7Eh_7xAVTYmOBSGgub8F'),
  AdenPrimaryBook(id: 'aden-g5-geography', grade: 5, subject: 'الجغرافيا', part: '', driveFileId: '1-wB5gpSaD0mIXwsmZ-hMa68l5EXTRiQR'),
  AdenPrimaryBook(id: 'aden-g5-national', grade: 5, subject: 'التربية الوطنية', part: '', driveFileId: '1lbKXRJVE3n2Sd39XG2Z4cI5rzBAXfw5s'),
  AdenPrimaryBook(id: 'aden-g5-science-1', grade: 5, subject: 'العلوم', part: 'الجزء الأول', driveFileId: '1WNTgY2tQg0UrHTGKyHciWJ6a_8FcPoOv'),
  AdenPrimaryBook(id: 'aden-g5-science-2', grade: 5, subject: 'العلوم', part: 'الجزء الثاني', driveFileId: '1k0cM20JLhuFEhqQQV4LUmh3C4J28ZjNp'),

  // الصف السادس
  AdenPrimaryBook(id: 'aden-g6-quran', grade: 6, subject: 'القرآن الكريم وعلومه', part: '', driveFileId: '11ZG3zXkolHH1b7lv1k2ACqKOSFIVUFXF'),
  AdenPrimaryBook(id: 'aden-g6-islamic', grade: 6, subject: 'التربية الإسلامية', part: '', driveFileId: '1AM4mF0AVlQVkGf-NlBTdGXnbT_24hb8x'),
  AdenPrimaryBook(id: 'aden-g6-arabic-1', grade: 6, subject: 'اللغة العربية', part: 'الجزء الأول', driveFileId: '1iwJUE9ib4UneyN2M2Nu4WKMqrs2yOLew'),
  AdenPrimaryBook(id: 'aden-g6-arabic-2', grade: 6, subject: 'اللغة العربية', part: 'الجزء الثاني', driveFileId: '1Jcz2N3hezZWWltx_0tibmEhocQBKNLOf'),
  AdenPrimaryBook(id: 'aden-g6-math-1', grade: 6, subject: 'الرياضيات', part: 'الجزء الأول', driveFileId: '1WnRWeB7QQV8mgLqQnqnjhazYVs93bAuu'),
  AdenPrimaryBook(id: 'aden-g6-math-2', grade: 6, subject: 'الرياضيات', part: 'الجزء الثاني', driveFileId: '1IfjaqHMfkwe5hWKhcgQbo89BWaa9U_cu'),
  AdenPrimaryBook(id: 'aden-g6-history', grade: 6, subject: 'التاريخ', part: '', driveFileId: '1x7iwx-kwJz9P6AF1sO40-2FrvHCx93X-'),
  AdenPrimaryBook(id: 'aden-g6-geography', grade: 6, subject: 'الجغرافيا', part: '', driveFileId: '1wt3lwL-Dr8SarOc7JAMnjLZORgFiftPB'),
  AdenPrimaryBook(id: 'aden-g6-national', grade: 6, subject: 'التربية الوطنية', part: '', driveFileId: '1U4c1VSroXspHEIZ_d5kw7CZqjTPehULk'),
  AdenPrimaryBook(id: 'aden-g6-science-1', grade: 6, subject: 'العلوم', part: 'الجزء الأول', driveFileId: '1deokbVDO4xW4pS-XGPlokALt14QFnGnW'),
  AdenPrimaryBook(id: 'aden-g6-science-2', grade: 6, subject: 'العلوم', part: 'الجزء الثاني', driveFileId: '1OHqSHGoWckkoNPTaQepYgoKacTKSJcbu'),
];
