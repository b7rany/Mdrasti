import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/verified_book.dart';

class BookDownloadService {
 Future<File> download(VerifiedBook book) async {
  if(!book.isVerified) throw StateError('الكتاب غير معتمد.');
  final uri=Uri.parse(book.pdfUrl);
  if(uri.scheme!='https') throw const FormatException('يجب أن يكون الرابط آمناً HTTPS.');
  final response=await http.get(uri);
  if(response.statusCode!=200 || response.bodyBytes.length!=book.fileSizeBytes) throw const FormatException('تعذر التنزيل أو أن حجم الملف لا يطابق بيانات الكتاب.');
  final bytes=response.bodyBytes;
  if(bytes.length<5 || String.fromCharCodes(bytes.take(5))!='%PDF-') throw const FormatException('الملف المستلم ليس PDF صالحاً.');
  final dir=await getApplicationDocumentsDirectory();
  final folder=Directory('${dir.path}/books'); await folder.create(recursive:true);
  final id=book.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'),'_');
  final file=File('${folder.path}/$id.pdf'); await file.writeAsBytes(bytes,flush:true); return file;
 }
}
