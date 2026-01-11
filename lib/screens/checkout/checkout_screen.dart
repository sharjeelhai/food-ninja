import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:food_ninja/screens/address/address_list_screen.dart';
import '../../providers/cart_provider.dart';
import '../../providers/address_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _notesController = TextEditingController();
  String _paymentMethod = 'Cash on Delivery';

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handlePlaceOrder() async {
    final cartProvider = context.read<CartProvider>();
    final addressProvider = context.read<AddressProvider>();
    final orderProvider = context.read<OrderProvider>();
    final userId = context.read<AuthProvider>().currentUser?.uid;

    if (userId == null || addressProvider.selectedAddress == null) return;

    final orderId = await orderProvider.createOrder(
      userId: userId,
      restaurantId: cartProvider.restaurantId!,
      restaurantName: cartProvider.restaurantName!,
      items: cartProvider.items,
      subTotal: cartProvider.subTotal,
      deliveryFee: cartProvider.deliveryFee,
      address: addressProvider.selectedAddress!,
      notes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
    );

    if (!mounted) return;

    if (orderId != null) {
      await cartProvider.clear();
      // ignore: use_build_context_synchronously
      Navigator.of(context).pushNamedAndRemoveUntil(
        '/order-success',
        (route) => route.settings.name == '/home',
        arguments: orderId,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(orderProvider.errorMessage ?? 'Failed to place order'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                // Delivery Address
                _buildSection(
                  context,
                  'Delivery Address',
                  Consumer<AddressProvider>(
                    builder: (context, provider, _) {
                      final address = provider.selectedAddress;
                      if (address == null) {
                        return const Text('No address selected');
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            address.label,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(address.address),
                        ],
                      );
                    },
                  ),
                  onEdit: () {
                    Navigator.of(context).pop();
                  },
                ),

                const SizedBox(height: AppSpacing.lg),

                // Order Items
                _buildSection(
                  context,
                  'Order Items',
                  Consumer<CartProvider>(
                    builder: (context, cartProvider, _) {
                      return Column(
                        children: cartProvider.items.map((item) {
                          return Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.quantity}x ${item.menuItem.name}',
                                  ),
                                ),
                                Text(
                                  '${AppConstants.currencySymbol}${item.totalPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Payment Method
                _buildSection(
                  context,
                  'Payment Method',
                  Column(
                    children: [
                      RadioListTile<String>(
                        title: const Text('Cash on Delivery'),
                        value: 'Cash on Delivery',
                        // ignore: deprecated_member_use
                        groupValue: _paymentMethod,
                        // ignore: deprecated_member_use
                        onChanged: (value) {
                          setState(() {
                            _paymentMethod = value!;
                          });
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                // Special Instructions
                Text(
                  'Special Instructions (Optional)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _notesController,
                  decoration: const InputDecoration(
                    hintText: 'Add delivery instructions...',
                  ),
                  maxLines: 3,
                  maxLength: AppConstants.maxNoteLength,
                ),

                const SizedBox(height: AppSpacing.lg),

                // Price Summary
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Consumer<CartProvider>(
                      builder: (context, cartProvider, _) {
                        return Column(
                          children: [
                            _buildPriceRow(
                              'Subtotal',
                              '${AppConstants.currencySymbol}${cartProvider.subTotal.toStringAsFixed(2)}',
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _buildPriceRow(
                              'Delivery Fee',
                              '${AppConstants.currencySymbol}${cartProvider.deliveryFee.toStringAsFixed(2)}',
                            ),
                            const Divider(height: AppSpacing.lg),
                            _buildPriceRow(
                              'Total',
                              '${AppConstants.currencySymbol}${cartProvider.total.toStringAsFixed(2)}',
                              isTotal: true,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Place Order Button
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: SafeArea(
              child: Consumer<OrderProvider>(
                builder: (context, orderProvider, _) {
                  return AppButton(
                    text: 'Place Order',
                    onPressed: _handlePlaceOrder,
                    isLoading: orderProvider.isLoading,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    Widget content, {
    VoidCallback? onEdit,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (onEdit != null)
              TextButton(
                onPressed: onEdit,
                child: const Text('Change'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: content,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
              : null,
        ),
        Text(
          value,
          style: isTotal
              ? const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                )
              : null,
        ),
      ],
    );
  }
}
