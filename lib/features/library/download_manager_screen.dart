import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DownloadManagerScreen extends StatefulWidget {
  const DownloadManagerScreen({super.key});

  @override
  State<DownloadManagerScreen> createState() => _DownloadManagerScreenState();
}

class _DownloadManagerScreenState extends State<DownloadManagerScreen> {
  List<File> _files = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/books');
    final files = folder.existsSync()
        ? folder.listSync().whereType<File>().where((f) => f.path.toLowerCase().endsWith('.pdf')).toList()
        : <File>[];
    files.sort((a, b) => a.path.compareTo(b.path));
    if (!mounted) return;
    setState(() {
      _files = files;
      _loading = false;
    });
  }

  String _size(int bytes) => bytes >= 1048576
      ? '${(bytes / 1048576).toStringAsFixed(1)} MB'
      : '${(bytes / 1024).toStringAsFixed(0)} KB';

  Future<void> _delete(File file) async {
    final name = file.uri.pathSegments.last;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف النسخة المحفوظة؟'),
        content: Text('سيُحذف الملف المحلي $name فقط، ولن يتأثر الكتاب الأصلي.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف')),
        ],
      ),
    );
    if (confirm != true) return;
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('download_')).toList();
    for (final key in keys) {
      if (prefs.getString(key) == file.path) await prefs.remove(key);
    }
    if (await file.exists()) await file.delete();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final total = _files.fold<int>(0, (sum, f) => sum + (f.existsSync() ? f.lengthSync() : 0));
    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة التنزيلات'),
        actions: [IconButton(onPressed: _refresh, icon: const Icon(Icons.refresh), tooltip: 'تحديث')],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _files.isEmpty
              ? const Center(child: Text('لا توجد كتب محفوظة على الجهاز حالياً.'))
              : Column(children: [
                  ListTile(
                    leading: const Icon(Icons.storage),
                    title: Text('${_files.length} ملف محفوظ'),
                    subtitle: Text('المساحة المستخدمة: ${_size(total)}'),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.builder(
                      itemCount: _files.length,
                      itemBuilder: (context, index) {
                        final file = _files[index];
                        return ListTile(
                          leading: const Icon(Icons.picture_as_pdf),
                          title: Text(file.uri.pathSegments.last),
                          subtitle: Text(_size(file.lengthSync())),
                          trailing: IconButton(
                            tooltip: 'حذف النسخة المحلية',
                            onPressed: () => _delete(file),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        );
                      },
                    ),
                  ),
                ]),
    );
  }
}
