import 'package:flutter/material.dart';
import '../../../core/utils/meta_app_events_service.dart';
import '../../../injection_container.dart';

/// TEST ONLY: buttons that fire Meta standard events so they can be checked in
/// Meta Events Manager > Test events. Remove before going live, or replace with
/// calls from the real registration and payment flows.
class MetaTestEventsSheet extends StatelessWidget {
  const MetaTestEventsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const MetaTestEventsSheet(),
    );
  }

  Future<void> _log(
    BuildContext context,
    String label,
    Future<bool> Function(MetaAppEventsService) send,
  ) async {
    final service = sl<MetaAppEventsService>();
    final messenger = ScaffoldMessenger.of(context);
    // Close the sheet first so the result snackbar is visible.
    Navigator.of(context).pop();
    final ok = await send(service);
    if (ok) await service.flush();
    messenger.showSnackBar(
      SnackBar(content: Text(ok ? '$label event sent to Meta' : '$label event failed')),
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
            Text('Meta test events', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Fires dummy events. Check them in Events Manager > Test events.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Log Complete Registration'),
              onPressed: () => _log(
                context,
                'Complete Registration',
                (s) => s.logCompleteRegistration(method: 'test_button'),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              icon: const Icon(Icons.shopping_cart_checkout),
              label: const Text('Log Purchase (SAR 99.00)'),
              onPressed: () => _log(
                context,
                'Purchase',
                (s) => s.logPurchase(
                  amount: 99.0,
                  currency: 'SAR',
                  parameters: {'fb_content_type': 'test_purchase'},
                ),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Log campaign_created'),
              onPressed: () => _log(
                context,
                'campaign_created',
                (s) => s.logEvent(
                  'campaign_created',
                  parameters: {
                    'campaign_id': 'test_${DateTime.now().millisecondsSinceEpoch}',
                    'channel': 'social',
                    'objective': 'app_promotion',
                    'budget': 5000,
                    'currency': 'SAR',
                    'source': 'test_button',
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
