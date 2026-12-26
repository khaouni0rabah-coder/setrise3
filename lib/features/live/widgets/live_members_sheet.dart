import 'package:flutter/material.dart';
import '../data/mock_viewers.dart';
import 'live_role_bar.dart';
import '../../user/screens/user_preview_sheet.dart';

/// حالة أعضاء الغرفة: مقاعد وطلبات ومشرفون وحظر (محلية حتى يتصل سيرفر).
class LiveStage extends ChangeNotifier {
  final List<ViewerModel?> seats = List.filled(9, null);
  final List<ViewerModel> requests = mockViewers.skip(2).take(2).toList();
  final Set<String> admins = {}, blocked = {}, kicked = {};

  bool accept(ViewerModel v) {
    final i = seats.indexOf(null);
    if (i < 0) return false;
    seats[i] = v;
    requests.remove(v);
    notifyListeners();
    return true;
  }

  void reject(ViewerModel v) {
    requests.remove(v);
    notifyListeners();
  }

  void toggleAdmin(String id) {
    if (!admins.remove(id)) admins.add(id);
    notifyListeners();
  }

  void remove(ViewerModel v, {bool block = false}) {
    final i = seats.indexOf(v);
    if (i >= 0) seats[i] = null;
    requests.remove(v);
    admins.remove(v.id);
    (block ? blocked : kicked).add(v.id);
    notifyListeners();
  }
}

class LiveMembersSheet extends StatelessWidget {
  final LiveStage stage;
  final LiveRole role;
  const LiveMembersSheet({super.key, required this.stage, required this.role});

  @override
  Widget build(BuildContext context) {
    const white = TextStyle(color: Colors.white);
    final isHost = role == LiveRole.host;
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.6,
      child: DefaultTabController(
        length: isHost ? 2 : 1,
        child: ListenableBuilder(
          listenable: stage,
          builder: (context, _) {
            final viewers = mockViewers.where((v) =>
                !stage.blocked.contains(v.id) && !stage.kicked.contains(v.id));
            return Column(children: [
              TabBar(
                labelColor: Colors.white,
                indicatorColor: Colors.white,
                tabs: [
                  const Tab(text: 'المشاهدون'),
                  if (isHost) Tab(text: 'طلبات الضيوف (${stage.requests.length})'),
                ],
              ),
              Expanded(
                child: TabBarView(children: [
                  ListView(children: [
                    for (final v in viewers)
                      ListTile(
                        onTap: () => showUserPreviewSheet(context,
                            userId: v.id,
                            userName: v.userName,
                            username: '@${v.userName}'),
                        leading: CircleAvatar(child: Text(v.avatar)),
                        title: Text(v.userName, style: white),
                        subtitle: stage.admins.contains(v.id)
                            ? const Text('أدمن',
                                style: TextStyle(color: Colors.white60))
                            : null,
                        // الأدمن لا يتحكم بأدمن آخر
                        trailing: !isHost && stage.admins.contains(v.id)
                            ? null
                            : PopupMenuButton<String>(
                                iconColor: Colors.white,
                                onSelected: (a) {
                                  if (a == 'admin') stage.toggleAdmin(v.id);
                                  if (a == 'kick') stage.remove(v);
                                  if (a == 'block') {
                                    stage.remove(v, block: true);
                                  }
                                },
                                itemBuilder: (_) => [
                                  if (isHost)
                                    PopupMenuItem(
                                        value: 'admin',
                                        child: Text(stage.admins.contains(v.id)
                                            ? 'إلغاء الإشراف'
                                            : 'تعيين أدمن')),
                                  const PopupMenuItem(
                                      value: 'kick', child: Text('طرد من البث')),
                                  if (isHost)
                                    const PopupMenuItem(
                                        value: 'block', child: Text('حظر')),
                                ],
                              ),
                      ),
                  ]),
                  if (isHost)
                    stage.requests.isEmpty
                        ? const Center(
                            child: Text('لا توجد طلبات', style: white))
                        : ListView(children: [
                            for (final v in stage.requests)
                              ListTile(
                                onTap: () => showUserPreviewSheet(context,
                                    userId: v.id,
                                    userName: v.userName,
                                    username: '@${v.userName}'),
                                leading: CircleAvatar(child: Text(v.avatar)),
                                title: Text(v.userName, style: white),
                                trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      liveButton(Icons.close, 'رفض',
                                          () => stage.reject(v)),
                                      liveButton(Icons.check, 'قبول', () {
                                        stage.accept(v);
                                      }, active: true),
                                    ]),
                              ),
                          ]),
                ]),
              ),
            ]);
          },
        ),
      ),
    );
  }
}
