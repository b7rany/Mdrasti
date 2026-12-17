import 'package:flutter_test/flutter_test.dart';
import 'package:mdrasti/data/grade.dart';

void main() {
  test('third secondary appears once as grade 12', () {
    expect(secondaryGrades.where((grade) => grade.number == 12).length, 1);
    expect(secondaryGrades.last.name, 'الثالث الثانوي');
  });

  test('scientific and literary tracks remain choices within grade 12', () {
    const scientific = Grade(
      number: 12,
      name: 'الثالث الثانوي',
      track: 'علمي',
    );
    const literary = Grade(
      number: 12,
      name: 'الثالث الثانوي',
      track: 'أدبي',
    );

    expect(scientific.displayName, 'الثالث الثانوي - علمي');
    expect(literary.displayName, 'الثالث الثانوي - أدبي');
    expect(scientific.number, literary.number);
  });
}
