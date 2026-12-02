/// مشاهد في غرفة البث (قائمة المشاهدين: ViewerListSheet).
class ViewerModel {
  final String id;
  final String userName;
  final String avatar;
  final bool isModerator;
  final bool isVip;

  ViewerModel({
    required this.id, required this.userName, required this.avatar,
    this.isModerator = false, this.isVip = false,
  });
}

/// بيانات تجريبية للمشاهدين.
final List<ViewerModel> mockViewers = [
  ViewerModel(id: 'v1', userName: 'ياسمين', avatar: '👩', isVip: true),
  ViewerModel(id: 'v2', userName: 'رامي', avatar: '🧑', isModerator: true),
  ViewerModel(id: 'v3', userName: 'هدى', avatar: '👧'),
  ViewerModel(id: 'v4', userName: 'طارق', avatar: '🧔', isVip: true),
  ViewerModel(id: 'v5', userName: 'مريم', avatar: '👩‍🦱'),
];
