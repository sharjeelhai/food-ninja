import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state.dart';
import '../../core/constants/app_spacing.dart';

class AddressListScreen extends StatefulWidget {
  const AddressListScreen({super.key});

  @override
  State<AddressListScreen> createState() => _AddressListScreenState();
}

class _AddressListScreenState extends State<AddressListScreen> {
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
        title: const Text('My Addresses'),
      ),
      body: Consumer<AddressProvider>(
        builder: (context, addressProvider, _) {
          if (addressProvider.isLoading == true) {
            return const LoadingIndicator(message: 'Loading addresses...');
          }

          if (addressProvider.addresses.isEmpty) {
            return EmptyState(
              icon: Icons.location_on_outlined,
              title: 'No Addresses',
              message: 'You haven\'t added any addresses yet.',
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
                    return Card(
                      child: ListTile(
                        leading: Icon(_getAddressIcon(address.label)),
                        title: Row(
                          children: [
                            Text(address.label),
                            if (address.isDefault) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .primaryColor
                                      // ignore: deprecated_member_use
                                      .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'Default',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Text(address.address),
                        trailing: PopupMenuButton(
                          itemBuilder: (context) => [
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_outline),
                                  SizedBox(width: 8),
                                  Text('Delete'),
                                ],
                              ),
                            ),
                          ],
                          onSelected: (value) {
                            if (value == 'delete') {
                              _showDeleteDialog(context, address.id!);
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SafeArea(
                  child: AppButton(
                    text: 'Add New Address',
                    onPressed: () {
                      Navigator.of(context).pushNamed('/address-add');
                    },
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

  void _showDeleteDialog(BuildContext context, String addressId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Address'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final userId = context.read<AuthProvider>().currentUser?.uid;
              if (userId != null) {
                await context
                    .read<AddressProvider>()
                    .deleteAddress(userId, addressId);
              }
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class AddressProvider {
  bool? get isLoading => null;

  get errorMessage => null;

  get addresses => null;

  get selectedAddress => null;

  Future<void> deleteAddress(String userId, String addressId) async {}

  void fetchAddresses(String userId) {}

  Future<dynamic> addAddress(
      {required String userId,
      required String label,
      required String address,
      String? street,
      String? city,
      String? postalCode,
      required bool setAsDefault,}) async {}

  void selectAddress(address) {}
}

extension on Object? {}
