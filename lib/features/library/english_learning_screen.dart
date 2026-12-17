import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/verified_book.dart';

class EnglishLearningScreen extends StatefulWidget {
  const EnglishLearningScreen({required this.book, super.key});
  final VerifiedBook book;

  @override
  State<EnglishLearningScreen> createState() => _EnglishLearningScreenState();
}

class _EnglishLearningScreenState extends State<EnglishLearningScreen> {
  final _tts = FlutterTts();
  bool _showArabic = true;
  bool _showEnglish = true;
  bool _quizMode = false;
  int _cardIndex = 0;
  bool _revealMeaning = false;
  Set<String> _savedWords = {};

  String get _savedKey => 'saved_english_words_${widget.book.id}';

  @override
  void initState() {
    super.initState();
    _loadSaved();
    _tts.setLanguage('en-US');
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => _savedWords = (prefs.getStringList(_savedKey) ?? []).toSet());
  }

  Future<void> _toggleSaved(EnglishVocabularyItem item) async {
    final next = {..._savedWords};
    if (!next.add(item.word)) next.remove(item.word);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_savedKey, next.toList());
    if (mounted) setState(() => _savedWords = next);
  }

  Future<void> _pronounce(String word) async {
    await _tts.stop();
    await _tts.speak(word);
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    if (!book.hasApprovedTranslation) {
      return Scaffold(
        appBar: AppBar(title: const Text('تعلم الإنجليزية')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'لم تُضف ترجمة معتمدة لهذا الكتاب بعد. ستظهر الترجمة بعد مراجعة النص الإنجليزي ومعناه العربي واعتمادهما.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final words = book.vocabulary;
    final current = words.isEmpty ? null : words[_cardIndex % words.length];
    return Scaffold(
      appBar: AppBar(title: const Text('الترجمة والتعلم')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(book.title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('النص والترجمة العربية المعتمدان'),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  const Expanded(child: Text('English', style: TextStyle(fontWeight: FontWeight.bold))),
                  TextButton(onPressed: () => setState(() => _showEnglish = !_showEnglish), child: Text(_showEnglish ? 'إخفاء' : 'إظهار')),
                ]),
                if (_showEnglish) SelectableText(book.englishText!, textDirection: TextDirection.ltr, textAlign: TextAlign.left, style: const TextStyle(fontSize: 17, height: 1.8)),
                const Divider(height: 28),
                Row(children: [
                  const Expanded(child: Text('الترجمة العربية', style: TextStyle(fontWeight: FontWeight.bold))),
                  TextButton(onPressed: () => setState(() => _showArabic = !_showArabic), child: Text(_showArabic ? 'إخفاء' : 'إظهار')),
                ]),
                if (_showArabic) SelectableText(book.arabicTranslation!, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 17, height: 1.9)),
              ]),
            ),
          ),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: Text('المفردات المهمة', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
            Text('${_savedWords.length} محفوظة'),
          ]),
          if (words.isEmpty)
            const Padding(padding: EdgeInsets.all(12), child: Text('لم تُرفق قائمة مفردات لهذا النص بعد.'))
          else
            for (final item in words)
              Card(
                child: ListTile(
                  title: Text(item.word, textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.meaning),
                    if ((item.pronunciation ?? '').isNotEmpty) Text('النطق: ${item.pronunciation}'),
                    if ((item.example ?? '').isNotEmpty) Text('مثال: ${item.example}', textDirection: TextDirection.ltr),
                  ]),
                  leading: IconButton(onPressed: () => _pronounce(item.word), icon: const Icon(Icons.volume_up)),
                  trailing: IconButton(
                    onPressed: () => _toggleSaved(item),
                    icon: Icon(_savedWords.contains(item.word) ? Icons.bookmark : Icons.bookmark_border),
                  ),
                ),
              ),
          if (words.isNotEmpty) ...[
            const Divider(height: 28),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('وضع اختبار الحفظ'),
              subtitle: const Text('اعرض الكلمة وحاول تذكر معناها قبل كشف الإجابة.'),
              value: _quizMode,
              onChanged: (v) => setState(() { _quizMode = v; _revealMeaning = false; }),
            ),
            if (_quizMode && current != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(children: [
                    Text('بطاقة ${_cardIndex + 1} من ${words.length}', style: Theme.of(context).textTheme.labelMedium),
                    const SizedBox(height: 12),
                    Text(current.word, textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    if (_revealMeaning)
                      Text(current.meaning, style: Theme.of(context).textTheme.titleLarge)
                    else
                      OutlinedButton(onPressed: () => setState(() => _revealMeaning = true), child: const Text('اكشف المعنى')),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(child: OutlinedButton(onPressed: () => setState(() { _cardIndex = (_cardIndex - 1 + words.length) % words.length; _revealMeaning = false; }), child: const Text('السابق'))),
                      const SizedBox(width: 8),
                      Expanded(child: FilledButton(onPressed: () => setState(() { _cardIndex = (_cardIndex + 1) % words.length; _revealMeaning = false; }), child: const Text('التالي'))),
                    ]),
                  ]),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
