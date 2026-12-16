class Grade {
  const Grade({
    required this.number,
    required this.name,
    this.track,
  });

  final int number;
  final String name;
  final String? track;

  String get displayName => track == null ? name : '$name - $track';
}

const primaryGrades = <Grade>[
  Grade(number: 1, name: 'الصف الأول'),
  Grade(number: 2, name: 'الصف الثاني'),
  Grade(number: 3, name: 'الصف الثالث'),
  Grade(number: 4, name: 'الصف الرابع'),
  Grade(number: 5, name: 'الصف الخامس'),
  Grade(number: 6, name: 'الصف السادس'),
];

const middleGrades = <Grade>[
  Grade(number: 7, name: 'الصف السابع'),
  Grade(number: 8, name: 'الصف الثامن'),
  Grade(number: 9, name: 'الصف التاسع'),
];

const secondaryGrades = <Grade>[
  Grade(number: 10, name: 'الأول الثانوي'),
  Grade(number: 11, name: 'الثاني الثانوي'),
  Grade(number: 12, name: 'الثالث الثانوي', track: 'علمي'),
  Grade(number: 12, name: 'الثالث الثانوي', track: 'أدبي'),
];
