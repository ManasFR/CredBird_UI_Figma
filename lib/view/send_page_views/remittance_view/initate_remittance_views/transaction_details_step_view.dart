import 'package:credbird/viewmodel/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:credbird/viewmodel/send_page_viewmodels/send_money_provider.dart';

class TransactionDetailsStep extends StatelessWidget {
  final VoidCallback onContinue;

  const TransactionDetailsStep({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<SendMoneyViewModel>(context);
    final theme = Theme.of(context);

    return Container(
      color: Colors.grey[50],
      child: Column(
        children: [
          // Header with Save button
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Add remitter",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E88E5), Color(0xFF1976D2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      if (viewModel.selectedRemittanceTypeId != null &&
                          viewModel.selectedRemittanceSubTypeId != null &&
                          viewModel.selectedBeneficiaryId != null &&
                          viewModel.selectedRemitterId != null &&
                          viewModel.selectedCurrencyId != null &&
                          viewModel.nostroCharge.isNotEmpty &&
                          viewModel.purpose.isNotEmpty) {
                        onContinue();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      "Save",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Form Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Fill details in below form",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 24),

                    _buildDropdown(
                      "Remittance Type",
                      viewModel.remittanceTypes,
                      (val) {
                        viewModel.selectedRemittanceTypeId = val.toString();
                        viewModel.loadSubTypes(val.toString());
                      },
                    ),

                    _buildDropdown("Remittance sub-type", viewModel.subTypes, (
                      val,
                    ) {
                      viewModel.selectedRemittanceSubTypeId = val.toString();
                    }, isRequired: true),

                    _buildDropdown("Beneficiary", viewModel.beneficiaries, (
                      val,
                    ) {
                      viewModel.selectedBeneficiaryId = val.toString();
                    }, isRequired: true),

                    _buildDropdown("Remitter", viewModel.remitters, (val) {
                      viewModel.selectedRemitterId = val.toString();
                    }, isRequired: true),

                    _buildDropdown(
                      "Intermediary",
                      viewModel.intermediaries,
                      (val) {
                        viewModel.selectedIntermediaryId = val.toString();
                      },
                      labelKey: "intermediaryBankName",
                      isRequired: true,
                    ),

                    _buildDropdown(
                      "Currency",
                      viewModel.currencies,
                      (val) {
                        viewModel.selectedCurrencyId = val.toString();
                      },
                      labelKey: "currency",
                      isRequired: true,
                    ),

                    _buildDropdown<String>(
                      "Nostro charge",
                      const [
                        "SHA",
                        "BEN",
                        "OUR",
                      ].map((e) => {"name": e, "_id": e}).toList(),
                      (val) {
                        viewModel.setNostroCharge(val);
                      },
                      labelKey: "name",
                      isRequired: true,
                    ),

                    _buildTextField(
                      label: "Additional details(sender to beneficiary)",
                      controller: viewModel.purposeController,
                      onChanged: (val) => viewModel.purpose = val,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Buttons
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF1E88E5)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      "Back",
                      style: TextStyle(
                        color: Color(0xFF1E88E5),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E88E5), Color(0xFF1976D2)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ElevatedButton(
                      onPressed: () {
                        if (viewModel.selectedRemittanceTypeId != null &&
                            viewModel.selectedRemittanceSubTypeId != null &&
                            viewModel.selectedBeneficiaryId != null &&
                            viewModel.selectedRemitterId != null &&
                            viewModel.selectedCurrencyId != null &&
                            viewModel.nostroCharge.isNotEmpty &&
                            viewModel.purpose.isNotEmpty) {
                          onContinue();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Next",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown<T>(
    String label,
    List<Map<String, dynamic>> items,
    void Function(T?) onChanged, {
    String labelKey = 'name',
    bool isRequired = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: label,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
                fontWeight: FontWeight.w400,
              ),
              children:
                  isRequired
                      ? [
                        const TextSpan(
                          text: '*',
                          style: TextStyle(color: Colors.red),
                        ),
                      ]
                      : [],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButtonFormField<T>(
              decoration: const InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
              ),
              hint: Text(
                'Select $label',
                style: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              items:
                  items.map((item) {
                    String displayText;
                    if (label == "Remitter") {
                      final name = item["remitterName"] ?? "Unnamed";
                      final ifsc = item["Ifsc"] ?? "";
                      displayText = "$name (IFSC: $ifsc)";
                    } else {
                      displayText =
                          item[labelKey] ??
                          item["benificiaryName"] ??
                          item["remitterName"] ??
                          "Unnamed";
                    }
                    return DropdownMenuItem<T>(
                      value: item["_id"] as T?,
                      child: Text(
                        displayText,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    );
                  }).toList(),
              onChanged: onChanged,
              icon: const Icon(Icons.keyboard_arrow_down),
              isExpanded: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required Function(String) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextFormField(
              controller: controller,
              maxLines: 3,
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
                hintText: label,
                hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
              ),
              style: const TextStyle(fontSize: 14, color: Colors.black87),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
