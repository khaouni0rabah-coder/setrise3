import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:super_player/super_player.dart';
import 'package:tavmagic_cut_flutter/message/tavmagic_uikit_messages.dart';
import 'package:tavmagic_cut_flutter/tavmgic_cut_kit_flutter.dart';

import '../config/tencent_license_config.dart';

enum TencentLicenseStatus { idle, checking, ready, failed }

@immutable
class TencentLicenseState {
  const TencentLicenseState._(this.status, [this.code, this.message]);

  const TencentLicenseState.idle() : this._(TencentLicenseStatus.idle);
  const TencentLicenseState.checking() : this._(TencentLicenseStatus.checking);
  const TencentLicenseState.ready() : this._(TencentLicenseStatus.ready);
  const TencentLicenseState.failed(int code, String message)
      : this._(TencentLicenseStatus.failed, code, message);

  final TencentLicenseStatus status;
  final int? code;
  final String? message;

  bool get isReady => status == TencentLicenseStatus.ready;
}

/// Activates the Tencent license. The editor must not be opened before
/// [ensureActivated] reports a ready state.
///
/// The activation calls mirror Tencent's official example app:
/// SuperPlayerPlugin.setGlobalLicense, SuperPlayerPlugin.setLicenseFlexibleValid
/// and FTAVMagicKitBase.instance.setLicense, all with the same URL and key.
///
/// The plugin's own FTAVMagicKitBase never registers a handler for the license
/// result, and it stores its listener only after awaiting the native call. So
/// this service registers its own FTAVMagicBaseEvent handler and does not pass a
/// listener to setLicense.
class TencentLicenseService implements FTAVMagicBaseEvent {
  TencentLicenseService._();

  static final TencentLicenseService instance = TencentLicenseService._();

  // Codes produced by this app, not by Tencent.
  static const int errorUnsupportedPlatform = -1000;
  static const int errorNotConfigured = -1001;
  static const int errorTimeout = -1002;
  static const int errorException = -1003;

  static const Duration _timeout = Duration(seconds: 30);

  final ValueNotifier<TencentLicenseState> state =
      ValueNotifier<TencentLicenseState>(const TencentLicenseState.idle());

  Completer<TencentLicenseState>? _pending;
  bool _handlerRegistered = false;

  bool get isReady => state.value.isReady;

  /// Returns immediately when already active, joins a running check, or starts
  /// a new one (also used to retry after a failure).
  Future<TencentLicenseState> ensureActivated() {
    if (isReady) return Future<TencentLicenseState>.value(state.value);
    final pending = _pending;
    if (pending != null) return pending.future;
    return _activate();
  }

  Future<TencentLicenseState> _activate() async {
    if (!Platform.isAndroid) {
      return _finish(const TencentLicenseState.failed(
        errorUnsupportedPlatform,
        'The Tencent editor is only set up for Android.',
      ));
    }
    if (!TencentLicenseConfig.isConfigured) {
      return _finish(const TencentLicenseState.failed(
        errorNotConfigured,
        'Tencent license is not configured. Build the app with '
        'TENCENT_LICENSE_URL and TENCENT_LICENSE_KEY.',
      ));
    }

    final completer = Completer<TencentLicenseState>();
    _pending = completer;
    state.value = const TencentLicenseState.checking();

    if (!_handlerRegistered) {
      FTAVMagicBaseEvent.setUp(this);
      _handlerRegistered = true;
    }

    try {
      SuperPlayerPlugin.setGlobalLicense(
        TencentLicenseConfig.licenseUrl,
        TencentLicenseConfig.licenseKey,
      );
      SuperPlayerPlugin.setLicenseFlexibleValid(true);
      await FTAVMagicKitBase.instance.setLicense(
        TencentLicenseConfig.licenseUrl,
        TencentLicenseConfig.licenseKey,
      );
    } catch (e) {
      _finish(TencentLicenseState.failed(
        errorException,
        'License request failed: $e',
      ));
    }

    return completer.future.timeout(
      _timeout,
      onTimeout: () => _finish(const TencentLicenseState.failed(
        errorTimeout,
        'No answer from the Tencent license check. Check the connection and retry.',
      )),
    );
  }

  TencentLicenseState _finish(TencentLicenseState result) {
    state.value = result;
    final pending = _pending;
    _pending = null;
    if (pending != null && !pending.isCompleted) {
      pending.complete(result);
    }
    return result;
  }

  @override
  void onLicenseCheckFinish(int errorCode, String msg) {
    if (isReady && errorCode != 0) return; // keep an active license
    if (errorCode == 0) {
      _finish(const TencentLicenseState.ready());
    } else {
      _finish(TencentLicenseState.failed(errorCode, msg));
    }
  }
}
