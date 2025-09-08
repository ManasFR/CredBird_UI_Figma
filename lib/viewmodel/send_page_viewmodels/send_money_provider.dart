// ignore_for_file: use_build_context_synchronously, avoid_print, curly_braces_in_flow_control_structures

import 'dart:developer';

import 'package:credbird/model/remittance/transaction_create_model.dart';
import 'package:credbird/model/remittance/transaction_model.dart';
import 'package:credbird/repositories/remitence_repository/remittance_repository.dart';
import 'package:credbird/view/send_page_views/remittance_view/initate_remittance_views/documents_upload_view.dart';
import 'package:credbird/viewmodel/home_page_viewmodels/home_provider.dart';
import 'package:credbird/viewmodel/send_page_viewmodels/beneficiary_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../home_page_viewmodels/forex_rates_provider.dart';

enum PaymentMethod { beneficiary }

class SendMoneyViewModel extends ChangeNotifier {
  double _amount = 0.0;
  String? _selectedContact;
  PaymentMethod _paymentMethod = PaymentMethod.beneficiary;
  final List<String> _recentContacts = [
    "Jonas Hoffman",
    "Martha Richards",
    "Rakesh Thomas",
    "Sunidhi Mittal",
    "Alex Smith",
  ];
  final TextEditingController amountController = TextEditingController();
  final TextEditingController purposeController = TextEditingController();
  String _nostroCharge = 'SHA';

  double get amount => _amount;
  String? get selectedContact => _selectedContact;
  PaymentMethod get paymentMethod => _paymentMethod;
  List<String> get recentContacts => _recentContacts;
  String get nostroCharge => _nostroCharge;
  String get purpose => purposeController.text;
  set purpose(String value) => purposeController.text = value;

  void updateAmount(double newAmount) {
    _amount = newAmount;
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod method) {
    _paymentMethod = method;
    _selectedContact = null;
    notifyListeners();
  }

  void selectContact(String contact) {
    _selectedContact = contact;
    notifyListeners();
  }

  void addToAmount(String value) {
    String newAmount = amountController.text;
    if (value == ".") {
      if (!newAmount.contains(".")) {
        newAmount += ".";
      }
    } else if (value == "backspace") {
      if (newAmount.isNotEmpty) {
        newAmount = newAmount.substring(0, newAmount.length - 1);
      }
    } else {
      newAmount += value;
    }

    amountController.text = newAmount;
    _amount = double.tryParse(newAmount) ?? 0.0;
    notifyListeners();
  }

  void setNostroCharge(String? value) {
    if (value != null) {
      _nostroCharge = value;
      notifyListeners();
    }
  }

  Future<bool> sendMoney(BuildContext context) async {
    if (_amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid amount")),
      );
      return false;
    }

    String recipient;
    String? recipientDetails;

