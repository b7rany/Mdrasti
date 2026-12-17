import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'books_screen.dart';
import 'models/verified_book.dart';
import 'reader/book_reader_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  Set<String> _ids = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _ids = (prefs.getStringList('favorite_books') ?? []).toSet();
      _loading = false;
    });
  }

  Future<void> _remove(VerifiedBook book) async {
    final next = {..._ids}..remove(book.id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favorite_books', next.toList());
    if (mounted) setState(() => _ids = next);
  }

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
    final books = approvedBooks
        .where((book) => book.isVerified && _ids.contains(book.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('كتبي المفضلة')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : books.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.favorite_border, size: 48),
                        SizedBox(height: 12),
                        Text('لا توجد كتب مفضلة حالياً',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(height: 6),
                        Text('أضف الكتب المعتمدة إلى المفضلة لتصل إليها بسرعة.',
                            textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.picture_as_pdf),
                        title: Text(book.title),
                        subtitle: Text(
                            'الصف ${book.gradeNumber} • ${book.editionYear}'),
                        onTap: () => _open(book),
                        trailing: IconButton(
                          tooltip: 'إزالة من المفضلة',
                          onPressed: () => _remove(book),
                          icon: const Icon(Icons.favorite, color: Colors.red),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
