import 'package:flutter/material.dart';
import '../../../core/utils/meta_app_events_service.dart';
import '../../../core/utils/tiktok_app_events_service.dart';
import '../../../injection_container.dart';

/// TEST ONLY: each button fires the same event on Meta and TikTok so it can be
/// checked in Meta Events Manager > Test events and TikTok Events Manager >
/// Test Events. Remove before going live, or replace with calls from the real
/// registration, payment and campaign flows.
class TestEventsSheet extends StatelessWidget {
  const TestEventsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const TestEventsSheet(),
    );
  }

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

    String status(bool ok) => ok ? 'sent' : 'failed';
    messenger.showSnackBar(
      SnackBar(
        content: Text('$label · Meta: ${status(metaOk)} · TikTok: ${status(tiktokOk)}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Meta & TikTok test events', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Each button fires a dummy event on both. Check Test events in '
              'Meta Events Manager and TikTok Events Manager.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Log Complete Registration'),
              onPressed: () => _log(
                context,
                'Registration',
                meta: (s) => s.logCompleteRegistration(method: 'test_button'),
                tiktok: (s) => s.trackRegistration(method: 'test_button'),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              icon: const Icon(Icons.shopping_cart_checkout),
              label: const Text('Log Purchase (SAR 99.00)'),
              onPressed: () => _log(
                context,
                'Purchase',
                meta: (s) => s.logPurchase(
                  amount: 99.0,
                  currency: 'SAR',
                  parameters: {'fb_content_type': 'test_purchase'},
                ),
                tiktok: (s) => s.trackPurchase(
                  value: 99.0,
                  currency: 'SAR',
                  properties: {'content_type': 'test_purchase'},
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Log campaign_created'),
              onPressed: () {
                final params = <String, Object>{
                  'campaign_id': 'test_${DateTime.now().millisecondsSinceEpoch}',
                  'channel': 'social',
                  'objective': 'app_promotion',
                  'budget': 5000,
                  'currency': 'SAR',
                  'source': 'test_button',
                };
                _log(
                  context,
                  'campaign_created',
                  meta: (s) => s.logEvent('campaign_created', parameters: params),
                  tiktok: (s) => s.trackEvent('campaign_created', properties: params),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
