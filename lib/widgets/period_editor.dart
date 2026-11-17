import 'package:flutter/material.dart';
import '../models/day_schedule.dart';

// نافذة إضافة أو تعديل حصة/استراحة
class PeriodEditor extends StatefulWidget {
  final Period? existing;
  final int dayFirstStart;
  const PeriodEditor({super.key, this.existing, required this.dayFirstStart});

  static Future<Period?> show(BuildContext context,
      {Period? existing, required int dayFirstStart}) {
    return showDialog<Period>(
      context: context,
      builder: (_) => PeriodEditor(
          existing: existing, dayFirstStart: dayFirstStart),
    );
  }

  @override
  State<PeriodEditor> createState() => _PeriodEditorState();
}

class _PeriodEditorState extends State<PeriodEditor> {
  final _titleCtrl = TextEditingController();
  TimeOfDay _start = const TimeOfDay(hour: 8, minute: 15);
  int _duration = 45;
  bool _isBreak = false;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    if (p != null) {
      _titleCtrl.text = p.title;
      _start = TimeOfDay(hour: p.startMinutes ~/ 60, minute: p.startMinutes % 60);
      _duration = p.duration;
      _isBreak = p.isBreak;
    } else {
      _start = TimeOfDay(
          hour: widget.dayFirstStart ~/ 60,
          minute: widget.dayFirstStart % 60);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'إضافة حصة/استراحة' : 'تعديل'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'الاسم'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('وقت البداية:'),
              const Spacer(),
              TextButton(
                onPressed: () async {
                  final t = await showTimePicker(context: context, initialTime: _start);
                  if (t != null) setState(() => _start = t);
                },
                child: Text(_start.format(context),
                    style: const TextStyle(color: Colors.blue, fontSize: 16)),
              ),
            ],
          ),
          Row(
            children: [
              const Text('المدة (دقيقة):'),
              const Spacer(),
              DropdownButton<int>(
                value: _duration,
                items: [5, 10, 15, 30, 35, 40, 45, 50]
                    .map((d) => DropdownMenuItem(value: d, child: Text('$d')))
                    .toList(),
                onChanged: (v) => setState(() => _duration = v!),
              ),
            ],
          ),
          SwitchListTile(
            title: const Text('استراحة'),
            value: _isBreak,
            onChanged: (v) => setState(() => _isBreak = v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () {
            final title = _titleCtrl.text.trim().isEmpty
                ? (_isBreak ? 'استراحة' : 'حصة')
                : _titleCtrl.text.trim();
            Navigator.pop(context, Period(
              id: widget.existing?.id ??
                  DateTime.now().millisecondsSinceEpoch.toString(),
              title: title,
              startMinutes: _start.hour * 60 + _start.minute,
              duration: _duration,
              isBreak: _isBreak,
            ));
          },
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}