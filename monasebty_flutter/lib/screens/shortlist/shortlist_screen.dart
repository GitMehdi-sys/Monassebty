import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/i18n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/listing_model.dart';
import '../../providers/shortlist_provider.dart';
import '../../widgets/service_card.dart';
import '../../widgets/status_badge.dart';

class ShortlistScreen extends StatelessWidget {
  final void Function(ListingItem item) onOpenItem;
  final VoidCallback onExplore;

  const ShortlistScreen({
    super.key,
    required this.onOpenItem,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final shortlist = context.watch<ShortlistProvider>();
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 900;
    final cols = width >= 1080 ? 3 : width >= 640 ? 2 : 1;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 16, vertical: 20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.t('Saved Shortlist'),
                        style: AppTheme.displayStyle(loc.locale, fontSize: isWide ? 38 : 30),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        loc.t('Keep a copy of your favourites and their public contact details.'),
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                if (shortlist.items.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          final summary = shortlist.items
                              .map((i) =>
                                  '${i.title} (${i.category}) — ${i.city}${i.phone != null ? ' · ${i.phone}' : ''}')
                              .join('\n');
                          Clipboard.setData(ClipboardData(text: summary));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Shortlist copied to clipboard.')),
                          );
                        },
                        icon: const Icon(Icons.copy, size: 17),
                        label: Text(loc.t('Copy list')),
                      ),
                      TextButton(
                        onPressed: () => shortlist.clear(),
                        child: Text(loc.t('Clear')),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 22),
            if (shortlist.items.isEmpty)
              EmptyStateCard(
                icon: Icons.favorite_border,
                title: loc.t('No saved favourites yet'),
                subtitle: loc.t('Tap the heart icon on any wedding venue, service, or card to save it here.'),
                actionLabel: loc.t('Explore vendors'),
                onAction: onExplore,
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: shortlist.items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  mainAxisExtent: 325,
                ),
                itemBuilder: (_, index) {
                  final item = shortlist.items[index];
                  return ServiceCard(
                    item: item,
                    onTap: () => onOpenItem(item),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
