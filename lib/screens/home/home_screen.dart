import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/restaurant_provider.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/restaurant_card.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/seed_data.dart'; // ← ADD THIS

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RestaurantProvider>().fetchRestaurants();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Ninja'),
        actions: [
          // ADD THIS:  Seed Data Button
          IconButton(
            icon: const Icon(Icons.cloud_upload),
            tooltip: 'Add Sample Data',
            onPressed: () => _showSeedDataDialog(),
          ),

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
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search restaurants...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          // Restaurant List
          Expanded(
            child: Consumer<RestaurantProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const LoadingIndicator(
                      message: 'Loading restaurants...',);
                }

                if (provider.errorMessage != null) {
                  return EmptyState(
                    icon: Icons.error_outline,
                    title: 'Error',
                    message: provider.errorMessage,
                    action: ElevatedButton(
                      onPressed: () => provider.fetchRestaurants(),
                      child: const Text('Retry'),
                    ),
                  );
                }

                final restaurants = _searchQuery.isEmpty
                    ? provider.restaurants
                    : provider.searchRestaurants(_searchQuery);

                if (restaurants.isEmpty) {
                  return EmptyState(
                    icon: Icons.restaurant_outlined,
                    title: 'No Restaurants Found',
                    message: _searchQuery.isEmpty
                        ? 'Tap the upload icon above to add sample data!'
                        : 'No restaurants match your search.',
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.fetchRestaurants(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: restaurants.length,
                    itemBuilder: (context, index) {
                      final restaurant = restaurants[index];
                      return RestaurantCard(
                        restaurant: restaurant,
                        onTap: () {
                          provider.selectRestaurant(restaurant);
                          Navigator.of(context).pushNamed(
                            '/restaurant',
                            arguments: restaurant,
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ADD THIS METHOD
  void _showSeedDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Sample Data'),
        content: const Text(
          'This will add 5 restaurants and 15 menu items to your Firestore database.\n\nContinue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              // Show loading
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Adding sample data... '),
                  duration: Duration(seconds: 10),
                ),
              );

              try {
                await SeedData.populateFirestore();

                if (!mounted) return;

                // Hide loading and show success
                // ignore: use_build_context_synchronously
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                // ignore: use_build_context_synchronously
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Sample data added successfully!'),
                    backgroundColor: AppColors.success,
                  ),
                );

                // Refresh restaurant list
                // ignore: use_build_context_synchronously
                context.read<RestaurantProvider>().fetchRestaurants();
              } catch (e) {
                if (!mounted) return;

                // ignore: use_build_context_synchronously
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                // ignore: use_build_context_synchronously
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('❌ Error:  $e'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            child: const Text('Add Data'),
          ),
        ],
      ),
    );
  }
}
