import 'package:material_ui/material_ui.dart';

import '../../data/grade.dart';
import 'books_screen.dart';
import 'models/school_subject.dart';

class SubjectsScreen extends StatelessWidget {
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

  List<SchoolSubject> get subjects {
    if (grade.number <= 6) return _primary;
    if (grade.number <= 9) return _middle;
    if (grade.number == 12 && grade.track == 'أدبي') {
      return _secondary
          .where((s) => !{'physics', 'chemistry', 'biology'}.contains(s.id))
          .toList();
    }
    if (grade.number == 12 && grade.track == 'علمي') {
      return [
        ..._secondary,
        const SchoolSubject(id: 'computer', name: 'الحاسوب'),
      ];
    }
    return _secondary;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(grade.displayName)),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: subjects.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final subject = subjects[index];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(Icons.auto_stories_rounded,
                    color: Theme.of(context).colorScheme.onPrimaryContainer),
              ),
              title: Text(subject.name,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => BooksScreen(grade: grade, subject: subject),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
