// ignore_for_file: use_build_context_synchronously

import 'package:credbird/model/beneficiary_models/beneficiray_models.dart';
import 'package:credbird/viewmodel/send_page_viewmodels/beneficiary_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddBeneficiaryPage extends StatefulWidget {
  const AddBeneficiaryPage({super.key});

  @override
  State<AddBeneficiaryPage> createState() => _AddBeneficiaryPageState();
}

class _AddBeneficiaryPageState extends State<AddBeneficiaryPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _bankAddressController = TextEditingController();
  final _swiftCodeController = TextEditingController();
  final _ibanBsbAbaController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final beneficiaryProvider = Provider.of<BeneficiaryProvider>(
        context,
        listen: false,
      );
      beneficiaryProvider.clearState();
      beneficiaryProvider.loadCurrencyList();
    });
  }

  @override
  void dispose() {
    _nameController.clear();
    _cityController.clear();
    _countryController.clear();
    _accountNumberController.clear();
    _bankNameController.clear();
    _bankAddressController.clear();
    _swiftCodeController.clear();
    _ibanBsbAbaController.clear();
    _addressController.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewModel = Provider.of<BeneficiaryProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "Add Beneficiary",
          style: TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body:
          viewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  // Header section
                  Container(
                    width: double.infinity,
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Add beneficiary",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2196F3),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            "Save",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Form section
                  Expanded(
                    child: Container(
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: ListView(
                            children: [
                              _buildModernTextField(
                                controller: _nameController,
                                label: "Beneficiary account name",
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter beneficiary name';
                                  if (value.length < 3)
                                    return 'Name must be at least 3 characters';
                                  return null;
                                },
                              ),
                              _buildModernDropdown(
                                "Select currency",
                                viewModel.currencies,
                                (val) =>
                                    viewModel.selectedCurrencyId =
                                        val.toString(),
                                labelKey: "currency",
                                isRequired: true,
                              ),
                              _buildModernTextField(
                                controller: _addressController,
                                label: "Beneficiary address",
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter address';
                                  return null;
                                },
                              ),
                              _buildModernTextField(
                                controller: _countryController,
                                label: "Beneficiary country",
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter country';
                                  return null;
                                },
                              ),
                              _buildModernTextField(
                                controller: _ibanBsbAbaController,
                                label: "Beneficiary Ac no./IBAN code",
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter IBAN/BSB/ABA';
                                  return null;
                                },
                              ),
                              _buildModernTextField(
                                controller: _bankNameController,
                                label: "Beneficiary bank name",
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter bank name';
                                  return null;
                                },
                              ),
                              _buildModernTextField(
                                controller: _bankAddressController,
                                label: "Beneficiary bank address",
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter bank address';
                                  return null;
                                },
                              ),
                              _buildModernTextField(
                                controller: _swiftCodeController,
                                label: "SWIFT code",
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter swift code';
                                  return null;
                                },
                              ),
                              _buildModernTextField(
                                controller: _cityController,
                                label: "BEN BORT SORT/BSB/ABA/TRANSIT",
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter city';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          if (_formKey.currentState!.validate()) {
            final beneficiary = Beneficiary(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              name: _nameController.text,
              city: _cityController.text,
              country: _countryController.text,
              accountNumber: _accountNumberController.text,
              bankName: _bankNameController.text,
              bankAddress: _bankAddressController.text,
              swiftCode: _swiftCodeController.text,
              ibanBsbAba: _ibanBsbAbaController.text,
              branchName: '',
              address: _bankAddressController.text,
              isInternational: true,
            );

            await viewModel.addBeneficiary(
              beneficiary,
              viewModel.selectedCurrencyId!,
            );

            if (viewModel.error == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "${_nameController.text} added as beneficiary",
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              Navigator.pop(context);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "Failed: ${viewModel.error}",
                    style: const TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          }
        },
        backgroundColor: const Color(0xFF2196F3),
        child: const Icon(Icons.check, color: Colors.white),
      ),
    );
  }

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required bool isRequired,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
              children: [
                if (isRequired)
                  const TextSpan(
                    text: '*',
                    style: TextStyle(color: Colors.red, fontSize: 14),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey[300]!, width: 1),
              ),
            ),
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
                isDense: true,
              ),
              validator: validator,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernDropdown(
    String label,
    List<Map<String, dynamic>> items,
    void Function(dynamic) onChanged, {
    String labelKey = 'name',
    required bool isRequired,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
              children: [
                if (isRequired)
                  const TextSpan(
                    text: '*',
                    style: TextStyle(color: Colors.red, fontSize: 14),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey[300]!, width: 1),
              ),
            ),
            child: DropdownButtonFormField(
              isExpanded: true,
              value:
                  Provider.of<BeneficiaryProvider>(
                    context,
                    listen: false,
                  ).selectedCurrencyId,
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
                isDense: true,
              ),
              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
              style: const TextStyle(fontSize: 16, color: Colors.black87),
              items:
                  items
                      .map(
                        (item) => DropdownMenuItem(
                          value: item['_id'],
                          child: Text(item[labelKey]),
                        ),
                      )
                      .toList(),
              onChanged: onChanged,
              validator:
                  (value) => value == null ? 'Please select $label' : null,
            ),
          ),
        ],
      ),
    );
  }
}
