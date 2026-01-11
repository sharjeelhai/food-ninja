import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/restaurant_model.dart';
import '../../providers/restaurant_provider.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/menu_item_card.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';

class RestaurantScreen extends StatefulWidget {
  final RestaurantModel restaurant;

  const RestaurantScreen({
    super.key,
    required this.restaurant,
  });

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> {
  String? _selectedCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RestaurantProvider>().fetchMenuItems(widget.restaurant.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: widget.restaurant.bannerUrl != null
                  ? CachedNetworkImage(
                      imageUrl: widget.restaurant.bannerUrl!,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      color: AppColors.borderLight,
                      child: const Icon(Icons.restaurant, size: 80),
                    ),
            ),
            actions: [
              // Cart Icon
              Consumer<CartProvider>(
                builder: (context, cartProvider, _) {
                  return Stack(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.shopping_cart_outlined),
                        onPressed: () {
                          Navigator.of(context).pushNamed('/cart');
                        },
                      ),
                      if (cartProvider.itemCount > 0)
                        Positioned(
                          right: 8,
                          top: 8,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.error,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              '${cartProvider.itemCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),

          // Restaurant Info
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Text(
                    widget.restaurant.name,
                    style: Theme.of(context).textTheme.displayMedium,
                  ),

                  const SizedBox(height: AppSpacing.sm),

                  // Description
                  if (widget.restaurant.description != null)
                    Text(
                      widget.restaurant.description!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),

                  const SizedBox(height: AppSpacing.md),

                  // Info Row
                  Row(
                    children: [
                      // Rating
                      const Icon(Icons.star, color: AppColors.rating, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        widget.restaurant.rating.toStringAsFixed(1),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),

                      const SizedBox(width: AppSpacing.lg),

                      // ETA
                      const Icon(Icons.access_time, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.restaurant.etaMins} mins',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),

                      const SizedBox(width: AppSpacing.lg),

                      // Delivery Fee
                      const Icon(Icons.delivery_dining, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        '${AppConstants.currencySymbol}${widget.restaurant.deliveryFee.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.md),
                  const Divider(),
                ],
              ),
            ),
          ),

          // Category Filter
          Consumer<RestaurantProvider>(
            builder: (context, provider, _) {
              final categories = provider.categories;
              if (categories.isEmpty) return const SliverToBoxAdapter();

              return SliverToBoxAdapter(
                child: SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                    itemCount: categories.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: FilterChip(
                            label: const Text('All'),
                            selected: _selectedCategory == null,
                            onSelected: (selected) {
                              setState(() {
                                _selectedCategory = null;
                              });
                            },
                          ),
                        );
                      }

                      final category = categories[index - 1];
                      return Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.sm),
                        child: FilterChip(
                          label: Text(category),
                          selected: _selectedCategory == category,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = selected ? category : null;
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),

          // Menu Items
          Consumer<RestaurantProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const SliverFillRemaining(
                  child: LoadingIndicator(message: 'Loading menu... '),
                );
              }

              if (provider.errorMessage != null) {
                return SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.error_outline,
                    title: 'Error',
                    message: provider.errorMessage,
                    action: ElevatedButton(
                      onPressed: () =>
                          provider.fetchMenuItems(widget.restaurant.id),
                      child: const Text('Retry'),
                    ),
                  ),
                );
              }

              final menuItems = _selectedCategory == null
                  ? provider.menuItems
                  : provider.getMenuItemsByCategory(_selectedCategory!);

              if (menuItems.isEmpty) {
                return const SliverFillRemaining(
                  child: EmptyState(
                    icon: Icons.restaurant_menu,
                    title: 'No Items Found',
                    message: 'This restaurant has no menu items available.',
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.md),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final menuItem = menuItems[index];
                      return Consumer<CartProvider>(
                        builder: (context, cartProvider, _) {
                          return MenuItemCard(
                            menuItem: menuItem,
                            quantity: cartProvider.getItemQuantity(menuItem.id),
                            onTap: () {
                              Navigator.of(context).pushNamed(
                                '/menu-item',
                                arguments: menuItem,
                              );
                            },
                            onAddToCart: () {
                              final added = cartProvider.addItem(
                                menuItem: menuItem,
                                restaurantId: widget.restaurant.id,
                                restaurantName: widget.restaurant.name,
                              );

                              if (!added) {
                                _showClearCartDialog(
                                    context, cartProvider, menuItem,);
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text('${menuItem.name} added to cart'),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      );
                    },
                    childCount: menuItems.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showClearCartDialog(
      BuildContext context, CartProvider cartProvider, menuItem,) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Replace cart items?'),
        content: Text(
          'Your cart contains items from ${cartProvider.restaurantName}. Do you want to clear your cart and add items from ${widget.restaurant.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              cartProvider.clear();
              cartProvider.addItem(
                menuItem: menuItem,
                restaurantId: widget.restaurant.id,
                restaurantName: widget.restaurant.name,
              );
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${menuItem.name} added to cart'),
                ),
              );
            },
            child: const Text('Clear & Add'),
          ),
        ],
      ),
    );
  }
}
