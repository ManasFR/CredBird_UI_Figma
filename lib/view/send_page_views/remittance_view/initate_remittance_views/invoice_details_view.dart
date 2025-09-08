// ignore_for_file: unused_local_variable

import 'dart:developer';

import 'package:credbird/viewmodel/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:credbird/viewmodel/send_page_viewmodels/send_money_provider.dart';

class InvoiceDetailsStep extends StatefulWidget {
  final VoidCallback onBack;
  final Map<String, dynamic> lastInvoiceData;

  const InvoiceDetailsStep({
    super.key,
    required this.onBack,
    required this.lastInvoiceData,
  });

  @override
  State<InvoiceDetailsStep> createState() => _InvoiceDetailsStepState();
}

class _InvoiceDetailsStepState extends State<InvoiceDetailsStep> {
  bool isEditable = true;
  final List<Map<String, dynamic>> _invoices = [];
  final TextEditingController _invoiceIdController = TextEditingController();
  final TextEditingController _totalAmountController = TextEditingController();
  final TextEditingController _transferAmountController =
      TextEditingController();
  bool _educationDeclaration = false;
  final TextEditingController _educationDeclarationNumberController =
      TextEditingController();
  final TextEditingController _educationDeclarationAmountController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    log("here: ${widget.lastInvoiceData}");
    if (widget.lastInvoiceData.isNotEmpty &&
        widget.lastInvoiceData['remainingAmount'] != 0) {
      _invoiceIdController.text =
          widget.lastInvoiceData['invoiceId'].toString();

      // Convert the integer to a string before setting it as the controller's text
      _totalAmountController.text =
          widget.lastInvoiceData['totalAmount'].toString();

      isEditable = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<SendMoneyViewModel>(context);

    final theme = Provider.of<ThemeProvider>(context).themeConfig;
    final isOverseasEducation =
        viewModel.selectedRemittanceTypeId == "6332c5c737a25f1236f9f841";

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Fill details in below invoice form",
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white, // 👈 full white background
              border: Border.all(color: Colors.red, width: 1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              "Important note: For overseas education remittance, instead of Invoice No. you may use student id no., Application No. or Person no., etc.",
              style: TextStyle(fontSize: 14, color: Color(0xFFD32F2F)),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 2,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Invoice detail form",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    enabled: isEditable,
                    controller: _invoiceIdController,
                    decoration: InputDecoration(
                      labelText: "Select invoice number *",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(color: Colors.blue, width: 2.0),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    enabled: isEditable,
                    controller: _totalAmountController,
                    decoration: InputDecoration(
                      labelText: "Invoice FX Amt *",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(color: Colors.blue, width: 2.0),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _transferAmountController,
                    decoration: InputDecoration(
                      labelText: "Transfer Amt *",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(color: Colors.blue, width: 2.0),
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  if (widget.lastInvoiceData['remainingAmount'] != 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        "You can request upto ${widget.lastInvoiceData['remainingAmount']}",
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _addInvoice,
                      icon: const Icon(Icons.add),
                      label: const Text("+ Add Invoice"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isOverseasEducation) ...[
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Education Declaration",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SwitchListTile(
                      title: const Text(
                        "This transaction is for education loan",
                      ),
                      value: _educationDeclaration,
                      onChanged: (value) {
                        setState(() {
                          _educationDeclaration = value;
                        });
                      },
                    ),
                    if (_educationDeclaration) ...[
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _educationDeclarationNumberController,
                        decoration: InputDecoration(
                          labelText: "Education Declaration Number*",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _educationDeclarationAmountController,
                        decoration: InputDecoration(
                          labelText: "Education Declaration Amount*",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),
          if (_invoices.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Added Invoices:",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                ..._invoices.map(
                  (invoice) => ListTile(
                    title: Text("Invoice #${invoice['invoiceId']}"),
                    subtitle: Text(
                      "Amount: ${invoice['totalAmount']} (Transfer: ${invoice['transferAmount']})",
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _removeInvoice(invoice),
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: widget.onBack,
                  child: const Text(
                    "Back",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[50],
                    foregroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed:
                      _invoices.isEmpty && !_educationDeclaration
                          ? null
                          : () {
                            if (_invoices.isEmpty && _educationDeclaration) {
                              if (_educationDeclarationNumberController
                                      .text
                                      .isEmpty ||
                                  _educationDeclarationAmountController
                                      .text
                                      .isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Please fill education declaration fields",
                                    ),
                                  ),
                                );
                                return;
                              }
                            } else if (_invoices.isEmpty &&
                                !_educationDeclaration) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Please add either an invoice or education declaration",
                                  ),
                                ),
                              );
                              return;
                            }

                            if (isOverseasEducation) {
                              viewModel.educationDeclaration =
                                  _educationDeclaration;
                              if (_educationDeclaration) {
                                viewModel.educationDeclarationNumber =
                                    _educationDeclarationNumberController.text;
                                viewModel.educationDeclarationAmount =
                                    double.tryParse(
                                      _educationDeclarationAmountController
                                          .text,
                                    ) ??
                                    0;
                              }
                            }

                            viewModel.createRemittanceTransaction(context);
                          },
                  child: const Text(
                    "Create Transaction",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
          if (viewModel.transactionError != null)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                viewModel.transactionError!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
        ],
      ),
    );
  }

  void _addInvoice() {
    if (_invoiceIdController.text.isEmpty ||
        _totalAmountController.text.isEmpty ||
        _transferAmountController.text.isEmpty) {
      return;
    }

    final totalAmount = double.tryParse(_totalAmountController.text) ?? 0;
    final transferAmount = double.tryParse(_transferAmountController.text) ?? 0;

    if (transferAmount > totalAmount) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Transfer amount cannot exceed Invoice FX amount."),
        ),
      );
      return;
    }

    var newInvoice;
    log("Invoice adding: ${widget.lastInvoiceData}");
    if (widget.lastInvoiceData['_id'] != null) {
      newInvoice = {
        'invoiceId': _invoiceIdController.text,
        'totalAmount': totalAmount,
        'transferAmount': transferAmount,
        'remainingAmount': widget.lastInvoiceData['remainingAmount'],
        '_id': widget.lastInvoiceData['_id'],
      };
    } else {
      newInvoice = {
        'invoiceId': _invoiceIdController.text,
        'totalAmount': totalAmount,
        'transferAmount': transferAmount,
      };
    }

    setState(() {
      if (_invoices.isEmpty) {
        _invoices.add(newInvoice);
      } else {
        _invoices[0] = newInvoice;
      }
      _invoiceIdController.clear();
      _totalAmountController.clear();
      _transferAmountController.clear();
    });
    final viewModel = Provider.of<SendMoneyViewModel>(context, listen: false);
    log("new invoice: $newInvoice");
    viewModel.addInvoice(newInvoice);
  }

  void _removeInvoice(Map<String, dynamic> invoice) {
    setState(() {
      _invoices.remove(invoice);
    });

    final viewModel = Provider.of<SendMoneyViewModel>(context, listen: false);
    viewModel.invoices.remove(invoice);
  }
}
