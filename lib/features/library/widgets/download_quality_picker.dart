import 'package:material_ui/material_ui.dart';

import '../models/book_download_option.dart';

Future<BookDownloadOption?> showDownloadQualityPicker(
  BuildContext context, {
  required List<BookDownloadOption> options,
}) {
  if (options.isEmpty) {
    return Future<BookDownloadOption?>.value();
  }

  return showModalBottomSheet<BookDownloadOption>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => _DownloadQualitySheet(options: options),
  );
}

class _DownloadQualitySheet extends StatelessWidget {
  const _DownloadQualitySheet({required this.options});

  final List<BookDownloadOption> options;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'اختر جودة تحميل الكتاب',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'سيتم تنزيل النسخة التي تختارها فقط.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            for (final option in options)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(_iconFor(option.quality)),
                  title: Text('الجودة ${option.qualityLabel}'),
                  subtitle: Text('حجم الملف: ${option.formattedSize}'),
                  trailing: const Icon(Icons.download_rounded),
                  onTap: () => Navigator.of(context).pop(option),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء'),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(BookFileQuality quality) => switch (quality) {
        BookFileQuality.economy => Icons.data_saver_on_rounded,
        BookFileQuality.standard => Icons.menu_book_rounded,
        BookFileQuality.high => Icons.hd_rounded,
        BookFileQuality.original => Icons.verified_rounded,
      };
}
