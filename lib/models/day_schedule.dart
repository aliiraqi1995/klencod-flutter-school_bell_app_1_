// نموذج الحصة / الاستراحة
class Period {
  String id;
  String title;        // مثال: الدرس الأول / استراحة
  int startMinutes;    // من منتصف الليل
  int duration;        // بالدقائق
  bool isBreak;

  Period({
    required this.id,
    required this.title,
    required this.startMinutes,
    required this.duration,
    this.isBreak = false,
  });

  String get timeRange {
    return '${fmt(startMinutes)} - ${fmt(startMinutes + duration)}';
  }

  static String fmt(int m) {
    final h24 = (m ~/ 60) % 24;
    final min = m % 60;
    final suffix = h24 >= 12 ? 'م' : 'ص';
    final h = h24 % 12 == 0 ? 12 : h24 % 12;
    return '$h:${min.toString().padLeft(2, '0')} $suffix';
  }

  Map<String, dynamic> toJson() => {
        'id': id, 'title': title, 'start': startMinutes,
        'duration': duration, 'isBreak': isBreak,
      };

  factory Period.fromJson(Map<String, dynamic> j) => Period(
        id: j['id'], title: j['title'],
        startMinutes: j['start'], duration: j['duration'],
        isBreak: j['isBreak'] ?? false,
      );
}

// نموذج يوم واحد في الأسبوع
class DaySchedule {
  int weekday;            // 1=الاثنين ... 7=الأحد (DateTime.weekday)
  bool enabled;
  int firstLessonStart;   // دقائق من منتصف الليل
  List<Period> periods;

  DaySchedule({
    required this.weekday,
    this.enabled = true,
    this.firstLessonStart = 8 * 60 + 15,
    List<Period>? periods,
  }) : periods = periods ?? [];

  String get name => dayNamesAr[weekday] ?? 'يوم';
  static const dayNamesAr = {
    1: 'الاثنين', 2: 'الثلاثاء', 3: 'الأربعاء', 4: 'الخميس',
    5: 'الجمعة', 6: 'السبت', 7: 'الأحد',
  };
  // ترتيب الأسبوع العربي: السبت أولاً
  static const weekOrder = [6, 7, 1, 2, 3, 4, 5];

  Map<String, dynamic> toJson() => {
        'weekday': weekday, 'enabled': enabled,
        'first': firstLessonStart,
        'periods': periods.map((p) => p.toJson()).toList(),
      };

  factory DaySchedule.fromJson(Map<String, dynamic> j) => DaySchedule(
        weekday: j['weekday'],
        enabled: j['enabled'] ?? true,
        firstLessonStart: j['first'] ?? 8 * 60 + 15,
        periods: (j['periods'] as List<dynamic>)
            .map((e) => Period.fromJson(e))
            .toList(),
      );

  static DaySchedule defaultsFor(int weekday) {
    final first = 8 * 60 + 15; // 8:15 ص
    final list = <Period>[];
    int t = first;
    for (int i = 1; i <= 6; i++) {
      list.add(Period(
          id: 'L$i-$weekday', title: 'الدرس ${arabicNum(i)}',
          startMinutes: t, duration: 45));
      t += 45;
      if (i < 6) {
        list.add(Period(
            id: 'B$i-$weekday', title: 'استراحة',
            startMinutes: t, duration: 5, isBreak: true));
        t += 5;
      }
    }
    return DaySchedule(weekday: weekday, firstLessonStart: first, periods: list);
  }

  static String arabicNum(int n) {
    const names = ['', 'الأول', 'الثاني', 'الثالث', 'الرابع', 'الخامس', 'السادس',
                   'السابع', 'الثامن', 'التاسع', 'العاشر'];
    return n < names.length ? names[n] : '$n';
  }
}