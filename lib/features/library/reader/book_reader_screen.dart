import 'dart:io';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../models/verified_book.dart';

class BookReaderScreen extends StatefulWidget {
  const BookReaderScreen({required this.book, this.localPath, super.key});
  final VerifiedBook book;
  final String? localPath;

  @override
  State<BookReaderScreen> createState() => _BookReaderScreenState();
}

class _BookReaderScreenState extends State<BookReaderScreen> {
  final _pdf = PdfViewerController();
  final _tts = FlutterTts();
  int _page = 1, _pages = 0;
  double _speed = .45;
  bool _speaking = false, _paused = false;
  String _pageNote = '';
  String get _key => 'book_page_${widget.book.id}';
  String _noteKey(int page) => 'book_note_${widget.book.id}_$page';

  @override
  void initState() {
    super.initState();
    _configureTts();
    _restore();
  }

  Future<void> _configureTts() async {
    await _tts.setLanguage('ar');
    await _tts.setSpeechRate(_speed);
    await _tts.setCompletionHandler(() {
      if (mounted) setState(() { _speaking = false; _paused = false; });
    });
    await _tts.setCancelHandler(() {
      if (mounted) setState(() { _speaking = false; _paused = false; });
    });
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final n = prefs.getInt(_key) ?? 1;
    final note = prefs.getString(_noteKey(n)) ?? '';
    if (!mounted) return;
    setState(() { _page = n; _pageNote = note; });
    if (n > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pages >= n) _pdf.jumpToPage(n);
      });
    }
  }

  Future<void> _savePage(int n) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, n);
    final note = prefs.getString(_noteKey(n)) ?? '';
    if (mounted) setState(() { _page = n; _pageNote = note; });
  }

  Future<void> _editNote() async {
    final controller = TextEditingController(text: _pageNote);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('ملاحظة الصفحة $_page'),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 3,
          maxLines: 7,
          decoration: const InputDecoration(hintText: 'اكتب ملاحظتك لهذه الصفحة...', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('حفظ')),
        ],
      ),
    );
    if (value == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (value.isEmpty) {
      await prefs.remove(_noteKey(_page));
    } else {
      await prefs.setString(_noteKey(_page), value);
    }
    if (mounted) setState(() => _pageNote = value);
  }

  Future<void> _speak() async {
    final text = widget.book.narrationText?.trim() ?? '';
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا يوجد نص صوتي معتمد لهذا الكتاب بعد.')));
      return;
    }
    if (_speaking && !_paused) {
      await _tts.pause();
      if (mounted) setState(() => _paused = true);
      return;
    }
    if (_paused) {
      // Resume support varies by Android TTS engine; replaying is safer than claiming exact continuation.
      await _tts.stop();
    }
    await _tts.setSpeechRate(_speed);
    await _tts.speak(text);
    if (mounted) setState(() { _speaking = true; _paused = false; });
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final file = widget.localPath == null ? null : File(widget.localPath!);
    final local = file?.existsSync() == true;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: _pageNote.isEmpty ? 'إضافة ملاحظة' : 'تعديل الملاحظة',
            onPressed: _editNote,
            icon: Icon(_pageNote.isEmpty ? Icons.note_add_outlined : Icons.sticky_note_2),
          ),
        ],
      ),
      body: Column(children: [
        Expanded(
          child: local
              ? SfPdfViewer.file(file!, controller: _pdf, onPageChanged: (d) => _savePage(d.newPageNumber), onDocumentLoaded: (d) { setState(() => _pages = d.document.pages.count); _restore(); })
              : SfPdfViewer.network(widget.book.pdfUrl, controller: _pdf, onPageChanged: (d) => _savePage(d.newPageNumber), onDocumentLoaded: (d) { setState(() => _pages = d.document.pages.count); _restore(); }),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(children: [
              Row(children: [
                Text('صفحة $_page من ${_pages == 0 ? '—' : _pages}'),
                const Spacer(),
                IconButton(onPressed: _page > 1 ? _pdf.previousPage : null, icon: const Icon(Icons.chevron_right)),
                IconButton(onPressed: _page < _pages ? _pdf.nextPage : null, icon: const Icon(Icons.chevron_left)),
              ]),
              if (_pageNote.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondaryContainer, borderRadius: BorderRadius.circular(10)),
                  child: Text('ملاحظتك: $_pageNote', maxLines: 2, overflow: TextOverflow.ellipsis),
                ),
              Row(children: [
                IconButton(onPressed: _speak, icon: Icon(_speaking && !_paused ? Icons.pause_circle : Icons.play_circle, size: 32)),
                const Text('سرعة الصوت'),
                Expanded(child: Slider(value: _speed, min: .25, max: .75, divisions: 5, onChanged: (v) async { setState(() => _speed = v); await _tts.setSpeechRate(v); })),
                IconButton(onPressed: () async { await _tts.stop(); if (mounted) setState(() { _speaking = false; _paused = false; }); }, icon: const Icon(Icons.stop_circle_outlined)),
              ]),
              if ((widget.book.narrationText ?? '').isEmpty)
                const Text('تتوفر القراءة الصوتية عند إرفاق نص مطابق ومعتمد للكتاب.', style: TextStyle(fontSize: 11)),
            ]),
          ),
        ),
      ]),
    );
  }
}
