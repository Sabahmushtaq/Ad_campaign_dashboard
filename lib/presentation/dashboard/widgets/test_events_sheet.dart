import 'package:flutter/material.dart';
import '../../../core/utils/meta_app_events_service.dart';
import '../../../core/utils/tiktok_app_events_service.dart';
import '../../../injection_container.dart';

/// TEST ONLY: buttons that fire dummy events so they can be checked in Meta
/// Events Manager > Test events and TikTok Events Manager > Test Events.
/// Remove before going live, or replace with calls from the real
/// registration, payment and campaign flows.
class TestEventsSheet extends StatelessWidget {
  const TestEventsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const TestEventsSheet(),
    );
  }

  // Dummy data for the TikTok buttons.
  static const _testCurrency = 'SAR';
  static const _testContentType = 'campaign_package';
  static const _testItem = TikTokContent(
    contentId: 'campaign_pkg_basic',
    contentName: 'Basic Campaign Package',
    contentCategory: 'advertising',
    brand: 'Media Alacarte',
    price: 99.0,
    quantity: 1,
  );

  /// Fires the same event on Meta and TikTok.
  Future<void> _log(
    BuildContext context,
    String label, {
    required Future<bool> Function(MetaAppEventsService) meta,
    required Future<bool> Function(TikTokAppEventsService) tiktok,
  }) async {
    final metaService = sl<MetaAppEventsService>();
    final tiktokService = sl<TikTokAppEventsService>();
    final messenger = ScaffoldMessenger.of(context);
    // Close the sheet first so the result snackbar is visible.
    Navigator.of(context).pop();

    final results = await Future.wait([meta(metaService), tiktok(tiktokService)]);
    final metaOk = results[0];
    final tiktokOk = results[1];
    await Future.wait([
      if (metaOk) metaService.flush(),
      if (tiktokOk) tiktokService.flush(),
    ]);

    messenger.showSnackBar(
      SnackBar(
        content: Text('$label · Meta: ${_status(metaOk)} · TikTok: ${_status(tiktokOk)}'),
      ),
    );
  }

  /// Fires an event on TikTok only.
  Future<void> _logTikTok(
    BuildContext context,
    String label,
    Future<bool> Function(TikTokAppEventsService) tiktok,
  ) async {
    final tiktokService = sl<TikTokAppEventsService>();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();

    final ok = await tiktok(tiktokService);
    if (ok) await tiktokService.flush();

    messenger.showSnackBar(
      SnackBar(content: Text('$label · TikTok: ${_status(ok)}')),
    );
  }

  static String _status(bool ok) => ok ? 'sent' : 'failed';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget button(IconData icon, String text, VoidCallback onPressed) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: FilledButton.icon(
          icon: Icon(icon),
          label: Text(text),
          onPressed: onPressed,
        ),
      );
    }

    Widget tiktokButton(
      IconData icon,
      String label,
      Future<bool> Function(TikTokAppEventsService) action,
    ) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: OutlinedButton.icon(
          icon: Icon(icon),
          label: Text(label),
          onPressed: () => _logTikTok(context, label, action),
        ),
      );
    }

    Widget sectionTitle(String text) => Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 12),
          child: Text(text, style: theme.textTheme.titleMedium),
        );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Test events', style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Each button fires a dummy event. Check Test events in '
                'Meta Events Manager and TikTok Events Manager.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),

              // ---------------- Meta + TikTok ----------------
              sectionTitle('Meta + TikTok'),
              button(
                Icons.person_add_alt_1,
                'Log Complete Registration',
                () => _log(
                  context,
                  'Registration',
                  meta: (s) => s.logCompleteRegistration(method: 'test_button'),
                  tiktok: (s) => s.trackRegistration(method: 'test_button'),
                ),
              ),
              button(
                Icons.shopping_cart_checkout,
                'Log Purchase (SAR 99.00)',
                () => _log(
                  context,
                  'Purchase',
                  meta: (s) => s.logPurchase(
                    amount: 99.0,
                    currency: _testCurrency,
                    parameters: {'fb_content_type': 'test_purchase'},
                  ),
                  tiktok: (s) => s.trackPurchase(
                    value: 99.0,
                    currency: _testCurrency,
                    description: 'Test purchase',
                    contentType: _testContentType,
                    contents: const [_testItem],
                  ),
                ),
              ),
              button(Icons.add_circle_outline, 'Log campaign_created', () {
                final params = <String, Object>{
                  'campaign_id': 'test_${DateTime.now().millisecondsSinceEpoch}',
                  'channel': 'social',
                  'objective': 'app_promotion',
                  'budget': 5000,
                  'currency': _testCurrency,
                  'source': 'test_button',
                };
                _log(
                  context,
                  'campaign_created',
                  meta: (s) => s.logEvent('campaign_created', parameters: params),
                  tiktok: (s) => s.trackEvent('campaign_created', properties: params),
                );
              }),

              // ---------------- TikTok only ----------------
              sectionTitle('TikTok only'),
              tiktokButton(
                Icons.badge_outlined,
                'Identify (test user)',
                (s) => s.identify(
                  externalId: 'test_user_001',
                  externalUserName: 'Test User',
                  phoneNumber: '+966500000000',
                  email: 'test@example.com',
                ),
              ),
              tiktokButton(Icons.logout, 'Logout', (s) => s.logout()),
              tiktokButton(
                Icons.credit_card,
                'Add Payment Info',
                (s) => s.trackAddPaymentInfo(),
              ),
              tiktokButton(
                Icons.point_of_sale,
                'Checkout (SAR 99.00)',
                (s) => s.trackCheckout(
                  description: 'Test checkout',
                  currency: _testCurrency,
                  value: 99.0,
                  contentType: _testContentType,
                  contents: const [_testItem],
                ),
              ),
              tiktokButton(
                Icons.add_shopping_cart,
                'Add to Cart (SAR 99.00)',
                (s) => s.trackAddToCart(
                  description: 'Test add to cart',
                  currency: _testCurrency,
                  value: 99.0,
                  contentType: _testContentType,
                  contents: const [_testItem],
                ),
              ),
              tiktokButton(
                Icons.visibility_outlined,
                'View Content',
                (s) => s.trackViewContent(
                  description: 'Test view content',
                  currency: _testCurrency,
                  value: 99.0,
                  contentType: _testContentType,
                  contents: const [_testItem],
                ),
              ),
              tiktokButton(
                Icons.favorite_border,
                'Add to Wishlist',
                (s) => s.trackAddToWishlist(
                  description: 'Test add to wishlist',
                  currency: _testCurrency,
                  value: 99.0,
                  contentType: _testContentType,
                  contents: const [_testItem],
                ),
              ),
              tiktokButton(
                Icons.rocket_launch_outlined,
                'Launch App (test only)',
                (s) => s.trackLaunchApp(),
              ),
              tiktokButton(Icons.star_outline, 'Rate', (s) => s.trackRate()),
            ],
          ),
        ),
      ),
    );
  }
}
