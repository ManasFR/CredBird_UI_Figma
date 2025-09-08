// ignore_for_file: unused_local_variable

import 'dart:developer';

import 'package:credbird/viewmodel/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:credbird/viewmodel/send_page_viewmodels/send_money_provider.dart';
import 'package:credbird/viewmodel/home_page_viewmodels/forex_rates_provider.dart';

class LRSInformationStep extends StatefulWidget {
  final VoidCallback onContinue;
  final VoidCallback onBack;

  const LRSInformationStep({
    super.key,
    required this.onContinue,
    required this.onBack,
  });

  @override
  State<LRSInformationStep> createState() => _LRSInformationStepState();
}

class _LRSInformationStepState extends State<LRSInformationStep> {
  final List<Map<String, dynamic>> _lrsData = [];
  final TextEditingController _amountInrController = TextEditingController();
  final TextEditingController _amountUsdController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _datesController = TextEditingController();
  String _selectedInfoType = 'Transaction Done outside the Pay2Remit in 24-25';

  @override
  void initState() {
    super.initState();
    _amountInrController.addListener(_onInrAmountChanged);
  }

  @override
  void dispose() {
    _amountInrController.removeListener(_onInrAmountChanged);
    _amountInrController.dispose();
    _amountUsdController.dispose();
    _addressController.dispose();
    _datesController.dispose();
    super.dispose();
  }

  void _onInrAmountChanged() async {
    if (_selectedInfoType ==
        'Transaction Done outside the Pay2Remit in 24-25') {
      final inrText = _amountInrController.text;
      if (inrText.isNotEmpty) {
        final inrAmount = double.tryParse(inrText);
        if (inrAmount != null && inrAmount > 0) {
          final forexProvider = Provider.of<ForexRatesViewModel>(
            context,
            listen: false,
          );
          if (forexProvider.forexRates.isEmpty) {
            await forexProvider.fetchForexRates();
          }
          final usdRate = forexProvider.getExchangeRateFor('USD');
          if (usdRate > 0) {
            final usdAmount = inrAmount / usdRate;
            _amountUsdController.text = usdAmount.toStringAsFixed(2);
          }
        }
      } else {
        _amountUsdController.clear();
      }
    }
  }

