import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Path to the most recently exported video, consumed by the app's import flow.
/// A null value means no export is waiting to be imported.
final pendingImportProvider = StateProvider<String?>((ref) => null);
