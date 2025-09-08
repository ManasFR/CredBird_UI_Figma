// ignore_for_file: use_build_context_synchronously

import 'package:credbird/viewmodel/send_page_viewmodels/intermediary_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddIntermediaryScreen extends StatefulWidget {
  const AddIntermediaryScreen({super.key});

  @override
  State<AddIntermediaryScreen> createState() => _AddIntermediaryScreenState();
}

class _AddIntermediaryScreenState extends State<AddIntermediaryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _bankNameController = TextEditingController();
  final _bicCodeController = TextEditingController();
  final _bankAddressController = TextEditingController();
  final _sortCodeController = TextEditingController();

  @override
  void dispose() {
    _bankNameController.dispose();
    _bicCodeController.dispose();
    _bankAddressController.dispose();
    _sortCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final intermediaryProvider = Provider.of<IntermediaryProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "Add Intermediary",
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
          intermediaryProvider.isLoading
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
                          "Add intermediary",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            if (_formKey.currentState!.validate()) {
                              await intermediaryProvider.createIntermediary(
                                intermediaryBankName:
                                    _bankNameController.text.trim(),
                                bicCode: _bicCodeController.text.trim(),
                                intermediaryBankAddress:
                                    _bankAddressController.text.trim(),
                                sortBsbAbaTransitFed:
                                    _sortCodeController.text.trim(),
                              );

                              if (intermediaryProvider.error != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Error: ${intermediaryProvider.error}",
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Intermediary added successfully",
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                                Navigator.pop(context);
                              }
                            }
                          },
                          child: Container(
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
                          child: ListView(
                            children: [
                              _buildModernTextField(
                                controller: _bankNameController,
                                label: "Intermediary bank name",
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter bank name';
                                  return null;
                                },
                              ),
                              _buildModernTextField(
                                controller: _bankAddressController,
                                label: "Intermediary bank address",
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter bank address';
                                  return null;
                                },
                              ),
                              _buildModernTextField(
                                controller: _sortCodeController,
                                label: "Sort/ BSB/ ABA/ Transit/ Fed",
                                isRequired: false,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter sort/BSB/ABA code';
                                  return null;
                                },
                              ),
                              _buildModernTextField(
                                controller: _bicCodeController,
                                label: "BIC code / SWIFT",
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter BIC/SWIFT code';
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
            await intermediaryProvider.createIntermediary(
              intermediaryBankName: _bankNameController.text.trim(),
              bicCode: _bicCodeController.text.trim(),
              intermediaryBankAddress: _bankAddressController.text.trim(),
              sortBsbAbaTransitFed: _sortCodeController.text.trim(),
            );

            if (intermediaryProvider.error != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Error: ${intermediaryProvider.error}"),
                  backgroundColor: Colors.red,
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Intermediary added successfully"),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pop(context);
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
}
