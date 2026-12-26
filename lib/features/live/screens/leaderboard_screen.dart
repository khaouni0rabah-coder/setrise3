import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../data/mock_leaderboard.dart';
import '../../user/screens/user_preview_sheet.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final list = [...mockLeaderboard]
      ..sort((a, b) => b.coins.compareTo(a.coins));
    final still = MediaQuery.of(context).disableAnimations;
    void open(String id, String name) => showUserPreviewSheet(context,
        userId: id, userName: name, username: '@$name');

    Widget podium(int rank, double height) {
      if (rank >= list.length) return const Expanded(child: SizedBox());
      final e = list[rank];
      return Expanded(
        child: GestureDetector(
          onTap: () => open(e.userId, e.userName),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            CircleAvatar(
                radius: rank == 0 ? 34 : 26,
                backgroundColor: Colors.white12,
                child: Text(e.avatar, style: const TextStyle(fontSize: 26))),
            Text(e.userName,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white)),
            Text('${e.coins} 🪙',
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
            const SizedBox(height: 6),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: height),
              duration:
                  still ? Duration.zero : const Duration(milliseconds: 700),
              curve: Curves.easeOutBack,
              builder: (_, h, __) => Container(
                height: h,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: rank == 0 ? Colors.white : Colors.white24,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(14)),
                ),
                child: Text('${rank + 1}',
                    style: TextStyle(
                        color: rank == 0 ? Colors.black : Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900)),
              ),
            ),
          ]),
        ),
      );
    }

    return Scaffold(
      backgroundColor: LiveColors.bg,
      appBar: AppBar(
        backgroundColor: LiveColors.bg,
        foregroundColor: Colors.white,
        title: const Text('المتصدرين'),
      ),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(12), children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [podium(1, 80), podium(0, 120), podium(2, 56)],
          ),
          const SizedBox(height: 16),
          for (var i = 3; i < list.length; i++)
            ListTile(
              onTap: () => open(list[i].userId, list[i].userName),
              leading: Text('${i + 1}',
                  style: const TextStyle(color: Colors.white)),
              title: Text(list[i].userName,
                  style: const TextStyle(color: Colors.white)),
              trailing: Text('${list[i].coins} 🪙',
                  style: const TextStyle(color: Colors.white60)),
            ),
          const Text('معاينة محلية، الترتيب غير حقيقي',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white60, fontSize: 11)),
        ]),
      ),
    );
  }
}