  Future<double> _calculateUsdAmount(double totalAmount) async {
    if (totalAmount > 0) {
      final forexProvider = Provider.of<ForexRatesViewModel>(
        context,
        listen: false,
      );
      if (forexProvider.forexRates.isEmpty) {
        await forexProvider.fetchForexRates();
      }
      final usdRate = forexProvider.getExchangeRateFor('USD');
      return usdRate > 0 ? (totalAmount / usdRate) : 0.0;
    }
    return 0.0;
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType? keyboardType,
    int maxLines = 1,
    Widget? suffixIcon,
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
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              maxLines: maxLines,
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
                hintText: label,
                hintStyle: TextStyle(color: Colors.grey[600], fontSize: 14),
                suffixIcon: suffixIcon,
              ),
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required Function(String?) onChanged,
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
            child: DropdownButtonFormField<String>(
              value: value,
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
              items: items,
              onChanged: onChanged,
              icon: const Icon(Icons.keyboard_arrow_down),
              isExpanded: true,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<SendMoneyViewModel>(context);
    final theme = Provider.of<ThemeProvider>(context).themeConfig;

    // Get selected remitter's PAN
    final selectedRemitter = viewModel.remitters.firstWhere(
      (r) => r['_id'] == viewModel.selectedRemitterId,
      orElse: () => <String, dynamic>{},
    );
    final pan = selectedRemitter['remitterPan'];

    // If user selects 'Transaction Done from the Pay2Remit', fetch and show API data
    final isPay2RemitSelected =
        _selectedInfoType == 'Transaction Done from the Pay2Remit in 24-25';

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
                      // Save logic here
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
                      "LRS Data",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Important note card
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            color: Colors.red[600],
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              "Important note: USD equivalent amount is to calculate the LRS limit",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.red,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    _buildDropdownField(
                      label: "Transaction type",
                      value: _selectedInfoType,
                      items: const [
                        DropdownMenuItem(
                          value:
                              'Transaction Done outside the Pay2Remit in 24-25',
                          child: Text('Transaction Done outside the Pay2Remit'),
                        ),
                        DropdownMenuItem(
                          value: 'Transaction Done from the Pay2Remit in 24-25',
                          child: Text('Transaction Done from the Pay2Remit'),
                        ),
                      ],
                      onChanged: (value) async {
                        setState(() {
                          _selectedInfoType = value!;
                        });
                        if (value ==
                            'Transaction Done from the Pay2Remit in 24-25') {
                          if (pan != null) {
                            await viewModel.fetchPay2RemitLrsData(pan);

                            if (viewModel.pay2RemitLrsError != null) {
                              log(
                                '[LRS UI] API LRS error: ${viewModel.pay2RemitLrsError!}',
                              );
                            }
                            // Add fetched LRS data to lrsList if present
                            if (viewModel.pay2RemitLrsData != null) {
                              log("LRS: ${viewModel.pay2RemitLrsData}");
                              // Calculate USD amount from total amount
                              double usdAmount = 0;
                              final amountA =
                                  (viewModel.pay2RemitLrsData!['amountA'] ?? 0)
                                      .toDouble();
                              if (amountA > 0) {
                                final forexProvider =
                                    Provider.of<ForexRatesViewModel>(
                                      context,
                                      listen: false,
                                    );
                                if (forexProvider.forexRates.isEmpty) {
                                  await forexProvider.fetchForexRates();
                                }
                                final usdRate = forexProvider
                                    .getExchangeRateFor('USD');
                                usdAmount =
                                    usdRate > 0 ? (amountA / usdRate) : 0;
                              }

                              final lrs = {
                                'info':
                                    'Transaction Done from the Pay2Remit in 24-25',
                                'amount':
                                    viewModel.pay2RemitLrsData!['amountA']
                                        ?.toString() ??
                                    '',
                                'usdAmount': usdAmount,
                                'address':
                                    viewModel.pay2RemitLrsData!['address'] ??
                                    '',
                                'dates':
                                    viewModel.pay2RemitLrsData!['date'] ?? '',
                                'addressPlaceHolder':
                                    'Name and address will appear automatically after transaction completed.',
                                'datesPlaceHolder':
                                    'Dates will appear automatically after transaction completed.',
                                'disabled': true,
                              };

                              viewModel.addLRSInfo(lrs);
                            }
                          }
                        }
                      },
                      isRequired: true,
                    ),

                    if (isPay2RemitSelected) ...[
                      if (viewModel.isFetchingPay2RemitLrs)
                        const Center(child: CircularProgressIndicator()),
                      if (viewModel.pay2RemitLrsError != null)
                        Text(
                          'Error: ${viewModel.pay2RemitLrsError}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      if (viewModel.pay2RemitLrsData != null)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Amount (INR): ${viewModel.pay2RemitLrsData!['totalAmount'] ?? '-'}',
                            ),
                            Text(
                              'Amount A (INR): ${viewModel.pay2RemitLrsData!['amountA'] ?? '-'}',
                            ),
                            Text(
                              'Amount B (INR): ${viewModel.pay2RemitLrsData!['amountB'] ?? '-'}',
                            ),
                            FutureBuilder<double>(
                              future: _calculateUsdAmount(
                                (viewModel.pay2RemitLrsData!['totalAmount'] ??
                                        0)
                                    .toDouble(),
                              ),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Text(
                                    'Calculating USD Amount...',
                                  );
                                }
                                return Text(
                                  'USD Amount: \$${snapshot.data?.toStringAsFixed(2) ?? '0.00'}',
                                );
                              },
                            ),
                            Text(
                              'Address: ${viewModel.pay2RemitLrsData!['address'] ?? '-'}',
                            ),
                            Text(
                              'Outside Date: ${viewModel.pay2RemitLrsData!['outsideDate'] ?? '-'}',
                            ),
                          ],
                        ),
                    ] else ...[
                      _buildTextField(
                        label: "Amount in INR",
                        controller: _amountInrController,
                        keyboardType: TextInputType.number,
                      ),

                      _buildTextField(
                        label: "Amount in USD(24) equivalent",
                        controller: _amountUsdController,
                        keyboardType: TextInputType.number,
                      ),

                      _buildTextField(
                        label: "Name and address",
                        controller: _addressController,
                        maxLines: 2,
                      ),

                      _buildTextField(
                        label: "Date[DD/MM/YYYY]",
                        controller: _datesController,
                        suffixIcon: IconButton(
                          icon: const Icon(
                            Icons.calendar_today,
                            color: Colors.grey,
                          ),
                          onPressed: () async {
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null) {
                              final dateStr =
                                  "${picked.day}/${picked.month}/${picked.year}";
                              if (_datesController.text.isEmpty) {
                                _datesController.text = dateStr;
                              } else {
                                _datesController.text =
                                    "${_datesController.text}, $dateStr";
                              }
                            }
                          },
                        ),
                        isRequired: true,
                      ),

                      const SizedBox(height: 16),

                      // Add LRS Entry Button
                      SizedBox(
                        width: double.infinity,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF2E3B4E),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ElevatedButton(
                            onPressed: () async {
                              if (_amountInrController.text.isNotEmpty) {
                                double usdAmount = 0;
                                if (_selectedInfoType ==
                                    'Transaction Done outside the Pay2Remit in 24-25') {
                                  final forexProvider =
                                      Provider.of<ForexRatesViewModel>(
                                        context,
                                        listen: false,
                                      );
                                  if (forexProvider.forexRates.isEmpty) {
                                    await forexProvider.fetchForexRates();
                                  }
                                  final inrAmount =
                                      double.tryParse(
                                        _amountInrController.text,
                                      ) ??
                                      0;
                                  final usdRate = forexProvider
                                      .getExchangeRateFor('USD');
                                  log("USD: $usdRate");
                                  usdAmount =
                                      usdRate > 0 ? (inrAmount / usdRate) : 0;
                                } else {
                                  usdAmount =
                                      _amountUsdController.text.isEmpty
                                          ? 0
                                          : double.tryParse(
                                                _amountUsdController.text,
                                              ) ??
                                              0;
                                }
                                viewModel.addLRSInfo({
                                  'info': _selectedInfoType,
                                  'amount': _amountInrController.text,
                                  'usdAmount': usdAmount,
                                  'address': _addressController.text,
                                  'dates': _datesController.text,
                                  'addressPlaceHolder':
                                      "Enter comma separated Name and address of transactions done outside platform",
                                  'datesPlaceHolder':
                                      "Enter comma separated dates of transactions done outside",
                                  'disabled': false,
                                });
                                setState(() {
                                  if (_lrsData.isEmpty) {
                                    _lrsData.add({
                                      'info': _selectedInfoType,
                                      'amount': _amountInrController.text,
                                      'usdAmount': usdAmount,
                                      'address': _addressController.text,
                                      'dates': _datesController.text,
                                      'addressPlaceHolder':
                                          "Enter comma separated Name and address of transactions done outside platform",
                                      'datesPlaceHolder':
                                          "Enter comma separated dates of transactions done outside",
                                      'disabled': false,
                                    });
                                  } else {
                                    _lrsData[0] = {
                                      'info': _selectedInfoType,
                                      'amount': _amountInrController.text,
                                      'usdAmount': usdAmount,
                                      'address': _addressController.text,
                                      'dates': _datesController.text,
                                      'addressPlaceHolder':
                                          "Enter comma separated Name and address of transactions done outside platform",
                                      'datesPlaceHolder':
                                          "Enter comma separated dates of transactions done outside",
                                      'disabled': false,
                                    };
                                  }
                                  _amountInrController.clear();
                                  _amountUsdController.clear();
                                  _addressController.clear();
                                  _datesController.clear();
                                });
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
                              "+ Add LRS Entry",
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

                    if (_lrsData.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text(
                        "Added LRS Entries:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      ..._lrsData.map(
                        (entry) => ListTile(
                          title: Text(entry['info']),
                          subtitle: Text(
                            "Amount: ${entry['amount']} INR (${entry['usdAmount']} USD)",
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () {
                              setState(() {
                                _lrsData.remove(entry);
                              });
                            },
                          ),
                        ),
                      ),
                    ],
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
                    onPressed: widget.onBack,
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
                      onPressed: widget.onContinue,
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
}
