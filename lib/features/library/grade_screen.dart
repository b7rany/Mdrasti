import 'package:flutter/material.dart';

import '../../data/grade.dart';

class GradeScreen extends StatelessWidget {
  const GradeScreen({
    required this.title,
    required this.grades,
    super.key,
  });

  final String title;
  final List<Grade> grades;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: grades.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.92,
        ),
        itemBuilder: (context, index) {
          final grade = grades[index];
          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => _showComingSoon(context, grade),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.menu_book_rounded,
                        size: 30, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(height: 9),
                    Text(
                      grade.displayName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showComingSoon(BuildContext context, Grade grade) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.library_books_rounded, size: 42),
            const SizedBox(height: 12),
            Text(grade.displayName,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'سيتم عرض المواد والكتب هنا بعد تجهيز فهرس الكتب والتحقق من ملفاتها.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
