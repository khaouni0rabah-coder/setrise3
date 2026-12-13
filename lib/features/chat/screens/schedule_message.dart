import 'package:flutter/material.dart';
import 'package:setrise/core/widgets/feature_notice.dart';

import '../theme/colors.dart';

class ScheduleMessageScreen extends StatefulWidget {
  final Function(DateTime, String)? onScheduled;
  const ScheduleMessageScreen({super.key, this.onScheduled});

  @override
  State<ScheduleMessageScreen> createState() => _ScheduleMessageScreenState();
}

class _ScheduleMessageScreenState extends State<ScheduleMessageScreen> {
  DateTime? _date;
  TimeOfDay? _time;
  final _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _ctrl.text.trim();
    if (_date == null || _time == null || text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل نص الرسالة وحدد التاريخ والوقت.')),
      );
      return;
    }
    final scheduledAt = DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time!.hour,
      _time!.minute,
    );
    if (!scheduledAt.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اختر وقتاً مستقبلياً.')),
      );
      return;
    }
    final callback = widget.onScheduled;
    if (callback == null) {
      FeatureNotice.unavailable(context, 'جدولة الرسائل وحفظها وإرسالها لاحقاً');
      return;
    }
    callback(scheduledAt, text);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ChatColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'رجوع',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: ChatColors.text),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'جدولة رسالة',
                    style: TextStyle(color: ChatColors.text, fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (widget.onScheduled == null)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'معاينة فقط: خدمة جدولة الرسائل غير متصلة، ولن تُرسل الرسالة تلقائياً.',
                    style: TextStyle(color: ChatColors.text2, height: 1.4),
                  ),
                ),
              TextField(
                controller: _ctrl,
                style: const TextStyle(color: ChatColors.text),
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'الرسالة...',
                  hintStyle: TextStyle(color: ChatColors.text2.withOpacity(0.5)),
                  border: InputBorder.none,
                  filled: true,
                  fillColor: ChatColors.surface,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.calendar_today, color: ChatColors.text),
                title: Text(
                  _date == null ? 'اختر التاريخ' : _date!.toString().substring(0, 10),
                  style: const TextStyle(color: ChatColors.text),
                ),
                onTap: () async {
                  final now = DateTime.now();
                  final selected = await showDatePicker(
                    context: context,
                    initialDate: now,
                    firstDate: DateTime(now.year, now.month, now.day),
                    lastDate: now.add(const Duration(days: 30)),
                  );
                  if (selected != null && mounted) setState(() => _date = selected);
                },
              ),
              ListTile(
                leading: const Icon(Icons.access_time, color: ChatColors.text),
                title: Text(
                  _time == null ? 'اختر الوقت' : _time!.format(context),
                  style: const TextStyle(color: ChatColors.text),
                ),
                onTap: () async {
                  final selected = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                  );
                  if (selected != null && mounted) setState(() => _time = selected);
                },
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ChatColors.accent,
                    minimumSize: const Size(double.infinity, 52),
                  ),
                  onPressed: _submit,
                  child: Text(
                    widget.onScheduled == null ? 'الجدولة غير متاحة' : 'جدولة',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
