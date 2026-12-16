import 'package:flutter_test/flutter_test.dart';
import 'package:mdrasti/app.dart';

void main() {
  testWidgets('shows the Madrasati home screen', (tester) async {
    await tester.pumpWidget(const MadrasatiApp());
    expect(find.text('مدرستي اليمنية'), findsOneWidget);
    expect(find.text('اختر مرحلتك الدراسية'), findsOneWidget);
    expect(find.text('المرحلة الابتدائية'), findsOneWidget);
  });
}
