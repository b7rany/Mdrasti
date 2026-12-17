enum BookFileQuality { economy, standard, high, original }

class BookDownloadOption {
  const BookDownloadOption({
    required this.quality,
    required this.downloadUrl,
    required this.fileSizeBytes,
  });

  final BookFileQuality quality;
  final String downloadUrl;
  final int fileSizeBytes;

  bool get isValid {
    final uri = Uri.tryParse(downloadUrl);
    return uri != null && uri.isAbsolute &&
        uri.scheme.toLowerCase() == 'https' &&
        uri.host.isNotEmpty && fileSizeBytes > 0;
  }

  String get qualityLabel => switch (quality) {
    BookFileQuality.economy => 'اقتصادية',
    BookFileQuality.standard => 'متوسطة',
    BookFileQuality.high => 'عالية',
    BookFileQuality.original => 'الأصلية',
  };

  String get formattedSize {
    if (fileSizeBytes < 1024 * 1024) {
      final kb = fileSizeBytes / 1024;
      return '${kb.toStringAsFixed(kb >= 100 ? 0 : 1)} كيلوبايت';
    }
    final mb = fileSizeBytes / (1024 * 1024);
    return '${mb.toStringAsFixed(mb >= 100 ? 0 : 1)} ميجابايت';
  }
}
