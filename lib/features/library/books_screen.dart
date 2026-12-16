import 'package:material_ui/material_ui.dart';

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
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(subject.name),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(Icons.menu_book_rounded,
                    size: 38, color: colors.onPrimaryContainer),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(subject.name,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: colors.onPrimaryContainer,
                                fontWeight: FontWeight.bold,
                              )),
                      const SizedBox(height: 5),
                      Text(grade.displayName,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colors.onPrimaryContainer,
                              )),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text('كتب المادة',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  )),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.fromLTRB(22, 30, 22, 26),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.library_books_rounded,
                      size: 38, color: colors.onPrimaryContainer),
                ),
                const SizedBox(height: 18),
                Text('المكتبة قيد التجهيز',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        )),
                const SizedBox(height: 8),
                Text(
                  'ستظهر هنا الكتب المعتمدة لهذه المادة بعد إضافة ملفات PDF والتحقق من الطبعة والمصدر.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.6,
                      ),
                ),
                const SizedBox(height: 18),
                const Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: const [
                    _InfoChip(icon: Icons.menu_book_outlined, label: 'قراءة أونلاين'),
                    _InfoChip(icon: Icons.download_outlined, label: 'تحميل مستقل'),
                    _InfoChip(icon: Icons.bookmark_border, label: 'حفظ آخر صفحة'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Card(
            child: ListTile(
              leading: const Icon(Icons.verified_outlined),
              title: const Text('كتب المنهج اليمني - مناطق عدن'),
              subtitle: const Text(
                'لن نعرض كتاباً قبل التحقق من هويته وملف PDF ومصدره.',
              ),
              isThreeLine: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 17),
      label: Text(label),
      visualDensity: VisualDensity.compact,
    );
  }
}
