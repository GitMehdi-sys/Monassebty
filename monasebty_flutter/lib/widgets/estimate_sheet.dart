import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/i18n/locale_provider.dart';
import '../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/estimate_provider.dart';

class EstimateSheet extends StatelessWidget {
  final VoidCallback onRequireSignIn;
  final VoidCallback onConvertedToBookings;

  const EstimateSheet({
    super.key,
    required this.onRequireSignIn,
    required this.onConvertedToBookings,
  });

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onRequireSignIn,
    required VoidCallback onConvertedToBookings,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.85,
        child: EstimateSheet(
          onRequireSignIn: onRequireSignIn,
          onConvertedToBookings: onConvertedToBookings,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final auth = context.watch<AuthProvider>();
    final estimate = context.watch<EstimateProvider>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.t('Wedding Estimate'),
                        style: AppTheme.displayStyle(loc.locale, fontSize: 28),
                      ),
                      Text(
                        '${estimate.itemCount} ${loc.t('items')}',
                        style: const TextStyle(color: AppColors.muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(height: 24),
            if (!auth.isAuthenticated)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.calculate_outlined, size: 48, color: AppColors.forest),
                      const SizedBox(height: 12),
                      Text(
                        loc.t('Sign in to save your wedding budget estimate'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        loc.t('Your estimate syncs with your Monasebty account and can be converted directly into bookings.'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          onRequireSignIn();
                        },
                        child: Text(loc.t('Sign In')),
                      ),
                    ],
                  ),
                ),
              )
            else if (estimate.loading && estimate.items.isEmpty)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (estimate.items.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    loc.t('Your estimate is currently empty. Add services or wedding cards to calculate your budget.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
              )
            else ...[
              Expanded(
                child: ListView.separated(
                  itemCount: estimate.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = estimate.items[index];
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  [
                                    if (item.subtitle != null) item.subtitle!,
                                    'Qty: ${item.quantity}',
                                  ].join(' · '),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            loc.formatMoney(item.subtotal),
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.forest,
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton(
                            onPressed: estimate.loading
                                ? null
                                : () => estimate.removeItem(item),
                            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    loc.t('Estimated Total'),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    loc.formatMoney(estimate.totalCost),
                    style: AppTheme.displayStyle(
                      loc.locale,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppColors.forest,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: estimate.loading
                          ? null
                          : () async {
                              final ok = await estimate.clearEstimate();
                              if (ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Estimation cleared.')),
                                );
                              }
                            },
                      child: Text(loc.t('Clear')),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: estimate.loading
                          ? null
                          : () => _handleConvert(context, estimate),
                      icon: const Icon(Icons.event_available, size: 18),
                      label: Text(loc.t('Convert to Bookings')),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _handleConvert(BuildContext context, EstimateProvider estimate) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 730)),
    );
    if (picked == null || !context.mounted) return;
    final bookings = await estimate.convertToBookings(picked.toIso8601String());
    if (!context.mounted) return;
    if (bookings != null) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Created ${bookings.length} booking request(s)!'),
        ),
      );
      onConvertedToBookings();
    } else if (estimate.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.danger,
          content: Text(estimate.error!),
        ),
      );
    }
  }
}
