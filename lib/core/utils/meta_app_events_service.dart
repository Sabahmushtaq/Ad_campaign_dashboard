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
  Future<bool> logEvent(String name, {Map<String, Object>? parameters}) {
    return _guard(
      'logEvent($name)',
      () => _appEvents.logEvent(name: name, parameters: parameters),
    );
  }

  /// Standard event `fb_mobile_complete_registration` (Meta: CompleteRegistration).
  Future<bool> logCompleteRegistration({String? method}) {
    return _guard(
      'logCompleteRegistration',
      () => _appEvents.logCompletedRegistration(registrationMethod: method),
    );
  }

  /// Standard event `fb_mobile_purchase` (Meta: Purchase), with value and
  /// currency (ISO 4217, e.g. 'SAR'). Used by value optimization.
  Future<bool> logPurchase({
    required double amount,
    required String currency,
    Map<String, Object>? parameters,
  }) {
    return _guard(
      'logPurchase',
      () => _appEvents.logPurchase(
        amount: amount,
        currency: currency,
        parameters: parameters,
      ),
    );
  }

  /// Sends queued events now instead of waiting for the SDK's next batch.
  Future<bool> flush() => _guard('flush', _appEvents.flush);

  Future<bool> _guard(String label, Future<void> Function() action) async {
    try {
      await action();
      return true;
    } catch (e) {
      debugPrint('MetaAppEventsService.$label failed: $e');
      return false;
    }
  }
}
