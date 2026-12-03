import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

/// Lightweight discovery filters sheet used by the home screen.
///
/// The selected values are returned through [onApply]; callers can connect
/// them to a repository/query layer without coupling this widget to a backend.
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.onApply});

  final VoidCallback onApply;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  RangeValues _ageRange = const RangeValues(18, 50);
  double _distance = 50;
  String _showMe = 'الجميع';
  bool _verifiedOnly = false;

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).brightness == Brightness.dark;
    final background = tokens ? AppColors.background : Colors.white;
    final foreground = tokens ? Colors.white : const Color(0xFF161A22);
    final muted = tokens ? const Color(0xFFAAB2C5) : const Color(0xFF697386);
    final accent = const Color(0xFF4CC9F0);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 12,
          bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: muted.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'الفلاتر',
                    style: TextStyle(
                      color: foreground,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _ageRange = const RangeValues(18, 50);
                    _distance = 50;
                    _showMe = 'الجميع';
                    _verifiedOnly = false;
                  }),
                  child: const Text('إعادة ضبط'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('العمر: ${_ageRange.start.round()}–${_ageRange.end.round()}',
                style: TextStyle(color: foreground, fontWeight: FontWeight.w600)),
            RangeSlider(
              values: _ageRange,
              min: 18,
              max: 80,
              divisions: 62,
              activeColor: accent,
              labels: RangeLabels('${_ageRange.start.round()}', '${_ageRange.end.round()}'),
              onChanged: (value) => setState(() => _ageRange = value),
            ),
            const SizedBox(height: 8),
            Text('المسافة: ${_distance.round()} كم',
                style: TextStyle(color: foreground, fontWeight: FontWeight.w600)),
            Slider(
              value: _distance,
              min: 1,
              max: 200,
              divisions: 199,
              activeColor: accent,
              onChanged: (value) => setState(() => _distance = value),
            ),
            const SizedBox(height: 8),
            Text('عرض', style: TextStyle(color: muted, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['الجميع', 'نساء', 'رجال'].map((option) {
                final selected = _showMe == option;
                return ChoiceChip(
                  label: Text(option),
                  selected: selected,
                  selectedColor: accent.withValues(alpha: 0.2),
                  labelStyle: TextStyle(color: selected ? accent : foreground),
                  onSelected: (_) => setState(() => _showMe = option),
                );
              }).toList(),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text('الحسابات الموثقة فقط', style: TextStyle(color: foreground)),
              value: _verifiedOnly,
              activeTrackColor: accent,
              onChanged: (value) => setState(() => _verifiedOnly = value),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  widget.onApply();
                  Navigator.of(context).pop();
                },
                child: const Text('تطبيق'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
