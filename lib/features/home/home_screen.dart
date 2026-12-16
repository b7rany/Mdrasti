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
        gradesLabel: '6 صفوف',
        grades: primaryGrades,
      ),
      _Stage(
        title: 'المرحلة المتوسطة',
        subtitle: 'من الصف السابع إلى التاسع',
        icon: Icons.menu_book_rounded,
        gradesLabel: '3 صفوف',
        grades: middleGrades,
      ),
      _Stage(
        title: 'المرحلة الثانوية',
        subtitle: 'من الأول إلى الثالث الثانوي',
        icon: Icons.school_rounded,
        gradesLabel: '3 صفوف',
        grades: secondaryGrades,
      ),
    ];

    final colors = Theme.of(context).colorScheme;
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
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  colors: [Color(0xFF145B50), Color(0xFF278C78)],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.16),
                    blurRadius: 20,
                    offset: const Offset(0, 9),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('أهلاً بك في مدرستي',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            )),
                        const SizedBox(height: 9),
                        Text(
                          'كل كتب المنهج اليمني في مكتبة واحدة، قريبة منك أينما كنت.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: const Text('ابدأ رحلتك التعليمية',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              )),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.auto_stories_rounded,
                      color: Colors.white, size: 62),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: Text('اختر مرحلتك الدراسية',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          )),
                ),
                Icon(Icons.school_outlined, color: colors.primary),
              ],
            ),
            const SizedBox(height: 6),
            Text('تصفح الصفوف والمواد والكتب حسب مرحلتك.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    )),
            const SizedBox(height: 16),
            for (var i = 0; i < stages.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _StageCard(stage: stages[i], index: i),
              ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(Icons.verified_user_outlined, color: colors.primary),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      'مكتبة مخصصة لكتب المنهج اليمني المعتمد في مناطق عدن.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            height: 1.5,
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Center(
              child: Text('مدرستي اليمنية',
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
    required this.gradesLabel,
    required this.grades,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String gradesLabel;
  final List<Grade> grades;
}

class _StageCard extends StatelessWidget {
  const _StageCard({required this.stage, required this.index});

  final _Stage stage;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = colors.primary;
    return Card(
      clipBehavior: Clip.antiAlias,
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
          padding: const EdgeInsetsDirectional.fromSTEB(15, 16, 14, 16),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10 + (index * 0.025)),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(stage.icon, color: color, size: 29),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(stage.title,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text(stage.subtitle,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        )),
                    const SizedBox(height: 8),
                    Text(stage.gradesLabel,
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        )),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 16, color: colors.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
