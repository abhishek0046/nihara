import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/nihara_app_bar.dart';
import '../../core/widgets/nihara_button.dart';
import '../../core/widgets/nihara_text_field.dart';
import '../../providers/address_provider.dart';

class AddressFormScreen extends ConsumerStatefulWidget {
  const AddressFormScreen({super.key});

  @override
  ConsumerState<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends ConsumerState<AddressFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _line1Controller = TextEditingController();
  final _line2Controller = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _pinController = TextEditingController();
  bool _isDefault = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _line1Controller.dispose();
    _line2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _saveAddress() async {
    if (_formKey.currentState!.validate()) {
      await ref.read(addressNotifierProvider.notifier).addAddress(
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            line1: _line1Controller.text.trim(),
            line2: _line2Controller.text.trim(),
            city: _cityController.text.trim(),
            stateName: _stateController.text.trim(),
            pinCode: _pinController.text.trim(),
            isDefault: _isDefault,
          );

      if (mounted) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(addressNotifierProvider).isLoading;

    return Scaffold(
      appBar: const NiharaAppBar(title: 'Add New Address', actions: []),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NiharaTextField(
                  label: 'Full Name',
                  controller: _nameController,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                NiharaTextField(
                  label: 'Phone Number',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                NiharaTextField(
                  label: 'Address Line 1 (House No, Building, Street)',
                  controller: _line1Controller,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                NiharaTextField(
                  label: 'Address Line 2 (Locality, Landmark)',
                  controller: _line2Controller,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: NiharaTextField(
                        label: 'City',
                        controller: _cityController,
                        validator: (val) =>
                            val == null || val.isEmpty ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: NiharaTextField(
                        label: 'State',
                        controller: _stateController,
                        validator: (val) =>
                            val == null || val.isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                NiharaTextField(
                  label: 'PIN Code',
                  controller: _pinController,
                  keyboardType: TextInputType.number,
                  validator: (val) =>
                      val == null || val.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                SwitchListTile(
                  title: const Text('Make this my default address'),
                  value: _isDefault,
                  activeThumbColor: AppColors.textPrimary,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (val) {
                    setState(() {
                      _isDefault = val;
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.xl),
                NiharaButton(
                  label: 'Save Address',
                  isLoading: isLoading,
                  onPressed: _saveAddress,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
