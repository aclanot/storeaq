import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../models/deal.dart';
import '../models/retailer.dart';
import '../utils/formatters.dart';

class DealCard extends StatelessWidget {
  const DealCard({
    super.key,
    required this.deal,
    required this.retailer,
    required this.isFavorite,
    required this.onFavorite,
    required this.onOpen,
    this.storeLabel,
  });

  final Deal deal;
  final Retailer retailer;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onOpen;
  final String? storeLabel;

  @override
  Widget build(BuildContext context) {
    final imageUrl = deal.imageUrl(retailer);
    return Card(
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 92,
                  height: 92,
                  child: imageUrl == null
                      ? const _ImagePlaceholder()
                      : CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => const _ImagePlaceholder(),
                          errorWidget: (_, __, ___) =>
                              const _ImagePlaceholder(),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            deal.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        IconButton(
                          onPressed: onFavorite,
                          tooltip:
                              isFavorite ? 'Remove favorite' : 'Save favorite',
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                          ),
                        ),
                      ],
                    ),
                    if (storeLabel != null)
                      Text(
                        storeLabel!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    if (deal.category.isNotEmpty)
                      Text(
                        deal.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          moneyLabel(deal.currentPrice),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        if (deal.originalPrice != null)
                          Text(
                            moneyLabel(deal.originalPrice),
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      decoration: TextDecoration.lineThrough,
                                    ),
                          ),
                        if (deal.discountPercent > 0)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text('${deal.discountPercent.round()}% off'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (deal.stock != null)
                          _MetaChip('Stock ${deal.stock}'),
                        if (deal.aisle.isNotEmpty)
                          _MetaChip('Aisle ${deal.aisle}'),
                        if (deal.sizes.isNotEmpty)
                          _MetaChip('Sizes ${deal.sizes.take(4).join(', ')}'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(label, style: Theme.of(context).textTheme.bodySmall);
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: colors.onSurfaceVariant,
      ),
    );
  }
}
