import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_colors.dart';

/// جدولة بث قادم (معاينة محلية).
/// لا توجد خدمة جدولة أو إشعارات متصلة بعد، فلا يُحفظ الموعد فعلياً.
class ScheduleLiveScreen extends StatefulWidget {
  const ScheduleLiveScreen({super.key});

  @override
  State<ScheduleLiveScreen> createState() => _ScheduleLiveScreenState();
}

class _ScheduleLiveScreenState extends State<ScheduleLiveScreen> {
  final _titleCtrl = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;
  bool _saved = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  DateTime? get _when {
    final d = _date;
    final t = _time;
    if (d == null || t == null) return null;
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  bool get _ready =>
      _titleCtrl.text.trim().isNotEmpty &&
      _when != null &&
      _when!.isAfter(DateTime.now());

  String _countdown(DateTime when) {
    final diff = when.difference(DateTime.now());
    if (diff.inDays > 0) return 'بعد ${diff.inDays} يوم و${diff.inHours % 24} ساعة';
    if (diff.inHours > 0) return 'بعد ${diff.inHours} ساعة و${diff.inMinutes % 60} دقيقة';
    return 'بعد ${diff.inMinutes} دقيقة';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (d != null) {
      HapticFeedback.selectionClick();
      setState(() {
        _date = d;
        _saved = false;
      });
    }
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (t != null) {
      HapticFeedback.selectionClick();
      setState(() {
        _time = t;
        _saved = false;
      });
    }
  }

  void _quick(Duration offset) {
    final when = DateTime.now().add(offset);
    HapticFeedback.selectionClick();
    setState(() {
      _date = DateTime(when.year, when.month, when.day);
      _time = TimeOfDay.fromDateTime(when);
      _saved = false;
    });
  }

  Widget _pickerRow(IconData icon, String label, String value, VoidCallback onTap) {
    return Material(
      color: Colors.white10,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(color: Colors.white70)),
            const Spacer(),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.25),
                    end: Offset.zero,
                  ).animate(a),
                  child: child,
                ),
              ),
              child: Text(
                value,
                key: ValueKey(value),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_left, color: Colors.white38),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final when = _when;
    final still = MediaQuery.of(context).disableAnimations;
    return Scaffold(
      backgroundColor: LiveColors.bg,
      appBar: AppBar(
        backgroundColor: LiveColors.bg,
        foregroundColor: Colors.white,
        title: const Text('جدولة بث'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _titleCtrl,
              maxLength: 60,
              style: const TextStyle(color: Colors.white),
              onChanged: (_) => setState(() => _saved = false),
              decoration: const InputDecoration(
                labelText: 'عنوان البث',
                labelStyle: TextStyle(color: Colors.white70),
                counterStyle: TextStyle(color: Colors.white38),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 8, children: [
              for (final (label, offset) in const [
                ('بعد ساعة', Duration(hours: 1)),
                ('الليلة', Duration(hours: 6)),
                ('غداً', Duration(days: 1)),
                ('بعد أسبوع', Duration(days: 7)),
              ])
                ChoiceChip(
                  label: Text(label),
                  selected: false,
                  onSelected: (_) => _quick(offset),
                ),
            ]),
            const SizedBox(height: 16),
            _pickerRow(
              Icons.calendar_today_outlined,
              'التاريخ',
              _date == null
                  ? 'اختر التاريخ'
                  : '${_date!.year}/${_date!.month}/${_date!.day}',
              _pickDate,
            ),
            const SizedBox(height: 12),
            _pickerRow(
              Icons.access_time_outlined,
              'الوقت',
              _time == null ? 'اختر الوقت' : _time!.format(context),
              _pickTime,
            ),
            const SizedBox(height: 20),
            AnimatedSwitcher(
              duration: still ? Duration.zero : const Duration(milliseconds: 350),
              switchInCurve: Curves.easeOutBack,
              transitionBuilder: (child, a) =>
                  ScaleTransition(scale: a, child: child),
              child: when == null
                  ? const SizedBox.shrink(key: ValueKey('none'))
                  : Container(
                      key: ValueKey(when),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _saved ? Colors.white : Colors.white10,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(children: [
                        Icon(
                          _saved ? Icons.check_circle : Icons.schedule,
                          color: _saved ? Colors.black : Colors.white,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _saved
                                ? 'تمت المعاينة: ${_titleCtrl.text.trim()} ${_countdown(when)}'
                                : 'البث ${_countdown(when)}',
                            style: TextStyle(
                              color: _saved ? Colors.black : Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ]),
                    ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                disabledBackgroundColor: Colors.white24,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _ready && !_saved
                  ? () {
                      HapticFeedback.mediumImpact();
                      setState(() => _saved = true);
                    }
                  : null,
              child: Text(_saved ? 'تمت المعاينة' : 'جدولة البث'),
            ),
            const SizedBox(height: 10),
            const Text(
              'معاينة محلية. الحفظ الحقيقي والإشعارات يحتاجان سيرفر.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
