import 'package:material_ui/material_ui.dart';

import '../../data/grade.dart';
import 'books_screen.dart';
import 'models/school_subject.dart';

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({required this.grade, super.key});

  final Grade grade;

  static const _primary = <SchoolSubject>[
    SchoolSubject(id: 'quran', name: 'القرآن الكريم'),
    SchoolSubject(id: 'islamic', name: 'التربية الإسلامية'),
    SchoolSubject(id: 'arabic', name: 'اللغة العربية'),
    SchoolSubject(id: 'english', name: 'اللغة الإنجليزية'),
    SchoolSubject(id: 'math', name: 'الرياضيات'),
    SchoolSubject(id: 'science', name: 'العلوم'),
    SchoolSubject(id: 'social', name: 'الاجتماعيات'),
  ];

  static const _middle = <SchoolSubject>[
    ..._primary,
    SchoolSubject(id: 'computer', name: 'الحاسوب'),
  ];

  static const _secondary = <SchoolSubject>[
    SchoolSubject(id: 'quran', name: 'القرآن الكريم'),
    SchoolSubject(id: 'islamic', name: 'التربية الإسلامية'),
    SchoolSubject(id: 'arabic', name: 'اللغة العربية'),
    SchoolSubject(id: 'english', name: 'اللغة الإنجليزية'),
    SchoolSubject(id: 'math', name: 'الرياضيات'),
    SchoolSubject(id: 'physics', name: 'الفيزياء'),
    SchoolSubject(id: 'chemistry', name: 'الكيمياء'),
    SchoolSubject(id: 'biology', name: 'الأحياء'),
  ];

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  List<SchoolSubject> get _subjects {
    final grade = widget.grade;
    List<SchoolSubject> all;
    if (grade.number <= 6) {
      all = SubjectsScreen._primary;
    } else if (grade.number <= 9) {
      all = SubjectsScreen._middle;
    } else if (grade.number == 12 && grade.track == 'أدبي') {
      all = SubjectsScreen._secondary
          .where((s) => !{'physics', 'chemistry', 'biology'}.contains(s.id))
          .toList();
    } else if (grade.number == 12 && grade.track == 'علمي') {
      all = [
        ...SubjectsScreen._secondary,
        const SchoolSubject(id: 'computer', name: 'الحاسوب'),
      ];
    } else {
      all = SubjectsScreen._secondary;
    }
    if (_query.trim().isEmpty) return all;
    return all
        .where((subject) => subject.name.contains(_query.trim()))
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  IconData _subjectIcon(String id) {
    switch (id) {
      case 'quran':
      case 'islamic':
        return Icons.menu_book_rounded;
      case 'arabic':
        return Icons.translate_rounded;
      case 'english':
        return Icons.language_rounded;
      case 'math':
        return Icons.calculate_rounded;
      case 'science':
      case 'biology':
        return Icons.biotech_rounded;
      case 'physics':
        return Icons.science_rounded;
      case 'chemistry':
        return Icons.science_outlined;
      case 'computer':
        return Icons.computer_rounded;
      case 'social':
        return Icons.public_rounded;
      default:
        return Icons.auto_stories_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final subjects = _subjects;
    return Scaffold(
      appBar: AppBar(title: Text(widget.grade.displayName)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('المواد الدراسية',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        )),
                const SizedBox(height: 5),
                Text('اختر المادة للوصول إلى كتبها.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        )),
                const SizedBox(height: 14),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'ابحث عن مادة...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'مسح البحث',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: subjects.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off_rounded,
                            size: 42, color: colors.onSurfaceVariant),
                        const SizedBox(height: 10),
                        const Text('لا توجد مادة بهذا الاسم'),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: subjects.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.65,
                    ),
                    itemBuilder: (context, index) {
                      final subject = subjects[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => BooksScreen(
                                grade: widget.grade,
                                subject: subject,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: colors.primaryContainer,
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: Icon(_subjectIcon(subject.id),
                                      color: colors.onPrimaryContainer,
                                      size: 23),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    subject.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Icon(Icons.chevron_left_rounded,
                                    color: colors.onSurfaceVariant, size: 19),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
