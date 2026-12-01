import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/i18n/locale_provider.dart';
import '../core/theme/app_theme.dart';
import '../data/laayoune_directory.dart';
import '../models/listing_model.dart';
import '../providers/app_config_provider.dart';
import '../providers/shortlist_provider.dart';

class ServiceCard extends StatelessWidget {
  final ListingItem item;
  final VoidCallback onTap;

  const ServiceCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final shortlist = context.watch<ShortlistProvider>();
    final config = context.watch<AppConfigProvider>();
    final isSaved = shortlist.isSaved(item.id);

    final inspiration = LaayouneDirectory.weddingInspiration[item.id];
    final resolvedImage = (item.image != null && item.image!.isNotEmpty)
        ? config.apiClient.resolveMediaUrl(item.image)
        : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (resolvedImage != null)
                    Image.network(
                      resolvedImage,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Image.asset(
                        inspiration?.assetPath ??
                            LaayouneDirectory.fallbackImageForCategory(item.category),
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    Image.asset(
                      inspiration?.assetPath ??
                          LaayouneDirectory.fallbackImageForCategory(item.category),
                      fit: BoxFit.cover,
                    ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Wrap(
                      spacing: 6,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            loc.t(item.category),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.forest,
                            ),
                          ),
                        ),
                        if (item.discount != null && item.discount!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.danger,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              item.discount!,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => shortlist.toggle(item),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            isSaved ? Icons.favorite : Icons.favorite_border,
                            size: 18,
                            color: isSaved ? AppColors.danger : AppColors.forest,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (inspiration != null && resolvedImage == null)
                    Positioned(
                      bottom: 8,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          loc.t('Inspiration photo'),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.displayStyle(
                      loc.locale,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 15, color: AppColors.muted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.address != null && item.address!.isNotEmpty
                              ? '${item.city} · ${item.address}'
                              : item.city,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (item.price != null)
                        Text(
                          loc.formatMoney(item.price!),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.forest,
                          ),
                        )
                      else
                        Text(
                          loc.t('Quote on request'),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                      if (item.rating != null && item.rating! > 0)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, size: 15, color: AppColors.gold),
                            const SizedBox(width: 3),
                            Text(
                              '${item.rating!.toStringAsFixed(1)} (${item.reviewCount ?? 0})',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                          ],
                        )
                      else if (item.checkedAt != null)
                        Text(
                          item.sourceName ?? 'Public listing',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.muted,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
