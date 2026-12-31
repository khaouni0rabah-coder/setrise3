import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/live_models.dart';

/// عقد الجلسة الحقيقي. استبدله بمزود RTC (Agora/LiveKit/Stream…) بعد فحص lockfile.
/// التنفيذ المحلي معاينة صادقة ولا يدّعي بثاً شبكياً.
abstract class LiveSessionEngine {
  Future<PermissionState> requestPermissions();
  Future<void> connect();
  Future<void> disconnect();
}
class LocalLiveSessionEngine implements LiveSessionEngine {
  @override Future<PermissionState> requestPermissions() async => PermissionState.granted; // معاينة؛ يتطلب إذناً حقيقياً عند الربط
  @override Future<void> connect() async {}
  @override Future<void> disconnect() async {}
}
final liveSessionEngineProvider = Provider<LiveSessionEngine>((_) => LocalLiveSessionEngine());
