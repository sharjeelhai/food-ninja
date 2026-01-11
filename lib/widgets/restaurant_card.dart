import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/restaurant_model.dart';
import '../core/constants/app_spacing.dart';
import '../core/constants/app_colors.dart';

class RestaurantCard extends StatelessWidget {
  final RestaurantModel restaurant;
  final VoidCallback onTap;

  const RestaurantCard({
    super.key,
    required this.restaurant,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppSpacing.cardRadius),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: restaurant.bannerUrl != null
                    ? CachedNetworkImage(
                        imageUrl: restaurant.bannerUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.borderLight,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.borderLight,
                          child: const Icon(Icons.restaurant),
                        ),
                      )
                    : Container(
                        color: AppColors.borderLight,
                        child: const Icon(Icons.restaurant, size: 48),
                      ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Text(
                    restaurant.name,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: AppSpacing.xs),

                  // Description or category
                  if (restaurant.description != null)
                    Text(
                      restaurant.description!,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                  const SizedBox(height: AppSpacing.sm),

                  // Info row
                  Row(
                    children: [
                      // Rating
                      const Icon(
                        Icons.star,
                        size: 16,
                        color: AppColors.rating,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        restaurant.rating.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),

                      const SizedBox(width: AppSpacing.md),

                      // ETA
                      const Icon(
                        Icons.access_time,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${restaurant.etaMins} mins',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),

                      const Spacer(),

                      // Status
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: restaurant.isOpen
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          restaurant.isOpen ? 'Open' : 'Closed',
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: restaurant.isOpen
                                        ? AppColors.success
                                        : AppColors.error,
                                  ),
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
