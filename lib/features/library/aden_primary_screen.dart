import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/aden_primary_books.dart';

class AdenPrimaryHomeScreen extends StatelessWidget {
  const AdenPrimaryHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('منهج عدن - المرحلة الابتدائية')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'اختر الصف الدراسي',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'كتب منهج عدن من الصف الأول إلى السادس. لا يتم تنزيل أي كتاب إلا عند طلبك.',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          for (var grade = 1; grade <= 6; grade++)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  child: Text('$grade',
                      style: TextStyle(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.bold,
                      )),
                ),
                title: Text('الصف $grade',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                  '${adenPrimaryBooks.where((book) => book.grade == grade).length} كتاب متاح من المصدر',
                ),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AdenPrimaryBooksScreen(grade: grade),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 10),
          Text(
            'المصدر: موقع الأمجاد التعليمي وروابط Google Drive الأصلية. هذه روابط خارجية وليست اعتماداً رسمياً من وزارة التربية.',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
              height: 1.5,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => launchUrl(
                Uri.parse('https://www.al-amgaad.com/2022/08/eden-books-yemen.html'),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: const Text('فتح صفحة المصدر الأصلية'),
            ),
          ),
        ],
      ),
    );
  }
}

class AdenPrimaryBooksScreen extends StatefulWidget {
  const AdenPrimaryBooksScreen({required this.grade, super.key});

  final int grade;

  @override
  State<AdenPrimaryBooksScreen> createState() => _AdenPrimaryBooksScreenState();
}

class _AdenPrimaryBooksScreenState extends State<AdenPrimaryBooksScreen> {
  final Map<String, String> _localPaths = {};
  final Set<String> _downloading = {};
  bool _loading = true;

  List<AdenPrimaryBook> get _books =>
      adenPrimaryBooks.where((book) => book.grade == widget.grade).toList();

  @override
  void initState() {
    super.initState();
    _restoreDownloads();
  }

  Future<void> _restoreDownloads() async {
    final prefs = await SharedPreferences.getInstance();
    final paths = <String, String>{};
    for (final book in _books) {
      final path = prefs.getString('download_${book.id}');
      if (path != null && await File(path).exists()) {
        paths[book.id] = path;
      }
    }
    if (!mounted) return;
    setState(() {
      _localPaths.addAll(paths);
      _loading = false;
    });
  }

  Future<File> _downloadBook(AdenPrimaryBook book) async {
    final uri = Uri.parse(book.pdfUrl);
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw HttpException('استجاب Google Drive بالرمز ${response.statusCode}.');
    }
    final bytes = response.bodyBytes;
    if (bytes.length < 5 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
      throw const FormatException(
        'المصدر لم يُرجع ملف PDF مباشراً. افتح رابط المصدر وجرب التنزيل من Google Drive.',
      );
    }

    final appDirectory = await getApplicationDocumentsDirectory();
    final folder = Directory('${appDirectory.path}/books');
    await folder.create(recursive: true);
    final file = File('${folder.path}/${book.id}.pdf');
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  Future<void> _download(AdenPrimaryBook book) async {
    if (_downloading.contains(book.id) || _localPaths.containsKey(book.id)) {
      return;
    }
    setState(() => _downloading.add(book.id));
    try {
      final file = await _downloadBook(book);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('download_${book.id}', file.path);
      if (!mounted) return;
      setState(() => _localPaths[book.id] = file.path);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم تنزيل الكتاب وحفظه على الجهاز.')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر تنزيل الكتاب: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _downloading.remove(book.id));
    }
  }

  void _read(AdenPrimaryBook book) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdenBookReaderScreen(
          book: book,
          localPath: _localPaths[book.id],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final grouped = <String, List<AdenPrimaryBook>>{};
    for (final book in _books) {
      grouped.putIfAbsent(book.subject, () => []).add(book);
    }

    return Scaffold(
      appBar: AppBar(title: Text('كتب الصف ${widget.grade} - منهج عدن')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(14),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'اختر الكتاب للقراءة عبر الإنترنت أو نزّله لحفظه وفتحه دون اتصال.',
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                for (final entry in grouped.entries) ...[
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(4, 12, 4, 6),
                    child: Text(
                      entry.key,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  for (final book in entry.value)
                    Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.picture_as_pdf,
                                    color: colors.primary, size: 28),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    book.part.isEmpty ? book.subject : book.part,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (_localPaths.containsKey(book.id))
                                  const Icon(Icons.download_done,
                                      color: Colors.green),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: () => _read(book),
                                    icon: const Icon(Icons.menu_book, size: 18),
                                    label: const Text('قراءة'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _localPaths.containsKey(book.id) ||
                                            _downloading.contains(book.id)
                                        ? null
                                        : () => _download(book),
                                    icon: Icon(
                                      _downloading.contains(book.id)
                                          ? Icons.hourglass_top
                                          : _localPaths.containsKey(book.id)
                                              ? Icons.download_done
                                              : Icons.download,
                                      size: 18,
                                    ),
                                    label: Text(
                                      _downloading.contains(book.id)
                                          ? 'جارٍ التنزيل'
                                          : _localPaths.containsKey(book.id)
                                              ? 'تم التنزيل'
                                              : 'تنزيل',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: TextButton.icon(
                                onPressed: () => launchUrl(
                                  Uri.parse(book.sourceUrl),
                                  mode: LaunchMode.externalApplication,
                                ),
                                icon: const Icon(Icons.open_in_new, size: 14),
                                label: const Text('فتح المصدر الأصلي'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
                const SizedBox(height: 10),
                Text(
                  'ملاحظة: قد تتعطل بعض روابط Google Drive أو تتطلب إذناً من مالك الملف. لم تُرفع الكتب إلى مستودع التطبيق.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
    );
  }
}

class AdenBookReaderScreen extends StatelessWidget {
  const AdenBookReaderScreen({
    required this.book,
    this.localPath,
    super.key,
  });

  final AdenPrimaryBook book;
  final String? localPath;

  @override
  Widget build(BuildContext context) {
    final file = localPath == null ? null : File(localPath!);
    final isLocal = file?.existsSync() == true;
    return Scaffold(
      appBar: AppBar(
        title: Text(book.title,
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: isLocal
          ? SfPdfViewer.file(file!)
          : SfPdfViewer.network(book.pdfUrl),
    );
  }
}
