import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mdrasti/app.dart';
import 'package:mdrasti/data/grade.dart';
import 'package:mdrasti/features/library/books_screen.dart';
import 'package:mdrasti/features/library/models/school_subject.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets('shows the Madrasati home screen', (tester) async {
    await tester.pumpWidget(const MadrasatiApp());
    expect(find.text('مدرستي'), findsOneWidget);
    expect(find.text('اختر مرحلتك الدراسية'), findsOneWidget);
    expect(find.text('المرحلة الابتدائية'), findsOneWidget);
  });

  testWidgets('hides the empty-library notice and does not show unverified books',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: BooksScreen(
          grade: Grade(number: 1, name: 'الصف الأول'),
          subject: SchoolSubject(id: 'arabic', name: 'اللغة العربية'),
        ),
      ),
    );

    expect(find.text('مصادر موثوقة'), findsNothing);
    expect(find.text('المكتبة قيد التجهيز'), findsNothing);
    expect(
      find.text(
        'لن يظهر أي كتاب هنا قبل التحقق من هويته وبيانات طبعته وملف PDF ومصدره.',
      ),
      findsNothing,
    );
  });
}
