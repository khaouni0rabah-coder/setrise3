import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setrise/features/live_new/theme/live_theme.dart';
import 'package:setrise/features/live_new/widgets/live_widgets.dart';

Widget wrap(Widget child, {TextDirection dir = TextDirection.rtl}) =>
    MaterialApp(home: Directionality(textDirection: dir, child: Scaffold(body: Center(child: child))));

void main() {
  testWidgets('هندسة الزر ثابتة بين rest و loading', (t) async {
    await t.pumpWidget(wrap(LiveButton(label: 'بدء البث المباشر', onTap: () {})));
    final rest = t.getSize(find.byType(LiveButton));

    await t.pumpWidget(wrap(LiveButton(label: 'بدء البث المباشر', onTap: () {}, loading: true)));
    await t.pump();
    expect(t.getSize(find.byType(LiveButton)), rest);
  });

  testWidgets('الزر المعطّل لا يستدعي المعالج', (t) async {
    var taps = 0;
    await t.pumpWidget(wrap(LiveButton(label: 'شراء', disabled: true, onTap: () => taps++)));
    await t.tap(find.byType(LiveButton));
    await t.pump();
    expect(taps, 0);
  });

  testWidgets('الزر أثناء التحميل لا يستدعي المعالج', (t) async {
    var taps = 0;
    await t.pumpWidget(wrap(LiveButton(label: 'شراء', loading: true, onTap: () => taps++)));
    await t.tap(find.byType(LiveButton));
    await t.pump();
    expect(taps, 0);
  });

  testWidgets('onLight يعكس قطبية الزر للسطح الفاتح', (t) async {
    await t.pumpWidget(wrap(const LiveButton(label: 'تثبيت', onLight: true)));
    final ink = t.widget<Ink>(find.byType(Ink));
    final box = ink.decoration as BoxDecoration;
    expect(box.color, LiveTheme.lightText);
  });

  testWidgets('LiveSheet يملك ثيمه الفاتح تحت تطبيق داكن', (t) async {
    Brightness? inner;
    await t.pumpWidget(MaterialApp(
      theme: ThemeData(brightness: Brightness.dark),
      home: Scaffold(
        body: LiveSheet(
          title: 'اختبار',
          child: Builder(builder: (ctx) {
            inner = Theme.of(ctx).brightness;
            return const SizedBox(height: 10);
          }),
        ),
      ),
    ));
    expect(inner, Brightness.light);
  });

  testWidgets('RTL و LTR يرسمان بلا استثناء', (t) async {
    for (final dir in [TextDirection.rtl, TextDirection.ltr]) {
      await t.pumpWidget(wrap(
        Column(mainAxisSize: MainAxisSize.min, children: [
          LiveButton(label: 'إجراء', onTap: () {}),
          ToolItem(Icons.share, 'مشاركة', () {}),
        ]),
        dir: dir,
      ));
      expect(t.takeException(), isNull);
    }
  });

  testWidgets('SheetRow المفتاح يعكس الحالة ويستدعي المعالج', (t) async {
    bool? value;
    await t.pumpWidget(wrap(SheetRow('وضع بطيء', toggle: false, onToggle: (v) => value = v)));
    await t.tap(find.byType(Switch));
    await t.pump();
    expect(value, isTrue);
  });
}
