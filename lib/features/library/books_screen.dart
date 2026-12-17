import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/grade.dart';
import 'models/book_download_option.dart';
import 'models/school_subject.dart';
import 'models/verified_book.dart';
import 'reader/book_reader_screen.dart';
import 'services/book_download_service.dart';
import 'widgets/download_quality_picker.dart';

/// لا تضاف أي مادة هنا قبل اعتماد بيانات الطبعة والمصدر وملف PDF.
const approvedBooks = <VerifiedBook>[];

class BooksScreen extends StatefulWidget {
  const BooksScreen({required this.grade, required this.subject, super.key});
  final Grade grade;
  final SchoolSubject subject;

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final _downloader = BookDownloadService();
  final Set<String> _favorites = {};
  final Map<String, String> _local = {};
  final Set<String> _downloading = {};
  bool _loading = true;

  List<VerifiedBook> get _books => approvedBooks
      .where((book) => book.isVerified &&
          book.gradeNumber == widget.grade.number &&
          (widget.grade.number == 12
              ? (book.track == null || book.track == widget.grade.track)
              : book.track == null) &&
          book.subjectId == widget.subject.id)
      .toList();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _favorites.addAll(prefs.getStringList('favorite_books') ?? []);
      for (final book in approvedBooks) {
        final path = prefs.getString('download_${book.id}');
        if (path != null) _local[book.id] = path;
      }
      _loading = false;
    });
  }

  Future<void> _favorite(VerifiedBook book) async {
    setState(() {
      if (!_favorites.add(book.id)) _favorites.remove(book.id);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorite_books', _favorites.toList());
  }

  Future<void> _download(VerifiedBook book) async {
    if (_downloading.contains(book.id)) return;
    final options = book.availableDownloadOptions;
    if (book.downloadOptions.isNotEmpty && options.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('خيارات الجودة لهذا الكتاب غير صالحة. يرجى مراجعة بياناته.')),
      );
      return;
    }

    BookDownloadOption? selected;
    if (options.isNotEmpty) {
      selected = await showDownloadQualityPicker(context, options: options);
      if (selected == null || !mounted) return;
    }

    setState(() => _downloading.add(book.id));
    try {
      final file = await _downloader.download(book, option: selected);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('download_${book.id}', file.path);
      if (!mounted) return;
      setState(() => _local[book.id] = file.path);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(selected == null
            ? 'تم تنزيل الكتاب والتحقق من ملف PDF.'
            : 'تم تنزيل نسخة الجودة ${selected.qualityLabel} (${selected.formattedSize}).')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر التنزيل: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _downloading.remove(book.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final books = _books;
    return Scaffold(
      appBar: AppBar(title: Text(widget.subject.name), centerTitle: true),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      colors.primary, colors.primary.withValues(alpha: .82)
                    ]),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(children: [
                    const Icon(Icons.menu_book, size: 38, color: Colors.white),
                    const SizedBox(width: 14),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.subject.name,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: Colors.white, fontWeight: FontWeight.bold)),
                        Text(widget.grade.displayName,
                            style: const TextStyle(color: Colors.white)),
                      ],
                    )),
                  ]),
                ),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: Text('كتب المادة',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold))),
                  Text('${books.length} كتاب'),
                ]),
                const SizedBox(height: 12),
                if (books.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withValues(alpha: .55),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(children: [
                      Icon(Icons.menu_book_outlined, size: 42,
                          color: colors.onSurfaceVariant),
                      const SizedBox(height: 10),
                      const Text('لا توجد كتب معتمدة لهذه المادة حالياً',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(
                        'ستظهر الكتب بعد التحقق من الطبعة والمصدر وملف PDF وحقوق استخدامه.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
                      ),
                    ]),
                  )
                else
                  for (final book in books)
                    Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(children: [
                          Row(children: [
                            Icon(Icons.picture_as_pdf, color: colors.primary, size: 38),
                            const SizedBox(width: 12),
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(book.title,
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text('طبعة ${book.editionYear} • ${book.formattedSize}'),
                                if (book.gradeNumber == 12)
                                  Text(book.gradeDisplayName,
                                      style: const TextStyle(fontSize: 11)),
                                Text('المنهج: ${book.curriculumRegion}',
                                    style: const TextStyle(fontSize: 11)),
                                Text('المصدر: ${book.sourceName}',
                                    style: const TextStyle(fontSize: 11)),
                              ],
                            )),
                            IconButton(
                              onPressed: () => _favorite(book),
                              icon: Icon(_favorites.contains(book.id)
                                  ? Icons.favorite : Icons.favorite_border),
                            ),
                          ]),
                          const SizedBox(height: 12),
                          Row(children: [
                            Expanded(child: FilledButton.icon(
                              onPressed: () => Navigator.push(context,
                                  MaterialPageRoute<void>(builder: (_) =>
                                      BookReaderScreen(book: book, localPath: _local[book.id]))),
                              icon: const Icon(Icons.menu_book),
                              label: const Text('قراءة الكتاب'),
                            )),
                            const SizedBox(width: 8),
                            Expanded(child: OutlinedButton.icon(
                              onPressed: _local.containsKey(book.id) ||
                                      _downloading.contains(book.id)
                                  ? null : () => _download(book),
                              icon: Icon(_downloading.contains(book.id)
                                  ? Icons.hourglass_top
                                  : _local.containsKey(book.id)
                                      ? Icons.download_done : Icons.download),
                              label: Text(_downloading.contains(book.id)
                                  ? 'جارٍ التحميل'
                                  : _local.containsKey(book.id)
                                      ? 'تم التحميل' : 'تحميل الكتاب'),
                            )),
                          ]),
                        ]),
                      ),
                    ),
              ],
            ),
    );
  }
}
