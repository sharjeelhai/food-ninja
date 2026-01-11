import 'package:flutter/material.dart';
import 'package:food_ninja/screens/address/address_list_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../core/constants/app_spacing.dart';

class AddressAddScreen extends StatefulWidget {
  const AddressAddScreen({super.key});

  @override
  State<AddressAddScreen> createState() => _AddressAddScreenState();
}

class _AddressAddScreenState extends State<AddressAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final _addressController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _postalCodeController = TextEditingController();
  bool _setAsDefault = false;

  @override
  void dispose() {
    _labelController.dispose();
    _addressController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleAddAddress() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = context.read<AuthProvider>().currentUser?.uid;
    if (userId == null) return;

    final addressProvider = context.read<AddressProvider>();
    final success = await addressProvider.addAddress(
      userId: userId,
      label: _labelController.text.trim(),
      address: _addressController.text.trim(),
      street: _streetController.text.trim().isNotEmpty
          ? _streetController.text.trim()
          : null,
      city: _cityController.text.trim().isNotEmpty
          ? _cityController.text.trim()
          : null,
      postalCode: _postalCodeController.text.trim().isNotEmpty
          ? _postalCodeController.text.trim()
          : null,
      setAsDefault: _setAsDefault,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Address added successfully')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(addressProvider.errorMessage ?? 'Failed to add address'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Address'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            AppTextField(
              label: 'Label',
              hint: 'e.g., Home, Work, Other',
              controller: _labelController,
              prefixIcon: const Icon(Icons.label_outline),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a label';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Complete Address',
              hint: 'Enter full address',
              controller: _addressController,
              prefixIcon: const Icon(Icons.location_on_outlined),
              maxLines: 2,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter the address';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Street (Optional)',
              hint: 'Enter street',
              controller: _streetController,
              prefixIcon: const Icon(Icons.signpost_outlined),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'City (Optional)',
              hint: 'Enter city',
              controller: _cityController,
              prefixIcon: const Icon(Icons.location_city_outlined),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Postal Code (Optional)',
              hint: 'Enter postal code',
              controller: _postalCodeController,
              prefixIcon: const Icon(Icons.mail_outline),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSpacing.md),
            CheckboxListTile(
              title: const Text('Set as default address'),
              value: _setAsDefault,
              onChanged: (value) {
                setState(() {
                  _setAsDefault = value ?? false;
                });
              },
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: AppSpacing.xl),
            Consumer<AddressProvider>(
              builder: (context, provider, _) {
                return AppButton(
                  text: 'Add Address',
                  onPressed: _handleAddAddress,
                  isLoading: provider.isLoading ?? false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
