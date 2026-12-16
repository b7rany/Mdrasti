import 'package:material_ui/material_ui.dart';

import '../../data/grade.dart';
import '../library/grade_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.isDark,
    required this.onToggleTheme,
    super.key,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    const stages = <_Stage>[
      _Stage(
        title: 'المرحلة الابتدائية',
        subtitle: 'من الصف الأول إلى السادس',
        icon: Icons.child_care_rounded,
        grades: primaryGrades,
      ),
      _Stage(
        title: 'المرحلة المتوسطة',
        subtitle: 'من الصف السابع إلى التاسع',
        icon: Icons.menu_book_rounded,
        grades: middleGrades,
      ),
      _Stage(
        title: 'المرحلة الثانوية',
        subtitle: 'من الأول إلى الثالث الثانوي',
        icon: Icons.school_rounded,
        grades: secondaryGrades,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('مدرستي اليمنية',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: isDark ? 'الوضع النهاري' : 'الوضع الليلي',
            onPressed: onToggleTheme,
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, end: 12),
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/images/app_logo.png',
                  width: 38,
                  height: 38,
                  fit: BoxFit.contain,
                  semanticLabel: 'شعار مدرستي اليمنية',
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF176B5B), Color(0xFF278C78)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('مرحباً بك في مدرستي',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      )),
                  SizedBox(height: 8),
                  Text(
                    'مكتبتك التعليمية لكتب المنهج اليمني',
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                  SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Icon(Icons.auto_stories_rounded,
                        color: Colors.white70, size: 42),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const Text('اختر مرحلتك الدراسية',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 14),
            for (final stage in stages)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _StageCard(stage: stage),
              ),
            const SizedBox(height: 12),
            const Center(
              child: Text('كتب المنهج اليمني - مناطق عدن',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stage {
  const _Stage({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.grades,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Grade> grades;
}

class _StageCard extends StatelessWidget {
  const _StageCard({required this.stage});

  final _Stage stage;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => GradeScreen(
              title: stage.title,
              grades: stage.grades,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                radius: 27,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(stage.icon, color: color, size: 28),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(stage.title,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text(stage.subtitle,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 13)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 17),
            ],
          ),
        ),
      ),
    );
  }
}
