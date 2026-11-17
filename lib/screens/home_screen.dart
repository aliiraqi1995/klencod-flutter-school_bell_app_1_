import 'package:flutter/material.dart';
import '../models/day_schedule.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import '../widgets/period_tile.dart';
import '../widgets/period_editor.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService();
  Map<int, DaySchedule> _schedules = {};
  bool _loading = true;
  int _selectedDay = 6; // السبت افتراضياً

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await NotificationService.init();
    final s = await _storage.load();
    setState(() {
      _schedules = s;
      _loading = false;
    });
    await NotificationService.scheduleWeek(_schedules);
  }

  Future<void> _save() async {
    await _storage.save(_schedules);
    await NotificationService.scheduleWeek(_schedules);
    setState(() {});
  }

  DaySchedule get _current => _schedules[_selectedDay]!;

  Future<void> _pickFirstLesson() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
          hour: _current.firstLessonStart ~/ 60,
          minute: _current.firstLessonStart % 60),
    );
    if (t == null) return;
    final old = _current.firstLessonStart;
    final diff = (t.hour * 60 + t.minute) - old;
    _current.firstLessonStart = t.hour * 60 + t.minute;
    // إزاحة كل الحصص مع تغيّر البداية
    for (final p in _current.periods) {
      p.startMinutes += diff;
    }
    await _save();
  }

  Future<void> _addPeriod() async {
    final p = await PeriodEditor.show(context,
        dayFirstStart: _current.firstLessonStart);
    if (p == null) return;
    _current.periods.add(p);
    _current.periods.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    await _save();
  }

  Future<void> _editPeriod(Period period) async {
    final p = await PeriodEditor.show(context,
        existing: period, dayFirstStart: _current.firstLessonStart);
    if (p == null) return;
    period
      ..title = p.title
      ..startMinutes = p.startMinutes
      ..duration = p.duration
      ..isBreak = p.isBreak;
    _current.periods.sort((a, b) => a.startMinutes.compareTo(b.startMinutes));
    await _save();
  }

  Future<void> _deletePeriod(Period period) async {
    setState(() => _current.periods.remove(period));
    await _save();
  }

  Future<void> _resetDay() async {
    final wd = _selectedDay;
    setState(() {
      _schedules[wd] = DaySchedule.defaultsFor(wd);
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final s = _current;
    return Scaffold(
      appBar: AppBar(
        title: const Text('جرس المدرسة',
            style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // مفتاح التفعيل
          SwitchListTile(
            title: const Text('مفعّل',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            value: s.enabled,
            onChanged: (v) {
              s.enabled = v;
              _save();
            },
          ),
          // وقت بداية الحصة الأولى
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const Icon(Icons.access_time, size: 48, color: Colors.blue),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('وقت بداية الحصة الأولى'),
                    GestureDetector(
                      onTap: _pickFirstLesson,
                      child: Text(
                        Period.fmt(s.firstLessonStart),
                        style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // تبويبات الأيام
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: DaySchedule.weekOrder.map((d) {
                final sel = d == _selectedDay;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(DaySchedule.dayNamesAr[d]!),
                    selected: sel,
                    onSelected: (_) => setState(() => _selectedDay = d),
                    selectedColor: Colors.blue,
                    labelStyle: TextStyle(
                        color: sel ? Colors.white : Colors.black87),
                  ),
                );
              }).toList(),
            ),
          ),
          // زرا التجربة وإعادة الضبط
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _resetDay,
                    icon: const Icon(Icons.refresh),
                    label: const Text('إعادة الضبط'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: NotificationService.playBellNow,
                    icon: const Icon(Icons.notifications_active,
                        color: Colors.blue),
                    label: const Text('تجربة الجرس',
                        style: TextStyle(color: Colors.blue)),
                  ),
                ),
              ],
            ),
          ),
          const Text('جدول الحصص والاستراحات',
              style:
                  TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: s.periods.length,
              itemBuilder: (_, i) => PeriodTile(
                period: s.periods[i],
                onEdit: () => _editPeriod(s.periods[i]),
                onDelete: () => _deletePeriod(s.periods[i]),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blue.shade50,
        onPressed: _addPeriod,
        child: const Icon(Icons.add, size: 36),
      ),
    );
  }
}