    final beneficiary =
        Provider.of<BeneficiaryProvider>(
          context,
          listen: false,
        ).selectedBeneficiary;
    if (beneficiary == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a beneficiary")),
      );
      return false;
    }
    recipient = beneficiary.name;
    recipientDetails = "${beneficiary.bankName} • ${beneficiary.accountNumber}";

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Confirm Payment"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Send \$${_amount.toStringAsFixed(2)} to $recipient?"),
                if (recipientDetails != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    recipientDetails,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Confirm"),
              ),
            ],
          ),
    );

    if (confirmed != true) return false;

    final homeViewModel = Provider.of<HomeViewModel>(context, listen: false);
    homeViewModel.addTransaction(
      Transaction(
        recipient: recipient,
        date: DateTime.now().toString(),
        amount: _amount,
        isIncoming: false,
        details: recipientDetails,
      ),
    );
    homeViewModel.addFunds(-_amount);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Sent \$${_amount.toStringAsFixed(2)} to $recipient"),
      ),
    );

    _amount = 0.0;
    amountController.clear();
    _selectedContact = null;
    Provider.of<BeneficiaryProvider>(context, listen: false).clearSelection();
    notifyListeners();

    return true;
  }

  void addRecipient(String name) {
    if (name.isNotEmpty && !_recentContacts.contains(name)) {
      _recentContacts.add(name);
      notifyListeners();
    }
  }

  final RemittanceRepository _repo = RemittanceRepository();

  List<Map<String, dynamic>> remitters = [];
  List<Map<String, dynamic>> beneficiaries = [];
  List<Map<String, dynamic>> remittanceTypes = [];
  List<Map<String, dynamic>> subTypes = [];
  List<Map<String, dynamic>> intermediaries = [];
  List<Map<String, dynamic>> currencies = [];

  List<Map<String, dynamic>> lrsList = [];
  List<Map<String, dynamic>> invoices = [];

  String? selectedRemitterId;
  String? selectedBeneficiaryId;
  String? selectedRemittanceTypeId;
  String? selectedRemittanceSubTypeId;
  String? selectedIntermediaryId;
  String? selectedCurrencyId;
  bool isLoading = false;
  String? transactionError;

  bool educationDeclaration = false;
  String? educationDeclarationNumber;
  double educationDeclarationAmount = 0.0;

  void addLRSInfo(Map<String, dynamic> lrsInfo) {
    // If an entry with the same 'info' exists, update it
    int idx = lrsList.indexWhere((lrs) => lrs['info'] == lrsInfo['info']);

    log("LRS: $lrsInfo");

    if (idx != -1) {
      lrsList[idx] = lrsInfo;
    } else {
      lrsList.add(lrsInfo);
    }
    notifyListeners();
  }

  void addInvoice(Map<String, dynamic> invoice) {
    if (invoices.isEmpty) {
      invoices.add(invoice);
    } else {
      invoices[0] = invoice;
    }
    notifyListeners();
  }

  Future<Map<String, dynamic>> getData() async {
    log("remiter ID: $selectedRemitterId");
    log("beneficiar ID: $selectedBeneficiaryId");
    log("selectedRemittanceTypeId: $selectedRemittanceTypeId");
    log("selectedRemittanceSubTypeId : $selectedRemittanceSubTypeId");
    log("LRS List: $lrsList");
    try {
      final res = await _repo.getInvoidData(
        benificiaryId: selectedBeneficiaryId ?? "",
        remittanceTypeId: selectedRemittanceTypeId ?? "",
        remittanceSubTypeId: selectedRemittanceSubTypeId ?? "",
      );
      return res;
    } catch (e) {
      log("Error: $e");
      return {};
    }
  }

  // Clear all form data when starting a new transaction
  void clearState() {
    // Clear amount and controllers
    _amount = 0.0;
    amountController.clear();
    purposeController.clear();

    // Clear selected values
    selectedRemitterId = null;
    selectedBeneficiaryId = null;
    selectedRemittanceTypeId = null;
    selectedRemittanceSubTypeId = null;
    selectedIntermediaryId = null;
    selectedCurrencyId = null;

    // Clear lists
    lrsList.clear();
    invoices.clear();
    subTypes.clear();

    // Clear education declaration
    educationDeclaration = false;
    educationDeclarationNumber = null;
    educationDeclarationAmount = 0.0;

    // Clear error
    transactionError = null;

    // Reset nostro charge to default
    _nostroCharge = 'SHA';

    notifyListeners();
  }

  Future<void> loadDropdownData() async {
    isLoading = true;
    notifyListeners();

    try {
      remitters = await _repo.getRemitterList();
      beneficiaries = await _repo.getBeneficiaryList();
      remittanceTypes = await _repo.getRemittanceTypes();
      intermediaries = await _repo.getIntermediaryList();
      currencies = await _repo.getCurrencyList();
    } catch (e) {
      print("Error loading dropdowns: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSubTypes(String remittanceTypeId) async {
    selectedRemittanceSubTypeId = null;
    notifyListeners();
    try {
      subTypes = await _repo.getRemittanceSubTypes(remittanceTypeId);
    } catch (e) {
      print("Failed to load subtypes");
    } finally {
      notifyListeners();
    }
  }

  // Add this method to always get the latest transfer amount from invoices
  double getLatestTransferAmount() {
    if (invoices.isNotEmpty && invoices.last['transferAmount'] != null) {
      return double.tryParse(invoices.last['transferAmount'].toString()) ?? 0.0;
    }
    return 0.0;
  }

  // Helper to build a clean lrsList for the API
  List<Lrs> buildLrsModels() {
    // Always include all LRS entries, regardless of content
    return lrsList.map((lrs) {
      return Lrs(
        address: lrs['address']?.toString() ?? "",
        addressPlaceHolder: lrs['addressPlaceHolder']?.toString() ?? "",
        datesPlaceHolder: lrs['datesPlaceHolder']?.toString() ?? "",
        amount: lrs['amount']?.toString() ?? "",
        dates: lrs['dates']?.toString() ?? "",
        usdAmount:
            lrs['usdAmount'] is double
                ? lrs['usdAmount']
                : double.tryParse('${lrs['usdAmount']}') ?? 0,
        info: lrs['info']?.toString() ?? "",
        disabled: lrs['disabled'] ?? false,
      );
    }).toList();
  }

  Future<void> createRemittanceTransaction(BuildContext context) async {
    log("creating");
    isLoading = true;
    transactionError = null;
    notifyListeners();

    // Always update _amount from the latest invoice transfer amount before creating the transaction
    final latestAmount = getLatestTransferAmount();
    print('Updating _amount from latest invoice transferAmount: $latestAmount');
    _amount = latestAmount;

    final isEducationType =
        selectedRemittanceTypeId == "6332c5c737a25f1236f9f841";
    List<String> missingFields = [];

    if (selectedRemitterId == null) missingFields.add("Remitter");
    if (selectedBeneficiaryId == null) missingFields.add("Beneficiary");
    if (selectedRemittanceTypeId == null) missingFields.add("Remittance Type");
    if (selectedRemittanceSubTypeId == null)
      missingFields.add("Remittance Sub-Type");
    if (selectedCurrencyId == null) missingFields.add("Currency");
    if (purpose.isEmpty) missingFields.add("Purpose");
    if (_nostroCharge.isEmpty) missingFields.add("Nostro Charge");

    if (invoices.isEmpty && !(educationDeclaration && isEducationType)) {
      missingFields.add("Invoice or Education Declaration");
    }

    if (educationDeclaration && isEducationType) {
      if (educationDeclarationNumber == null ||
          educationDeclarationNumber!.isEmpty) {
        missingFields.add("Education Declaration Number");
      }
      if (educationDeclarationAmount <= 0) {
        missingFields.add("Education Declaration Amount");
      }
    }

    await _fetchAndProcessLrsData(context: context);

    // Ensure both LRS entries are always present in lrsList
    bool hasOutsideEntry = lrsList.any(
      (lrs) => lrs['info'] == 'Transaction Done outside the Pay2Remit in 24-25',
    );
    bool hasFromPay2RemitEntry = lrsList.any(
      (lrs) => lrs['info'] == 'Transaction Done from the Pay2Remit in 24-25',
    );

    log("LRS DATA: $lrsList");

    if (!hasOutsideEntry) {
      lrsList.insert(0, {
        'info': 'Transaction Done outside the Pay2Remit in 24-25',
        'amount': 0,
        'usdAmount': 0,
        'address': '',
        'dates': '',
        'addressPlaceHolder':
            'Enter comma separated Name and address of transactions done outside platform',
        'datesPlaceHolder':
            'Enter comma separated dates of transactions done outside platform',
        'disabled': false,
      });
    }

    if (!hasFromPay2RemitEntry) {
      lrsList.add({
        'info': 'Transaction Done from the Pay2Remit in 24-25',
        'amount': 0,
        'usdAmount': 0,
        'address': 'Xotik Travel and Forex Pvt. Ltd.',
        'dates': 'NA',
        'addressPlaceHolder':
            'Name and address will appear automatically after transaction completed.',
        'datesPlaceHolder':
            'Dates will appear automatically after transaction completed.',
        'disabled': true,
      });
    }

    // Pass all LRS entries regardless of content
    final lrsModels = buildLrsModels();
    log('Outgoing lrsModels: ${lrsModels.map((e) => e.toJson()).toList()}');

    if (missingFields.isNotEmpty) {
      transactionError = "Missing: ${missingFields.join(', ')}";
      isLoading = false;
      notifyListeners();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(transactionError!)));
      return;
    }

    log("Here There");

    // Validate invoice transfer amounts
    for (final invoice in invoices) {
      final double total = invoice['totalAmount'];
      final double paid = invoice['transferAmount'];
      if (paid > total) {
        transactionError = "Transfer amount cannot exceed invoice FX amount.";
        isLoading = false;
        notifyListeners();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(transactionError!)));
        return;
      }
    }

    try {
      final List<Invoice> invoiceModels =
          invoices.map((invoice) {
            // Safe reads
            final double total =
                (invoice['totalAmount'] as num?)?.toDouble() ?? 0.0;
            final double paid =
                (invoice['transferAmount'] as num?)?.toDouble() ?? 0.0;

            // Past remaining may be null/missing on the first transaction
            final bool hasPastRemaining =
                invoice.containsKey('remainingAmount') &&
                invoice['remainingAmount'] != null;

            final double pastRemaining =
                hasPastRemaining
                    ? (double.tryParse(invoice['remainingAmount'].toString()) ??
                        0.0)
                    : 0.0;

            if (pastRemaining == 0.0) {
              return Invoice(
                invoiceId: invoice['invoiceId'],
                totalAmount: total,
                remainingAmount: total - paid,
                paidAmount: paid,
                reason:
                    total - paid == 0.0
                        ? "Completed payment"
                        : "Advance / Partial payment",
                showReason: total - paid != 0, // show reason only when partial
              );
            }

            // Base remaining: if we have a past remaining (even 0), use it;
            // otherwise (first transaction) use the total.
            final double baseRemaining =
                hasPastRemaining ? pastRemaining : total;

            // Remaining after this payment (clamped to 0, handle overpay)
            final double newRemaining =
                (baseRemaining - paid) <= 0.0 ? 0.0 : (baseRemaining - paid);

            final bool isCompleted = newRemaining == 0.0;

            log("New Rem: $newRemaining");

            return Invoice(
              invoiceId: invoice['invoiceId'],
              totalAmount: total,
              remainingAmount: newRemaining,
              paidAmount: paid,
              reason:
                  isCompleted
                      ? "Completed payment"
                      : "Advance / Partial payment",
              showReason: !isCompleted, // show reason only when partial
            );
          }).toList();

      log(
        "Invoice models: ${invoiceModels[0].remainingAmount}, ${invoiceModels[0].reason}",
      );

      print('--- Creating Transaction ---');
      print('selectedRemitterId: $selectedRemitterId');
      print('selectedBeneficiaryId: $selectedBeneficiaryId');
      print('selectedRemittanceTypeId: $selectedRemittanceTypeId');
      print('selectedRemittanceSubTypeId: $selectedRemittanceSubTypeId');
      print('selectedIntermediaryId: $selectedIntermediaryId');
      print('selectedCurrencyId: $selectedCurrencyId');
      print('amount: $_amount');
      print('purpose: $purpose');
      print('nostroCharge: $_nostroCharge');
      print('invoices: $invoiceModels');
      log('lrsList: $lrsModels');
      print('educationDeclaration: $educationDeclaration');
      print('educationDeclarationNumber: $educationDeclarationNumber');
      print('educationDeclarationAmount: $educationDeclarationAmount');
      print('----------------------------');

      final model = TransactionCreateModel(
        remitterId: selectedRemitterId!,
        beneficiaryId: selectedBeneficiaryId!,
        remittanceTypeId: selectedRemittanceTypeId!,
        remittanceSubTypeId: selectedRemittanceSubTypeId!,
        intermediaryId: selectedIntermediaryId,
        currencyId: selectedCurrencyId!,
        amount: _amount,
        purpose: purpose,
        nostroCharge: _nostroCharge,
        invoices: invoiceModels,
        lrsList: lrsModels, // Only filled LRS entries
        educationDeclaration: isEducationType ? educationDeclaration : null,
        educationDeclarationNumber:
            (educationDeclaration && isEducationType)
                ? educationDeclarationNumber
                : null,
        educationDeclarationAmount:
            (educationDeclaration && isEducationType)
                ? educationDeclarationAmount
                : null,
      );

      log("here");

      final response = await _repo.createTransaction(model);
      log("here again");
      final transactionId = response["_id"];

      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) => UploadDocumentsView(
                transactionId: transactionId,
                esign: false,
              ),
        ),
      );

      log('✅ Transaction created: $response');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Transaction initiated successfully!")),
      );
    } catch (e) {
      log("❌ Error creating transaction: $e");
      transactionError = e.toString();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: " + e.toString())));
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Fetches LRS data from Pay2Remit, calculates the USD equivalent,
  /// and adds the formatted information to the viewModel.
  Future<void> _fetchAndProcessLrsData({required BuildContext context}) async {
    try {
      final selectedRemitter = remitters.firstWhere(
        (r) => r['_id'] == selectedRemitterId,
        orElse: () => <String, dynamic>{},
      );
      final pan = selectedRemitter['remitterPan'];

      log("PANCARD: $pan");
      // 1. Fetch LRS data for the given PAN
      await fetchPay2RemitLrsData(pan);

      // Early exit if there was an API error or no data was returned
      if (pay2RemitLrsError != null) {
        log('[LRS UI] API LRS error: ${pay2RemitLrsError!}');
        return;
      }

      if (pay2RemitLrsData == null) {
        log('[LRS UI] No LRS data returned for the given PAN.');
        return;
      }

      log("LRS Data Fetched: $pay2RemitLrsData");

      // 2. Calculate the USD amount
      double usdAmount = 0;
      final amountA = (pay2RemitLrsData!['amountA'] ?? 0).toDouble();

      if (amountA > 0) {
        // Use a local variable for the provider to limit scope
        final forexProvider = Provider.of<ForexRatesViewModel>(
          context,
          listen: false,
        );

        // Fetch rates only if they are not already available
        if (forexProvider.forexRates.isEmpty) {
          await forexProvider.fetchForexRates();
        }

        final usdRate = forexProvider.getExchangeRateFor('USD');

        // Assuming 'amountA' is in local currency (e.g., INR) and 'usdRate' is the
        // amount of local currency per 1 USD (e.g., 83.5), you should divide.
        // If your 'usdRate' is the inverse (e.g., 0.012), then multiplication is correct.
        if (usdRate > 0) {
          usdAmount = amountA / usdRate;
        }
      }

      // 3. Construct the LRS information map
      final lrsInfo = {
        'info': 'Transaction Done from the Pay2Remit in 24-25',
        'amount': pay2RemitLrsData!['amountA']?.toString() ?? '',
        'usdAmount': usdAmount,
        'address': pay2RemitLrsData!['address'] ?? '',
        'dates': pay2RemitLrsData!['date'] ?? '',
        'addressPlaceHolder':
            'Name and address will appear automatically after transaction completed.',
        'datesPlaceHolder':
            'Dates will appear automatically after transaction completed.',
        'disabled': true,
      };

      // 4. Add the processed data to the view model's state
      addLRSInfo(lrsInfo);
    } catch (e) {
      log(
        '[LRS UI] An unexpected error occurred in _fetchAndProcessLrsData: $e',
      );
      // Optionally, you can set an error state in your view model here
      // viewModel.setError("Failed to process LRS data.");
    }
  }

  // LRS data fetched from API for 'Transaction Done from Pay2Remit'
  Map<String, dynamic>? _pay2RemitLrsData;
  bool _isFetchingPay2RemitLrs = false;
  String? _pay2RemitLrsError;

  Map<String, dynamic>? get pay2RemitLrsData => _pay2RemitLrsData;
  bool get isFetchingPay2RemitLrs => _isFetchingPay2RemitLrs;
  String? get pay2RemitLrsError => _pay2RemitLrsError;

  Future<void> fetchPay2RemitLrsData(String pan) async {
    _isFetchingPay2RemitLrs = true;
    _pay2RemitLrsError = null;
    notifyListeners();
    try {
      // Use static PAN for TCS data fetching

      final data = await _repo.getTcsData(pan);

      _pay2RemitLrsData = data;
    } catch (e) {
      _pay2RemitLrsError = e.toString();
      _pay2RemitLrsData = null;
      print('[fetchPay2RemitLrsData] Error: $e');
    } finally {
      _isFetchingPay2RemitLrs = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    amountController.dispose();
    purposeController.dispose();
    super.dispose();
  }
}
