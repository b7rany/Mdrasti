import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../models/book_download_option.dart';
import '../models/verified_book.dart';

class BookDownloadService {
  Future<File> download(VerifiedBook book, {BookDownloadOption? option}) async {
    if (!book.isVerified) throw StateError('الكتاب غير معتمد.');
    if (option != null && !book.downloadOptions.contains(option)) {
      throw ArgumentError('جودة التنزيل لا تخص هذا الكتاب.');
    }
    if (book.downloadOptions.isNotEmpty &&
        book.availableDownloadOptions.isEmpty) {
      throw StateError('خيارات جودة التنزيل غير صالحة.');
    }
    if (option != null && !option.isValid) {
      throw const FormatException('رابط أو حجم نسخة التنزيل غير صالح.');
    }

    final url = option?.downloadUrl ?? book.pdfUrl;
    final expectedSize = option?.fileSizeBytes ?? book.fileSizeBytes;
    final uri = Uri.parse(url);
    if (uri.scheme.toLowerCase() != 'https' || uri.host.isEmpty) {
      throw const FormatException('يجب أن يكون الرابط آمناً HTTPS.');
    }

    final response = await http.get(uri);
    if (response.statusCode != 200 ||
        response.bodyBytes.length != expectedSize) {
      throw const FormatException(
        'تعذر التنزيل أو أن حجم الملف لا يطابق الحجم المسجل.',
      );
    }
    final bytes = response.bodyBytes;
    if (bytes.length < 5 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
      throw const FormatException('الملف المستلم ليس ملف PDF صالحاً.');
    }

    final directory = await getApplicationDocumentsDirectory();
    final folder = Directory('${directory.path}/books');
    await folder.create(recursive: true);
    final safeId = book.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final qualitySuffix = option == null ? '' : '_${option.quality.name}';
    final file = File('${folder.path}/${safeId}$qualitySuffix.pdf');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}
