import 'package:flutter/material.dart';
import '../data/mock_leaderboard.dart';
import '../data/mock_viewers.dart';

enum AccessMode {
  everyone('الكل', Icons.public),
  supporters('الداعمين فقط', Icons.favorite),
  selected('أشخاص أختارهم', Icons.group),
  paid('بتذكرة مدفوعة', Icons.confirmation_number);

  const AccessMode(this.label, this.icon);
  final String label;
  final IconData icon;
}

class LiveAccess {
  AccessMode mode = AccessMode.everyone;
  int price = 100;
  final Set<String> allowed = {}, paid = {};

  static final Map<String, LiveAccess> _rooms = {};
  static LiveAccess of(String roomId) =>
      _rooms.putIfAbsent(roomId, LiveAccess.new);

  bool canEnter(String userId) => switch (mode) {
        AccessMode.everyone => true,
        AccessMode.supporters =>
          mockLeaderboard.any((e) => e.userId == userId),
        AccessMode.selected => allowed.contains(userId),
        AccessMode.paid => paid.contains(userId),
      };
}

class LiveAccessSheet extends StatefulWidget {
  final LiveAccess access;
  final VoidCallback onPreview;
  const LiveAccessSheet(
      {super.key, required this.access, required this.onPreview});
  @override
  State<LiveAccessSheet> createState() => _LiveAccessSheetState();
}

class _LiveAccessSheetState extends State<LiveAccessSheet> {
  @override
  Widget build(BuildContext context) {
    final a = widget.access;
    const white = TextStyle(color: Colors.white);
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: ListView(children: [
        for (final m in AccessMode.values)
          ListTile(
            leading: Icon(m.icon, color: Colors.white),
            title: Text(m.label, style: white),
            trailing: a.mode == m
                ? const Icon(Icons.check_circle, color: Colors.white)
                : null,
            onTap: () => setState(() => a.mode = m),
          ),
        if (a.mode == AccessMode.selected)
          for (final v in mockViewers)
            CheckboxListTile(
              title: Text(v.userName, style: white),
              value: a.allowed.contains(v.id),
              onChanged: (on) => setState(() =>
                  on! ? a.allowed.add(v.id) : a.allowed.remove(v.id)),
            ),
        if (a.mode == AccessMode.paid)
          Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
            for (final p in const [50, 100, 500, 1000])
              ChoiceChip(
                label: Text('$p 🪙'),
                selected: a.price == p,
                onSelected: (_) => setState(() => a.price = p),
              ),
          ]),
        if (a.mode != AccessMode.everyone)
          TextButton(
            onPressed: widget.onPreview,
            child: const Text('شوف شنو يطلع للمشاهد', style: white),
          ),
      ]),
    );
  }
}

class LiveAccessGate extends StatelessWidget {
  final LiveAccess access;
  final String hostName;
  const LiveAccessGate(
      {super.key, required this.access, required this.hostName});

  @override
  Widget build(BuildContext context) {
    final paid = access.mode == AccessMode.paid;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
          backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.lock, color: Colors.white, size: 64),
            const SizedBox(height: 16),
            Text('بث $hostName خاص',
                style: const TextStyle(color: Colors.white, fontSize: 20)),
            const SizedBox(height: 8),
            Text(access.mode.label,
                style: const TextStyle(color: Colors.white60)),
            if (paid) ...[
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black),
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('الدفع غير متاح بعد'))),
                child: Text('ادخل مقابل ${access.price} 🪙'),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}
