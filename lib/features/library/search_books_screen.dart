import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'books_screen.dart';
import 'models/verified_book.dart';
import 'reader/book_reader_screen.dart';

class SearchBooksScreen extends StatefulWidget {
  const SearchBooksScreen({super.key});
  @override
  State<SearchBooksScreen> createState() => _SearchBooksScreenState();
}

class _SearchBooksScreenState extends State<SearchBooksScreen> {
  final _controller = TextEditingController();
  String _query = '';
  int? _grade;
  String _subject = 'الكل';
  String _track = 'الكل';

  List<VerifiedBook> get _results => approvedBooks.where((book) {
    if (!book.isVerified) {
      return false;
    }
    if (_grade != null && book.gradeNumber != _grade) {
      return false;
    }
    if (_grade == 12 && _track != 'الكل' &&
        book.track != null && book.track != _track) {
      return false;
    }
    if (_subject != 'الكل' && book.subjectId != _subject) {
      return false;
    }
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) {
      return true;
    }
    return book.title.toLowerCase().contains(q) ||
        book.sourceName.toLowerCase().contains(q) ||
        book.subjectId.toLowerCase().contains(q) ||
        (book.track?.contains(q) ?? false) ||
        book.gradeNumber.toString() == q ||
        (book.gradeNumber == 12 && 'الثالث الثانوي'.contains(q));
  }).toList();

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  Future<void> _open(VerifiedBook book) async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('download_${book.id}');
    if (!mounted) return;
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => BookReaderScreen(book: book, localPath: path),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final subjects = approvedBooks.where((b) => b.isVerified &&
        (_grade == null || b.gradeNumber == _grade) &&
        (_grade != 12 || _track == 'الكل' || b.track == null || b.track == _track))
        .map((b) => b.subjectId).toSet().toList()..sort();
    return Scaffold(
      appBar: AppBar(title: const Text('البحث في الكتب')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        TextField(
          controller: _controller,
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: 'اسم الكتاب أو المادة أو المصدر...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty ? null : IconButton(onPressed: () { _controller.clear(); setState(() => _query = ''); }, icon: const Icon(Icons.close)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: DropdownButtonFormField<int?>(
            initialValue: _grade,
            decoration: const InputDecoration(labelText: 'الصف', border: OutlineInputBorder()),
            items: [
              const DropdownMenuItem<int?>(value: null, child: Text('كل الصفوف')),
              for (var n = 1; n <= 12; n++) DropdownMenuItem<int?>(value: n, child: Text(n == 12 ? 'الثالث الثانوي' : 'الصف $n')),
            ],
            onChanged: (v) => setState(() { _grade = v; _track = 'الكل'; _subject = 'الكل'; }),
          )),
          const SizedBox(width: 10),
          Expanded(child: DropdownButtonFormField<String>(
            initialValue: _subject,
            decoration: const InputDecoration(labelText: 'المادة', border: OutlineInputBorder()),
            items: [
              const DropdownMenuItem(value: 'الكل', child: Text('كل المواد')),
              for (final s in subjects) DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis)),
            ],
            onChanged: (v) => setState(() => _subject = v ?? 'الكل'),
          )),
        ]),
        if (_grade == 12) ...[
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _track,
            decoration: const InputDecoration(labelText: 'القسم', border: OutlineInputBorder()),
            items: const [
              DropdownMenuItem(value: 'الكل', child: Text('القسمان معاً')),
              DropdownMenuItem(value: 'علمي', child: Text('القسم العلمي')),
              DropdownMenuItem(value: 'أدبي', child: Text('القسم الأدبي')),
            ],
            onChanged: (v) => setState(() { _track = v ?? 'الكل'; _subject = 'الكل'; }),
          ),
        ],
        const SizedBox(height: 18),
        Text('النتائج المعتمدة: ${results.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (results.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 36),
            child: Column(children: [
              Icon(Icons.menu_book_outlined, size: 46),
              SizedBox(height: 10),
              Text('لا توجد نتائج مطابقة', style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 5),
              Text('لن تظهر هنا إلا الكتب التي اجتازت التحقق والاعتماد.', textAlign: TextAlign.center),
            ]),
          )
        else
          for (final book in results)
            Card(child: ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: Text(book.title),
              subtitle: Text('${book.gradeDisplayName} • ${book.subjectId} • ${book.editionYear}'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => _open(book),
            )),
      ]),
    );
  }
}
