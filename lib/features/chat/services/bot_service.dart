import '../models/bot_model.dart';
import '../data/mock_bots.dart';

/// Bot catalogue is local preview data. No AI/chat provider is configured.
class BotService {
  final Map<String, BotModel> _bots = {for (final bot in mockBots) bot.id: bot};

  bool get isConfigured => false;
  bool get isPreviewData => true;

  Future<String> getReply(String message) async {
    throw UnsupportedError(
      'ردود البوت غير متاحة؛ لم يتم ربط مزود ذكاء اصطناعي أو خادم محادثة.',
    );
  }

  List<BotModel> getAvailableBots() => _bots.values.toList(growable: false);
}
