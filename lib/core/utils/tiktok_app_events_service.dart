import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Wraps the official TikTok App Events (Business) Android SDK.
///
/// The SDK is started natively in MainApplication.kt, before Flutter, so app
/// installs (InstallApp) and launches (LaunchAPP) are logged automatically.
/// This service sends in-app events through a platform channel to MainActivity.kt.
///
/// Analytics must never take the app down, so every call swallows its errors.
class TikTokAppEventsService {
  TikTokAppEventsService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'sa.mediaalacarte/tiktok_app_events';

  // TikTok standard event names.
  static const eventRegistration = 'Registration';
  static const eventPurchase = 'Purchase';

  final MethodChannel _channel;

  bool get _isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Logs any event. Property values must be String, num or bool.
  Future<bool> trackEvent(String name, {Map<String, Object>? properties}) {
    return _invoke('trackEvent', {'name': name, 'properties': properties});
  }

  Future<bool> trackRegistration({String? method}) {
    return trackEvent(
      eventRegistration,
      properties: {'registration_method': ?method},
    );
  }

  /// [currency] is an ISO 4217 code, e.g. 'SAR'.
  Future<bool> trackPurchase({
    required double value,
    required String currency,
    Map<String, Object>? properties,
  }) {
    return trackEvent(
      eventPurchase,
      properties: {...?properties, 'value': value, 'currency': currency},
    );
  }

  /// Sends queued events now instead of waiting for the SDK's next batch.
  Future<bool> flush() => _invoke('flush');

  Future<bool> _invoke(String method, [Map<String, Object?>? args]) async {
    if (!_isSupported) return false;
    try {
      await _channel.invokeMethod<void>(method, args);
      return true;
    } catch (e) {
      debugPrint('TikTokAppEventsService.$method failed: $e');
      return false;
    }
  }
}
