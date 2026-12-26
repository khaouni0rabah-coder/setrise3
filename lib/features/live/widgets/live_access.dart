import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/mock_leaderboard.dart';
import '../data/mock_viewers.dart';

enum AccessMode {
  everyone('الكل', Icons.public),
  supporters('الداعمين فقط', Icons.favorite),
  selected('أشخاص أختارهم', Icons.group),
  paid('تذكرة', Icons.confirmation_number),
  perMinute('دفع بالدقيقة', Icons.timer),
  subscribers('المشتركين شهرياً', Icons.star),
  gift('هدية دخول', Icons.card_giftcard),
  password('كلمة سر', Icons.key);

  const AccessMode(this.label, this.icon);
  final String label;
  final IconData icon;
}

class LiveAccess {
  AccessMode mode = AccessMode.everyone;
  int price = 100, previewSeconds = 0, discount = 0;
  int goal = 0, seatPrice = 0;
  String goalText = '', password = '';
  final Set<String> allowed = {}, unlocked = {};

  static final Map<String, LiveAccess> _rooms = {};
  static LiveAccess of(String id) => _rooms.putIfAbsent(id, LiveAccess.new);

  bool isSupporter(String id) => mockLeaderboard.any((e) => e.userId == id);
  int priceFor(String id) =>
      isSupporter(id) ? price * (100 - discount) ~/ 100 : price;

  bool canEnter(String id) =>
      unlocked.contains(id) ||
      switch (mode) {
        AccessMode.everyone => true,
        AccessMode.supporters => isSupporter(id),
        AccessMode.selected => allowed.contains(id),
        _ => false,
      };
}

class LiveAccessSheet extends StatefulWidget {
  final LiveAccess access;
  const LiveAccessSheet({super.key, required this.access});
  @override
  State<LiveAccessSheet> createState() => _LiveAccessSheetState();
}

class _LiveAccessSheetState extends State<LiveAccessSheet> {
  static const _white = TextStyle(color: Colors.white);

  Widget _field(String label, String value, ValueChanged<String> onChanged,
          {bool number = true}) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: TextFormField(
          key: ValueKey(label),
          initialValue: value,
          style: _white,
          keyboardType: number ? TextInputType.number : TextInputType.text,
          inputFormatters:
              number ? [FilteringTextInputFormatter.digitsOnly] : null,
          decoration: InputDecoration(labelText: label),
          onChanged: (v) => setState(() => onChanged(v)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final a = widget.access;
    int n(String v) => int.tryParse(v) ?? 0;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: ListView(children: [
          for (final m in AccessMode.values)
            ListTile(
              leading: Icon(m.icon, color: Colors.white),
              title: Text(m.label, style: _white),
              trailing: a.mode == m
                  ? const Icon(Icons.check_circle, color: Colors.white)
                  : null,
              onTap: () => setState(() {
                a.mode = m;
                a.unlocked.clear();
              }),
            ),
          if (a.mode == AccessMode.selected)
            for (final v in mockViewers)
              CheckboxListTile(
                title: Text(v.userName, style: _white),
                value: a.allowed.contains(v.id),
                onChanged: (on) => setState(() => on == true
                    ? a.allowed.add(v.id)
                    : a.allowed.remove(v.id)),
              ),
          if (a.mode == AccessMode.paid || a.mode == AccessMode.perMinute) ...[
            _field('السعر 🪙', '${a.price}', (v) => a.price = n(v)),
            _field('خصم الداعمين %', '${a.discount}',
                (v) => a.discount = n(v).clamp(0, 100)),
          ],
          if (a.mode == AccessMode.password)
            _field('كلمة السر', a.password, (v) => a.password = v,
                number: false),
          const Divider(),
          _field('معاينة مجانية (ثواني)', '${a.previewSeconds}',
              (v) => a.previewSeconds = n(v)),
          _field('هدف البث 🪙', '${a.goal}', (v) => a.goal = n(v)),
          _field('شنو ينفتح عند الهدف', a.goalText, (v) => a.goalText = v,
              number: false),
          _field('سعر مقعد الضيف 🪙', '${a.seatPrice}',
              (v) => a.seatPrice = n(v)),
        ]),
      ),
    );
  }
}

class LiveGoalBar extends StatelessWidget {
  final LiveAccess access;
  const LiveGoalBar({super.key, required this.access});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(color: Colors.white, fontSize: 11);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (access.goal > 0) ...[
        Text('الهدف: 0 / ${access.goal} 🪙  ${access.goalText}', style: style),
        const SizedBox(
          width: 180,
          child: LinearProgressIndicator(
              value: 0, color: Colors.white, backgroundColor: Colors.white24),
        ),
      ],
      if (access.seatPrice > 0)
        Text('مقعد الضيف: ${access.seatPrice} 🪙', style: style),
    ]);
  }
}

class LiveAccessGate extends StatelessWidget {
  final LiveAccess access;
  final String hostName;
  final VoidCallback onUnlocked;
  const LiveAccessGate(
      {super.key,
      required this.access,
      required this.hostName,
      required this.onUnlocked});

  @override
  Widget build(BuildContext context) {
    void soon() => ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('الدفع غير متاح بعد')));
    final price = access.priceFor('u1');
    final action = switch (access.mode) {
      AccessMode.paid => 'ادخل مقابل $price 🪙',
      AccessMode.perMinute => '$price 🪙 للدقيقة',
      AccessMode.subscribers => 'اشترك شهرياً',
      AccessMode.gift => 'أرسل هدية الدخول',
      _ => null,
    };
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
          backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(children: [
            const Icon(Icons.lock, color: Colors.white, size: 64),
            const SizedBox(height: 16),
            Text('بث $hostName خاص',
                style: const TextStyle(color: Colors.white, fontSize: 20)),
            Text(access.mode.label,
                style: const TextStyle(color: Colors.white60)),
            const SizedBox(height: 24),
            if (action != null)
              FilledButton(onPressed: soon, child: Text(action)),
            if (access.mode == AccessMode.password)
              TextField(
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(labelText: 'كلمة السر'),
                onSubmitted: (v) {
                  if (access.password.isNotEmpty && v == access.password) {
                    access.unlocked.add('u1');
                    onUnlocked();
                  }
                },
              ),
          ]),
        ),
      ),
    );
  }
}
