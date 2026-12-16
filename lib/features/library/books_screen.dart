import 'package:flutter/material.dart';

import '../../data/grade.dart';
import 'models/school_subject.dart';

class BooksScreen extends StatelessWidget {
  const BooksScreen({
    required this.grade,
    required this.subject,
    super.key,
  });

  final Grade grade;
  final SchoolSubject subject;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(subject.name)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_rounded,
                  size: 64, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                '${grade.displayName} • ${subject.name}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              const Text(
                'لم تُضف كتب هذه المادة بعد. ستظهر هنا الكتب بعد إدخال بياناتها والتحقق من ملفات PDF ومصادرها.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
