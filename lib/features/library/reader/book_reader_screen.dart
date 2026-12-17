import 'dart:io';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../models/verified_book.dart';
import '../english_learning_screen.dart';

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
  int _page = 1, _pages = 0, _spokenOffset = 0, _speechBaseOffset = 0;
  double _speed = .45;
  bool _speaking = false, _paused = false, _loadingVoices = false;
  String _pageNote = '';
  String? _selectedVoiceName;
  String? _selectedVoiceLocale;

  String get _key => 'book_page_${widget.book.id}';
  String _noteKey(int page) => 'book_note_${widget.book.id}_$page';
  String get _voiceNameKey => 'arabic_tts_voice_name';
  String get _voiceLocaleKey => 'arabic_tts_voice_locale';

  @override
  void initState() {
    super.initState();
    _configureTts();
    _restore();
    _loadVoicePreference();
  }

  Future<void> _configureTts() async {
    await _tts.setLanguage('ar');
    await _tts.setSpeechRate(_speed);
    // These callbacks return void in flutter_tts; they must not be awaited.
    _tts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          _speaking = false;
          _paused = false;
          _spokenOffset = 0;
        });
      }
    });
    _tts.setCancelHandler(() {
      if (mounted) {
        setState(() {
          _speaking = false;
          _paused = false;
        });
      }
    });
    _tts.setProgressHandler((String text, int start, int end, String word) {
      if (mounted && _speechBaseOffset + end > _spokenOffset) setState(() => _spokenOffset = _speechBaseOffset + end);
    });
  }

  Future<void> _loadVoicePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_voiceNameKey);
    final locale = prefs.getString(_voiceLocaleKey);
    if (!mounted) return;
    setState(() {
      _selectedVoiceName = name;
      _selectedVoiceLocale = locale;
    });
    if (name != null && locale != null) {
      await _tts.setVoice({'name': name, 'locale': locale});
    }
  }

  Future<void> _chooseArabicVoice() async {
    setState(() => _loadingVoices = true);
    try {
      final rawVoices = await _tts.getVoices;
      final voices = <Map<String, String>>[];
      if (rawVoices is List) {
        for (final raw in rawVoices) {
          if (raw is Map) {
            final map = Map<String, dynamic>.from(raw);
            final name = map['name']?.toString() ?? '';
            final locale = map['locale']?.toString() ?? '';
            if (name.isNotEmpty && locale.toLowerCase().startsWith('ar')) {
              voices.add({'name': name, 'locale': locale});
            }
          }
        }
      }
      if (!mounted) return;
      setState(() {
        _loadingVoices = false;
      });
      if (voices.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لا توجد أصوات عربية مثبتة على الجهاز. يمكنك إضافة صوت عربي من إعدادات تحويل النص إلى كلام في الهاتف.')),
        );
        return;
      }
      final selected = await showModalBottomSheet<Map<String, String>>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(title: Text('اختر الصوت العربي', style: TextStyle(fontWeight: FontWeight.bold))),
              for (final voice in voices)
                ListTile(
                  title: Text(voice['name']!),
                  subtitle: Text(voice['locale']!),
                  trailing: voice['name'] == _selectedVoiceName && voice['locale'] == _selectedVoiceLocale
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : null,
                  onTap: () => Navigator.pop(sheetContext, voice),
                ),
            ],
          ),
        ),
      );
      if (selected == null) return;
      await _tts.setVoice(selected);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_voiceNameKey, selected['name']!);
      await prefs.setString(_voiceLocaleKey, selected['locale']!);
      if (mounted) {
        setState(() {
          _selectedVoiceName = selected['name'];
          _selectedVoiceLocale = selected['locale'];
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loadingVoices = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر تحميل الأصوات المتاحة على هذا الجهاز.')),
        );
      }
    }
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final n = prefs.getInt(_key) ?? 1;
    final note = prefs.getString(_noteKey(n)) ?? '';
    if (!mounted) return;
    setState(() { _page = n; _pageNote = note; });
    if (n > 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pages >= n) {
          _pdf.jumpToPage(n);
        }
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
    final value = await showDialog<String>(context: context, builder: (context) => AlertDialog(
      title: Text('ملاحظة الصفحة $_page'),
      content: TextField(controller: controller, autofocus: true, minLines: 3, maxLines: 7, decoration: const InputDecoration(hintText: 'اكتب ملاحظتك لهذه الصفحة...', border: OutlineInputBorder())),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        FilledButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('حفظ')),
      ],
    ));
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
      if (mounted) setState(() { _paused = true; _speaking = false; });
      return;
    }
    final offset = _paused ? _spokenOffset.clamp(0, text.length).toInt() : 0;
    _speechBaseOffset = offset;
    final remaining = text.substring(offset);
    if (remaining.isEmpty) {
      _spokenOffset = 0;
      return;
    }
    await _tts.setSpeechRate(_speed);
    if (mounted) setState(() { _speaking = true; _paused = false; });
    await _tts.speak(remaining);
  }

  Future<void> _stopSpeech() async {
    await _tts.stop();
    if (mounted) {
      setState(() {
        _speaking = false;
        _paused = false;
        _spokenOffset = 0;
      });
    }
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
          if (widget.book.hasApprovedTranslation)
            IconButton(
              tooltip: 'الترجمة والتعلم',
              icon: const Icon(Icons.translate),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => EnglishLearningScreen(book: widget.book))),
            ),
          IconButton(tooltip: _pageNote.isEmpty ? 'إضافة ملاحظة' : 'تعديل الملاحظة', onPressed: _editNote, icon: Icon(_pageNote.isEmpty ? Icons.note_add_outlined : Icons.sticky_note_2)),
        ],
      ),
      body: Column(children: [
        Expanded(child: local
          ? SfPdfViewer.file(file!, controller: _pdf, onPageChanged: (d) => _savePage(d.newPageNumber), onDocumentLoaded: (d) { setState(() => _pages = d.document.pages.count); _restore(); })
          : SfPdfViewer.network(widget.book.pdfUrl, controller: _pdf, onPageChanged: (d) => _savePage(d.newPageNumber), onDocumentLoaded: (d) { setState(() => _pages = d.document.pages.count); _restore(); })),
        SafeArea(top: false, child: Padding(padding: const EdgeInsets.all(10), child: Column(children: [
          Row(children: [
            Text('صفحة $_page من ${_pages == 0 ? '—' : _pages}'),
            const Spacer(),
            IconButton(onPressed: _page > 1 ? _pdf.previousPage : null, icon: const Icon(Icons.chevron_right)),
            IconButton(onPressed: _page < _pages ? _pdf.nextPage : null, icon: const Icon(Icons.chevron_left)),
          ]),
          if (_pageNote.isNotEmpty) Container(width: double.infinity, margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.all(9), decoration: BoxDecoration(color: Theme.of(context).colorScheme.secondaryContainer, borderRadius: BorderRadius.circular(10)), child: Text('ملاحظتك: $_pageNote', maxLines: 2, overflow: TextOverflow.ellipsis)),
          Row(children: [
            IconButton(onPressed: _speak, tooltip: _speaking ? 'إيقاف مؤقت' : (_paused ? 'استكمال القراءة' : 'قراءة صوتية'), icon: Icon(_speaking ? Icons.pause_circle : Icons.play_circle, size: 32)),
            const Text('السرعة'),
            Expanded(child: Slider(value: _speed, min: .25, max: .75, divisions: 5, onChanged: (v) async { setState(() => _speed = v); await _tts.setSpeechRate(v); })),
            IconButton(onPressed: _stopSpeech, tooltip: 'إيقاف', icon: const Icon(Icons.stop_circle_outlined)),
          ]),
          Row(children: [
            const Icon(Icons.record_voice_over_outlined, size: 18),
            const SizedBox(width: 6),
            Expanded(child: Text(_selectedVoiceName ?? 'الصوت العربي الافتراضي', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12))),
            TextButton.icon(
              onPressed: _loadingVoices ? null : _chooseArabicVoice,
              icon: const Icon(Icons.tune, size: 17),
              label: Text(_loadingVoices ? 'جارٍ التحميل' : 'اختيار الصوت'),
            ),
          ]),
          if ((widget.book.narrationText ?? '').isEmpty) const Text('تتوفر القراءة الصوتية عند إرفاق نص مطابق ومعتمد للكتاب.', style: TextStyle(fontSize: 11)),
        ]))),
      ]),
    );
  }
}
