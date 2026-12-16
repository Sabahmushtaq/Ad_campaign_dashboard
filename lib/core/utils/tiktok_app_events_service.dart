import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One product or item in a TikTok contents event (TTContentParams).
class TikTokContent {
  const TikTokContent({
    this.contentId,
    this.contentName,
    this.contentCategory,
    this.brand,
    this.price,
    this.quantity,
  });

  /// ID of the item in your system.
  final String? contentId;
  final String? contentName;
  final String? contentCategory;
  final String? brand;
  final double? price;
  final int? quantity;

  Map<String, Object> toMap() => {
        'contentId': ?contentId,
        'contentName': ?contentName,
        'contentCategory': ?contentCategory,
        'brand': ?brand,
        'price': ?price,
        'quantity': ?quantity,
      };
}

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

  // TikTok standard event names, for trackEvent.
  static const eventRegistration = 'Registration';

  final MethodChannel _channel;

  bool get _isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  // ---------------------------------------------------------------------------
  // User identity
  // ---------------------------------------------------------------------------

  /// Call whenever the user info changes: after login, after sign-up, and when
  /// the app reopens with a remembered user. When the profile changes, call
  /// [logout] first, then [identify] again.
  Future<bool> identify({
    String? externalId,
    String? externalUserName,
    String? phoneNumber,
    String? email,
  }) {
    return _invoke('identify', {
      'externalId': externalId,
      'externalUserName': externalUserName,
      'phoneNumber': phoneNumber,
      'email': email,
    });
  }

  /// Call when the user logs out.
  Future<bool> logout() => _invoke('logout');

  // ---------------------------------------------------------------------------
  // Events
  // ---------------------------------------------------------------------------

  /// Logs any event by name. Property values must be String, num or bool.
  Future<bool> trackEvent(String name, {Map<String, Object>? properties}) {
    return _invoke('trackEvent', {'name': name, 'properties': properties});
  }

  Future<bool> trackRegistration({String? method}) {
    return trackEvent(
      eventRegistration,
      properties: {'registration_method': ?method},
    );
  }

  Future<bool> trackAddPaymentInfo() => _standard('ADD_PAYMENT_INFO');

  Future<bool> trackRate() => _standard('RATE');

  /// The SDK already logs launches automatically. Calling this as well counts
  /// a launch twice, so use it for testing only.
  Future<bool> trackLaunchApp() => _standard('LAUNCH_APP');

  Future<bool> trackViewContent({
    String? description,
    String? currency,
    double? value,
    String? contentType,
    List<TikTokContent> contents = const [],
  }) =>
      _contents('view_content', description, currency, value, contentType, contents);

  Future<bool> trackAddToCart({
    String? description,
    String? currency,
    double? value,
    String? contentType,
    List<TikTokContent> contents = const [],
  }) =>
      _contents('add_to_cart', description, currency, value, contentType, contents);

  Future<bool> trackAddToWishlist({
    String? description,
    String? currency,
    double? value,
    String? contentType,
    List<TikTokContent> contents = const [],
  }) =>
      _contents('add_to_wishlist', description, currency, value, contentType, contents);

  Future<bool> trackCheckout({
    String? description,
    String? currency,
    double? value,
    String? contentType,
    List<TikTokContent> contents = const [],
  }) =>
      _contents('checkout', description, currency, value, contentType, contents);

  /// [currency] is an ISO 4217 code, e.g. 'SAR'.
  Future<bool> trackPurchase({
    required double value,
    required String currency,
    String? description,
    String? contentType,
    List<TikTokContent> contents = const [],
  }) =>
      _contents('purchase', description, currency, value, contentType, contents);

  /// Sends queued events now instead of waiting for the SDK's next batch.
  Future<bool> flush() => _invoke('flush');

  // ---------------------------------------------------------------------------

  Future<bool> _standard(String eventName) {
    return _invoke('trackStandardEvent', {'name': eventName});
  }

  Future<bool> _contents(
    String type,
    String? description,
    String? currency,
    double? value,
    String? contentType,
    List<TikTokContent> contents,
  ) {
    return _invoke('trackContentsEvent', {
      'type': type,
      'description': description,
      'currency': currency,
      'value': value,
      'contentType': contentType,
      'contents': [for (final c in contents) c.toMap()],
    });
  }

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
