import 'package:flutter/material.dart';

import '../../../core/theme/aurora/av_colors.dart';
import '../../../core/theme/aurora/av_type_metrics.dart';
import '../../../core/theme/aurora/av_ui.dart';
import '../core/date_models.dart';
import '../core/date_seed.dart';
import '../core/date_store.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final DateStore _s = DateStore.I;
  late final _name = TextEditingController(text: _s.me.name);
  late final _bio = TextEditingController(text: _s.me.bio);
  late final _job = TextEditingController(text: _s.me.job);
  late final _school = TextEditingController(text: _s.me.school);
  late final _age = TextEditingController(text: '${_s.me.age}');
  final Map<String, TextEditingController> _prompts = {};
  late List<String> _interests = List.from(_s.me.interests);
  late String _goal = _s.me.goal, _city = _s.me.city;
  late DateGender _gender = _s.me.gender;

  @override
  void initState() {
    super.initState();
    for (final q in datePromptQuestions) {
      _prompts[q] = TextEditingController(text: _s.me.prompts[q] ?? '');
    }
    _s.addListener(_r);
  }

  void _r() { if (mounted) setState(() {}); }

  @override
  void dispose() {
    _s.removeListener(_r);
    _name.dispose(); _bio.dispose(); _job.dispose(); _school.dispose(); _age.dispose();
    for (final t in _prompts.values) { t.dispose(); }
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final age = int.tryParse(_age.text.trim());
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب اسمك قبل حفظ الملف.')),
      );
      return;
    }
    if (age == null || age < 18 || age > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('العمر يجب أن يكون رقماً بين 18 و100.')),
      );
      return;
    }

    _s.updateMe(
      name: name,
      bio: _bio.text.trim(), job: _job.text.trim(), school: _school.text.trim(),
      age: age,
      city: _city, goal: _goal, gender: _gender, interests: _interests,
    );
    _prompts.forEach((q, ctrl) => _s.setPrompt(q, ctrl.text));
    _s.showMessage('تم حفظ بروفايلك — انعكس على كل الشاشات');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = AvColors.of(context);
    final photos = _s.me.photos;
    return Theme(
      data: Theme.of(context),
      child: Scaffold(
        backgroundColor: c.background,
        appBar: AppBar(
          leading: AvIconBtn(icon: Icons.close, onTap: () => Navigator.pop(context)),
          title: const Text('تعديل البروفايل'),
          actions: [Padding(padding: const EdgeInsets.only(right: 8),
              child: AvButton(label: 'حفظ', small: true, onTap: _save))],
        ),
        body: AvScrollbar(
          child: ListView(padding: const EdgeInsets.all(AvSpace.s16), children: [
            Text('الصور (${photos.length}/6)',
                style: AvText.titleMedium.copyWith(color: c.textPrimary)),
            const SizedBox(height: AvSpace.s8),
            SizedBox(
              height: 132,
              child: ReorderableListView.builder(
                scrollDirection: Axis.horizontal,
                buildDefaultDragHandles: false,
                itemCount: photos.length + 1,
                onReorder: (o, n) => _s.reorderPhoto(o, n > o ? n - 1 : n),
                itemBuilder: (_, i) {
                  if (i == photos.length) {
                    return GestureDetector(
                      key: const ValueKey('add_photo'),
                      onTap: () => avSheet(context, title: 'اختر صورة',
                          subtitle: 'مكتبة الرموز — بلا إنترنت', heightFactor: 0.5,
                          child: GridView.count(crossAxisCount: 5,
                            padding: const EdgeInsets.all(AvSpace.s16),
                            children: datePhotoGlyphs.map((g) => GestureDetector(
                                  onTap: () { _s.addPhoto(g); Navigator.pop(context); },
                                  child: Center(child: Text(g, style: const TextStyle(fontSize: 30))),
                                )).toList())),
                      child: Container(
                        key: const ValueKey('add_tile'),
                        width: 96, margin: const EdgeInsets.only(right: AvSpace.s8),
                        decoration: BoxDecoration(color: c.surface,
                          borderRadius: AvRadius.r(AvRadius.shop),
                          border: Border.all(color: AvColors.hairline(c))),
                        child: Icon(Icons.add, color: c.textSecondary),
                      ),
                    );
                  }
                  return ReorderableDragStartListener(
                    key: ValueKey('photo_$i'),
                    index: i,
                    child: Container(
                      width: 96, margin: const EdgeInsets.only(right: AvSpace.s8),
                      child: Stack(children: [
                        Positioned.fill(child: ClipRRect(
                          borderRadius: AvRadius.r(AvRadius.shop),
                          child: AvMedia(seed: 'me_${photos[i]}', glyph: photos[i], glyphSize: 36))),
                        Positioned(right: 2, top: 2,
                          child: GestureDetector(onTap: () => _s.removePhoto(i),
                            child: Container(width: 24, height: 24,
                              decoration: BoxDecoration(color: c.background.withOpacity(0.7),
                                  shape: BoxShape.circle),
                              child: Icon(Icons.close, size: 14, color: c.error)))),
                        if (i == 0)
                          const Positioned(left: 6, bottom: 6, child: AvPill(text: 'رئيسية')),
                      ]),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AvSpace.s20),
            _field(c, 'الاسم', _name),
            _field(c, 'العمر', _age, number: true),
            _field(c, 'نبذة', _bio, lines: 3),
            _field(c, 'العمل', _job),
            _field(c, 'الدراسة', _school),
            _head(c, 'المدينة'),
            Wrap(spacing: 8, runSpacing: 8,
              children: dateCities.keys.map((city) => AvChipPick(
                  label: '${dateCities[city]} $city', selected: _city == city,
                  onTap: () => setState(() => _city = city))).toList()),
            _head(c, 'أنا'),
            Wrap(spacing: 8, children: DateGender.values.map((g) => AvChipPick(
                label: g.label, selected: _gender == g,
                onTap: () => setState(() => _gender = g))).toList()),
            _head(c, 'أبحث عن'),
            Wrap(spacing: 8, runSpacing: 8, children: dateGoals.map((g) => AvChipPick(
                label: g, selected: _goal == g,
                onTap: () => setState(() => _goal = g))).toList()),
            _head(c, 'الاهتمامات'),
            Wrap(spacing: 8, runSpacing: 8, children: dateInterestOptions.map((i) => AvChipPick(
                label: i, selected: _interests.contains(i),
                onTap: () => setState(() {
                  if (_interests.contains(i)) { _interests.remove(i); } else { _interests.add(i); }
                }))).toList()),
            const SizedBox(height: AvSpace.s20),
            Text('أسئلة البروفايل', style: AvText.titleMedium.copyWith(color: c.textPrimary)),
            const SizedBox(height: AvSpace.s8),
            ...datePromptQuestions.map((q) => _field(c, q, _prompts[q]!, lines: 2)),
            const SizedBox(height: AvSpace.s8),
            AvButton(label: 'حفظ التغييرات', icon: Icons.check, onTap: _save),
            const SizedBox(height: AvSpace.s48),
          ]),
        ),
      ),
    );
  }

  Widget _head(AvPalette c, String t) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(t, style: AvText.caption.copyWith(color: c.textSecondary)),
      );

  Widget _field(AvPalette c, String label, TextEditingController ctrl,
          {int lines = 1, bool number = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: AvSpace.s12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: AvText.caption.copyWith(color: c.textSecondary)),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl, maxLines: lines,
            maxLength: number ? 3 : null,
            keyboardType: number ? TextInputType.number : null,
            style: AvText.bodyLarge.copyWith(color: c.textPrimary),
            decoration: InputDecoration(
              filled: true, fillColor: c.surface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AvRadius.input),
                  borderSide: BorderSide(color: c.divider, width: 1.5)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AvRadius.input),
                  borderSide: BorderSide(color: c.primary, width: 1.5)),
            ),
          ),
        ]),
      );
}
