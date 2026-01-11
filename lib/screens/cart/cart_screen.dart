import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/empty_state.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart'),
        actions: [
          Consumer<CartProvider>(
            builder: (context, cartProvider, _) {
              if (cartProvider.isEmpty) return const SizedBox.shrink();

              return TextButton(
                onPressed: () {
                  _showClearCartDialog(context, cartProvider);
                },
                child: const Text('Clear'),
              );
            },
          ),
        ],
      ),
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, _) {
          if (cartProvider.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Your cart is empty',
              message: 'Add items to your cart to get started.',
              action: AppButton(
                text: 'Browse Restaurants',
                onPressed: () {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/home',
                    (route) => false,
                  );
                },
              ),
            );
          }

          return Column(
            children: [
              // Restaurant Info
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                // ignore: deprecated_member_use
                color: AppColors.primary.withOpacity(0.1),
                child: Text(
                  'Items from ${cartProvider.restaurantName}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),

              // Cart Items
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: cartProvider.items.length,
                  itemBuilder: (context, index) {
                    final item = cartProvider.items[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            // Image
                            if (item.menuItem.imageUrl != null)
                              ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(AppSpacing.sm),
                                child: CachedNetworkImage(
                                  imageUrl: item.menuItem.imageUrl!,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                ),
                              ),

                            const SizedBox(width: AppSpacing.md),

                            // Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.menuItem.name,
                                    style:
                                        Theme.of(context).textTheme.titleSmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${AppConstants.currencySymbol}${item.menuItem.price.toStringAsFixed(2)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: AppColors.primary,
                                        ),
                                  ),
                                  if (item.notes != null) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Note: ${item.notes}',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            // Quantity Controls
                            Column(
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: () {
                                        if (item.quantity > 1) {
                                          cartProvider.updateQuantity(
                                            item.menuItem.id,
                                            item.quantity - 1,
                                          );
                                        } else {
                                          cartProvider
                                              .removeItem(item.menuItem.id);
                                        }
                                      },
                                      icon: Icon(
                                        item.quantity > 1
                                            ? Icons.remove_circle_outline
                                            : Icons.delete_outline,
                                      ),
                                      iconSize: 24,
                                    ),
                                    Text(
                                      '${item.quantity}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        cartProvider.updateQuantity(
                                          item.menuItem.id,
                                          item.quantity + 1,
                                        );
                                      },
                                      icon:
                                          const Icon(Icons.add_circle_outline),
                                      iconSize: 24,
                                      color: AppColors.primary,
                                    ),
                                  ],
                                ),
                                Text(
                                  '${AppConstants.currencySymbol}${item.totalPrice.toStringAsFixed(2)}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Summary
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  boxShadow: [
                    BoxShadow(
                      // ignore: deprecated_member_use
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      _buildSummaryRow(
                        context,
                        'Subtotal',
                        '${AppConstants.currencySymbol}${cartProvider.subTotal.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      _buildSummaryRow(
                        context,
                        'Delivery Fee',
                        '${AppConstants.currencySymbol}${cartProvider.deliveryFee.toStringAsFixed(2)}',
                      ),
                      const Divider(height: AppSpacing.lg),
                      _buildSummaryRow(
                        context,
                        'Total',
                        '${AppConstants.currencySymbol}${cartProvider.total.toStringAsFixed(2)}',
                        isTotal: true,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppButton(
                        text: 'Proceed to Checkout',
                        onPressed: () {
                          Navigator.of(context).pushNamed('/address-select');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value, {
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? Theme.of(context).textTheme.titleLarge
              : Theme.of(context).textTheme.bodyLarge,
        ),
        Text(
          value,
          style: isTotal
              ? Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  )
              : Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    );
  }

  void _showClearCartDialog(BuildContext context, CartProvider cartProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cart'),
        content: const Text(
            'Are you sure you want to clear all items from your cart?',),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              cartProvider.clear();
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
