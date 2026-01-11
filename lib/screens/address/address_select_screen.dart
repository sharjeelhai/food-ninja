import 'package:flutter/material.dart';
import 'package:food_ninja/screens/address/address_list_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_colors.dart';

class AddressSelectScreen extends StatefulWidget {
  const AddressSelectScreen({super.key});

  @override
  State<AddressSelectScreen> createState() => _AddressSelectScreenState();
}

class _AddressSelectScreenState extends State<AddressSelectScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().currentUser?.uid;
      if (userId != null) {
        context.read<AddressProvider>().fetchAddresses(userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Address'),
      ),
      body: Consumer<AddressProvider>(
        builder: (context, addressProvider, _) {
          if (addressProvider.isLoading == true) {
            return const LoadingIndicator(message: 'Loading addresses...');
          }

          if (addressProvider.addresses.isEmpty) {
            return EmptyState(
              icon: Icons.location_on_outlined,
              title: 'No Addresses Found',
              message: 'Add a delivery address to continue.',
              action: AppButton(
                text: 'Add Address',
                onPressed: () {
                  Navigator.of(context).pushNamed('/address-add');
                },
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: addressProvider.addresses.length,
                  itemBuilder: (context, index) {
                    final address = addressProvider.addresses[index];
                    final isSelected =
                        addressProvider.selectedAddress?.id == address.id;

                    return Card(
                      color: isSelected
                          // ignore: deprecated_member_use
                          ? AppColors.primary.withOpacity(0.1)
                          : null,
                      child: ListTile(
                        leading: Icon(
                          _getAddressIcon(address.label),
                          color: isSelected ? AppColors.primary : null,
                        ),
                        title: Text(
                          address.label,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                fontWeight: isSelected ? FontWeight.bold : null,
                              ),
                        ),
                        subtitle: Text(address.address),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle,
                                color: AppColors.primary,
                              )
                            : null,
                        onTap: () {
                          addressProvider.selectAddress(address);
                        },
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SafeArea(
                  child: Column(
                    children: [
                      OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).pushNamed('/address-add');
                        },
                        child: const Text('Add New Address'),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Consumer<AddressProvider>(
                        builder: (context, provider, _) {
                          return AppButton(
                            text: 'Continue',
                            onPressed: provider.selectedAddress != null
                                ? () {
                                    Navigator.of(context)
                                        .pushNamed('/checkout');
                                  }
                                : null,
                          );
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

  IconData _getAddressIcon(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return Icons.home;
      case 'work':
        return Icons.work;
      default:
        return Icons.location_on;
    }
  }
}
