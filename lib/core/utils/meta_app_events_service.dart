import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:flutter/foundation.dart';

/// Wraps the Meta (Facebook) App Events SDK.
///
/// App installs and app launches (`fb_mobile_activate_app`) are logged by the
/// native SDK itself, driven by the meta-data in AndroidManifest.xml. This
/// service makes sure the SDK is started and gives the rest of the app one place
/// to log custom events.
///
/// Analytics must never take the app down, so every call swallows its errors.
class MetaAppEventsService {
  MetaAppEventsService({FacebookAppEvents? appEvents})
      : _appEvents = appEvents ?? FacebookAppEvents();

  final FacebookAppEvents _appEvents;

  Future<void> init() async {
    // Android only for now.
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    await _guard('init', () async {
      await _appEvents.initializeSdk();
      await _appEvents.setAutoLogAppEventsEnabled(true);
      if (kDebugMode) {
        await _appEvents.setDebugLoggingEnabled(true);
      }
    });
  }

  /// Logs a custom event. Parameter values must be String, num or bool.
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) {
    return _guard(
      'logEvent($name)',
      () => _appEvents.logEvent(name: name, parameters: parameters),
    );
  }

  Future<void> _guard(String label, Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('MetaAppEventsService.$label failed: $e');
    }
  }
}
