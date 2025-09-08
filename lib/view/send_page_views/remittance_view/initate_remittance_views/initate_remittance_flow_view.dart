// ignore_for_file: use_build_context_synchronously

import 'dart:developer';

import 'package:credbird/view/send_page_views/remittance_view/initate_remittance_views/invoice_details_view.dart';
import 'package:credbird/view/send_page_views/remittance_view/initate_remittance_views/lrs_info_view.dart';
import 'package:credbird/view/send_page_views/remittance_view/initate_remittance_views/transaction_details_step_view.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:credbird/viewmodel/send_page_viewmodels/send_money_provider.dart';
import 'package:credbird/viewmodel/profile_providers/kyc_provider.dart';
import 'package:lottie/lottie.dart';
import 'package:credbird/view/profile_views/kyc_view.dart';

class RemittanceFlow extends StatefulWidget {
  const RemittanceFlow({super.key});

  @override
  State<RemittanceFlow> createState() => _RemittanceFlowState();
}

class _RemittanceFlowState extends State<RemittanceFlow> {
  int _currentStep = 0;
  final PageController _pageController = PageController();
  bool _kycCheckComplete = false;
  bool _kycVerified = false;
  Map<String, dynamic> lastInvoiceData = {};

  @override
  void initState() {
    super.initState();
    _checkKYCStatus();
  }

  Future<void> _checkKYCStatus() async {
    final kycProvider = Provider.of<KYCProvider>(context, listen: false);
    await kycProvider.checkKYCStatus();
    setState(() {
      _kycVerified = kycProvider.isKYCDone;
      _kycCheckComplete = true;
    });

    if (_kycVerified) {
      Provider.of<SendMoneyViewModel>(
        context,
        listen: false,
      ).loadDropdownData();
    }
  }

  Widget _buildKYCPendingUI(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Add remitter",
          style: TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w500,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF1E88E5),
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
            icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Lottie.asset(
                'assets/kyc_animation.json',
                width: 200,
                height: 200,
                repeat: false,
              ),
              const SizedBox(height: 20),
              Text(
                "KYC Verification Required",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                "Please complete your KYC verification to initiate remittance transactions.",
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const KYCView()),
                    ).then((_) => _checkKYCStatus());
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Complete KYC Now",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCustomStepIndicator() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          _buildStepCircle(0, "1", "Transaction\ndetails"),
          _buildStepLine(0),
          _buildStepCircle(1, "2", "LRS\nInformations"),
          _buildStepLine(1),
          _buildStepCircle(2, "3", "Invoice\ndetails"),
        ],
      ),
    );
  }

  Widget _buildStepCircle(int stepIndex, String stepNumber, String stepTitle) {
    bool isActive = _currentStep >= stepIndex;
    bool isCurrent = _currentStep == stepIndex;

    return Expanded(
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? const Color(0xFF1E88E5) : Colors.grey[300],
              border:
                  isCurrent
                      ? Border.all(color: const Color(0xFF1E88E5), width: 2)
                      : null,
            ),
            child: Center(
              child: Text(
                stepNumber,
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.grey[600],
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            stepTitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: isActive ? const Color(0xFF1E88E5) : Colors.grey[600],
              fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepLine(int stepIndex) {
    bool isCompleted = _currentStep > stepIndex;

    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 30),
        color: isCompleted ? const Color(0xFF1E88E5) : Colors.grey[300],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_kycCheckComplete) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_kycVerified) {
      return _buildKYCPendingUI(context);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Add remitter",
          style: TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w500,
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF1E88E5),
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
            icon: const Icon(Icons.qr_code_scanner, color: Colors.white),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Container(
        color: Colors.grey[100],
        child: Column(
          children: [
            // Custom Step Indicator
            Container(
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text(
                      "Add remitter",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  _buildCustomStepIndicator(),
                  const SizedBox(height: 16),
                ],
              ),
            ),

            // Page Content
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  TransactionDetailsStep(
                    onContinue: () {
                      setState(() {
                        _currentStep++;
                      });
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.ease,
                      );
                    },
                  ),
                  LRSInformationStep(
                    onContinue: () async {
                      final lrsProvider = Provider.of<SendMoneyViewModel>(
                        context,
                        listen: false,
                      );
                      lastInvoiceData = await lrsProvider.getData();
                      setState(() {
                        _currentStep++;
                      });
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.ease,
                      );
                    },
                    onBack: () {
                      setState(() {
                        _currentStep--;
                      });
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.ease,
                      );
                    },
                  ),
                  InvoiceDetailsStep(
                    lastInvoiceData: lastInvoiceData,
                    onBack: () {
                      setState(() {
                        _currentStep--;
                      });
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.ease,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
