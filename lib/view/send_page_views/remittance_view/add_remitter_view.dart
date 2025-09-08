// ignore_for_file: use_build_context_synchronously

import 'package:credbird/viewmodel/send_page_viewmodels/remitter_provider.dart';
import 'package:credbird/utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';

class AddRemitterScreen extends StatefulWidget {
  const AddRemitterScreen({super.key});

  @override
  State<AddRemitterScreen> createState() => _AddRemitterScreenState();
}

class _AddRemitterScreenState extends State<AddRemitterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _panController = TextEditingController();
  final _accountController = TextEditingController();
  final _ifscController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _countryController = TextEditingController(); // Default is now empty
  final _pinController = TextEditingController();
  final _remitterTypeController = TextEditingController(text: 'Self');
  final _relationshipController = TextEditingController();
  final _travellerFullNameController = TextEditingController();
  final _passportNoController = TextEditingController();
  final _studentPlaceOfIssueController = TextEditingController();
  final _studentDateOfIssueController = TextEditingController();
  final _studentDateOfExpiryController = TextEditingController();
  final _studentAddressController = TextEditingController();
  final _remitterAddressProofController = TextEditingController();
  final _placeOfIssueController = TextEditingController();
  final _dateOfIssueController = TextEditingController();
  final _dateOfExpiryController = TextEditingController();
  final _nameController = TextEditingController();
  final _accountNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final remitterProvider = Provider.of<RemitterProvider>(
        context,
        listen: false,
      );
      remitterProvider.clearState();
    });
  }

  @override
  void dispose() {
    _panController.clear();
    _accountController.clear();
    _ifscController.clear();
    _emailController.clear();
    _mobileController.clear();
    _addressController.clear();
    _cityController.clear();
    _stateController.clear();
    _countryController.clear();
    _pinController.clear();
    _relationshipController.clear();
    _travellerFullNameController.clear();
    _passportNoController.clear();
    _studentPlaceOfIssueController.clear();
    _studentDateOfIssueController.clear();
    _studentDateOfExpiryController.clear();
    _studentAddressController.clear();
    _remitterAddressProofController.clear();
    _placeOfIssueController.clear();
    _dateOfIssueController.clear();
    _dateOfExpiryController.clear();
    _nameController.clear();
    _accountNameController.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final remitterProvider = Provider.of<RemitterProvider>(context);

    return Scaffold(
      backgroundColor: const Color(
        0xFF1E88E5,
      ), // Blue background like reference
      appBar: AppBar(
        title: const Text(
          "Add remitter",
          style: TextStyle(
            fontFamily: 'Roboto',
            fontWeight: FontWeight.w500,
            color: Colors.white,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.transparent,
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
      body: Column(
        children: [
          // Header section with information
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Add remitter",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Important note: If the student or traveller is making a payment from his or her own account, then choose Remitter as 'Self', but if a payment needs to be made through the account of the guardian, then choose Remitter as 'Guardian'.",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                // Save button
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () async {
                      final remitterProvider = Provider.of<RemitterProvider>(
                        context,
                        listen: false,
                      );
                      remitterProvider.clearState();
                      if (_formKey.currentState!.validate()) {
                        // If Guardian, passportNo is required
                        if (_remitterTypeController.text == 'Guardian' &&
                            _passportNoController.text.trim().isEmpty) {
                          print(
                            '[Remitter] Passport number is required for Guardian',
                          );
                          SnackBarUtils.showSnackBar(
                            context,
                            message: 'Passport number is required for Guardian',
                            isError: true,
                          );
                          return;
                        }
                        // Set remitterAddressProof automatically
                        String remitterAddressProof;
                        if (_remitterTypeController.text == 'Self') {
                          remitterAddressProof =
                              _passportNoController.text.trim();
                        } else {
                          remitterAddressProof =
                              _remitterAddressProofController.text.trim();
                        }
                        await remitterProvider.createRemitter(
                          remitterType: _remitterTypeController.text,
                          pan: _panController.text.trim(),
                          accountNumber: _accountController.text.trim(),
                          Ifsc: _ifscController.text.trim(),
                          email: _emailController.text.trim(),
                          mobile: _mobileController.text.trim(),
                          address: _addressController.text.trim(),
                          city: _cityController.text.trim(),
                          state: _stateController.text.trim(),
                          country: _countryController.text.trim(),
                          pin: _pinController.text.trim(),
                          remitterAddressProof: remitterAddressProof,
                          placeOfIssue: _placeOfIssueController.text.trim(),
                          dateOfIssue: _dateOfIssueController.text.trim(),
                          dateOfExpiry: _dateOfExpiryController.text.trim(),
                          relationship: _relationshipController.text.trim(),
                          travellerFullName:
                              _travellerFullNameController.text.trim(),
                          passportNo: _passportNoController.text.trim(),
                          studentPlaceOfIssue:
                              _studentPlaceOfIssueController.text.trim(),
                          studentDateOfIssue:
                              _studentDateOfIssueController.text.trim(),
                          studentDateOfExpiry:
                              _studentDateOfExpiryController.text.trim(),
                          studentAddress: _studentAddressController.text.trim(),
                        );

                        if (remitterProvider.error != null) {
                          SnackBarUtils.showSnackBar(
                            context,
                            message: "Error: ${remitterProvider.error}",
                            isError: true,
                          );
                        } else {
                          SnackBarUtils.showSnackBar(
                            context,
                            message: "Remitter added successfully",
                          );
                          Navigator.pop(context);
                        }
                      }
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1E88E5),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      "Save",
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Form section with white background
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child:
                  remitterProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          child: ListView(
                            children: [
                              // Remitter Type Dropdown
                              _buildDropdownField(
                                "Remitter",
                                _remitterTypeController.text,
                                ['Self', 'Guardian'],
                                (value) {
                                  setState(() {
                                    _remitterTypeController.text = value!;
                                  });
                                },
                                isRequired: true,
                              ),

                              _buildTextField(
                                "Remitter PAN",
                                _panController,
                                isRequired: true,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[A-Z0-9]'),
                                  ),
                                  LengthLimitingTextInputFormatter(10),
                                  UpperCaseTextFormatter(),
                                ],
                                validator: (value) {
                                  final pan = value?.trim() ?? '';
                                  if (pan.isEmpty)
                                    return 'Please enter PAN Number';
                                  if (pan.length != 10)
                                    return 'PAN must be 10 characters';
                                  if (!RegExp(
                                    r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$',
                                  ).hasMatch(pan))
                                    return 'Invalid PAN format';
                                  return null;
                                },
                                textCapitalization:
                                    TextCapitalization.characters,
                              ),

                              if (remitterProvider.panName != null)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Text(
                                    "PAN Name: ${remitterProvider.panName}",
                                    style: const TextStyle(
                                      color: Color(0xFF1E88E5),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                              _buildTextField(
                                "Remitter name",
                                _nameController,
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter remitter name';
                                  if (value.length < 3)
                                    return 'Name must be at least 3 characters';
                                  return null;
                                },
                              ),

                              _buildDropdownField(
                                "Remitter address proof",
                                _remitterTypeController.text == 'Self'
                                    ? "Passport"
                                    : "Aadhaar",
                                _remitterTypeController.text == 'Self'
                                    ? ["Passport"]
                                    : ["Aadhaar"],
                                (value) {},
                                isRequired: true,
                              ),

                              _buildTextField(
                                "Remitter/traveller passport no",
                                _passportNoController,
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter passport number';
                                  if (value.length < 6)
                                    return 'Passport number must be at least 6 characters';
                                  return null;
                                },
                              ),

                              if (_remitterTypeController.text == 'Self') ...[
                                _buildTextField(
                                  "Passport place of issue",
                                  _placeOfIssueController,
                                  isRequired: true,
                                ),
                                _buildDateField(
                                  "Passport date of issue(dd-mm-yyyy)",
                                  _dateOfIssueController,
                                  isRequired: true,
                                ),
                                _buildDateField(
                                  "Passport date of expiry(dd-mm-yyyy)",
                                  _dateOfExpiryController,
                                  isRequired: true,
                                ),
                              ] else ...[
                                _buildDropdownField(
                                  "Relationship",
                                  _relationshipController.text.isEmpty
                                      ? null
                                      : _relationshipController.text,
                                  [
                                    "FATHER",
                                    "STEP FATHER",
                                    "MOTHER",
                                    "STEP MOTHER",
                                    "SON",
                                    "STEP SON",
                                    "SON'S WIFE",
                                    "DAUGHTER",
                                    "DAUGHTER'S HUSBAND",
                                    "BROTHER",
                                    "STEP BROTHER",
                                    "SISTER",
                                    "STEP SISTER",
                                    "HUSBAND",
                                    "WIFE",
                                  ],
                                  (value) {
                                    setState(() {
                                      _relationshipController.text = value!;
                                    });
                                  },
                                  isRequired: true,
                                ),
                                _buildTextField(
                                  "Traveler Full Name",
                                  _travellerFullNameController,
                                ),
                                _buildTextField(
                                  "Student Place of Issue",
                                  _studentPlaceOfIssueController,
                                ),
                                _buildDateField(
                                  "Student Date of Issue",
                                  _studentDateOfIssueController,
                                ),
                                _buildDateField(
                                  "Student Date of Expiry",
                                  _studentDateOfExpiryController,
                                ),
                                _buildTextField(
                                  "Student Address",
                                  _studentAddressController,
                                ),
                                _buildTextField(
                                  "Aadhaar Number",
                                  _remitterAddressProofController,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(12),
                                  ],
                                  validator: (value) {
                                    if (value == null || value.isEmpty)
                                      return 'Please enter Aadhaar Number';
                                    if (value.length != 12)
                                      return 'Aadhaar must be 12 digits';
                                    return null;
                                  },
                                ),
                              ],

                              _buildTextField(
                                "Mobile no",
                                _mobileController,
                                isRequired: true,
                                keyboardType: TextInputType.phone,
                                validator: (value) {
                                  final mobile = value?.trim() ?? '';
                                  if (mobile.isEmpty)
                                    return 'Please enter mobile number';
                                  if (mobile.length != 10)
                                    return 'Mobile number must be 10 digits';
                                  if (!RegExp(r'^\d{10}$').hasMatch(mobile))
                                    return 'Mobile number must be 10 digits';
                                  return null;
                                },
                              ),

                              _buildTextField(
                                "Email address",
                                _emailController,
                                isRequired: true,
                                keyboardType: TextInputType.emailAddress,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter email';
                                  if (!value.contains('@'))
                                    return 'Invalid email address';
                                  return null;
                                },
                              ),

                              _buildTextField(
                                "Remitter's address",
                                _addressController,
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter address';
                                  return null;
                                },
                              ),

                              // Pin and City in same row
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildTextField(
                                      "Pin",
                                      _pinController,
                                      isRequired: true,
                                      keyboardType: TextInputType.number,
                                      validator: (value) {
                                        if (value == null || value.isEmpty)
                                          return 'Please enter PIN code';
                                        if (!RegExp(r'^\d{6}$').hasMatch(value))
                                          return 'PIN code must be 6 digits';
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: _buildTextField(
                                      "City",
                                      _cityController,
                                      isRequired: true,
                                      validator: (value) {
                                        if (value == null || value.isEmpty)
                                          return 'Please enter city';
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),

                              // State and Country in same row
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildTextField(
                                      "State",
                                      _stateController,
                                      isRequired: true,
                                      validator: (value) {
                                        if (value == null || value.isEmpty)
                                          return 'Please enter state';
                                        return null;
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: _buildTextField(
                                      "Country",
                                      _countryController,
                                      isRequired: true,
                                      inputFormatters: [
                                        UpperCaseTextFormatter(),
                                      ],
                                      validator: (value) {
                                        if (value == null || value.isEmpty)
                                          return 'Please enter country';
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),

                              _buildTextField(
                                "Account number",
                                _accountController,
                                isRequired: true,
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter account number';
                                  if (value.length < 8)
                                    return 'Account number must be at least 8 digits';
                                  return null;
                                },
                              ),

                              _buildTextField(
                                "IFSC",
                                _ifscController,
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter IFSC code';
                                  if (value.length != 11)
                                    return 'IFSC code must be 11 characters';
                                  return null;
                                },
                              ),

                              _buildTextField(
                                "Account name",
                                _accountNameController,
                                isRequired: true,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter account name';
                                  return null;
                                },
                              ),

                              const SizedBox(height: 32),

                              // Submit button
                              SizedBox(
                                width: double.infinity,
                                child: TextButton(
                                  onPressed: () async {
                                    // Same submit logic as original
                                    final remitterProvider =
                                        Provider.of<RemitterProvider>(
                                          context,
                                          listen: false,
                                        );
                                    remitterProvider.clearState();
                                    if (_formKey.currentState!.validate()) {
                                      // If Guardian, passportNo is required
                                      if (_remitterTypeController.text ==
                                              'Guardian' &&
                                          _passportNoController.text
                                              .trim()
                                              .isEmpty) {
                                        print(
                                          '[Remitter] Passport number is required for Guardian',
                                        );
                                        SnackBarUtils.showSnackBar(
                                          context,
                                          message:
                                              'Passport number is required for Guardian',
                                          isError: true,
                                        );
                                        return;
                                      }
                                      // Set remitterAddressProof automatically
                                      String remitterAddressProof;
                                      if (_remitterTypeController.text ==
                                          'Self') {
                                        remitterAddressProof =
                                            _passportNoController.text.trim();
                                      } else {
                                        remitterAddressProof =
                                            _remitterAddressProofController.text
                                                .trim();
                                      }
                                      await remitterProvider.createRemitter(
                                        remitterType:
                                            _remitterTypeController.text,
                                        pan: _panController.text.trim(),
                                        accountNumber:
                                            _accountController.text.trim(),
                                        Ifsc: _ifscController.text.trim(),
                                        email: _emailController.text.trim(),
                                        mobile: _mobileController.text.trim(),
                                        address: _addressController.text.trim(),
                                        city: _cityController.text.trim(),
                                        state: _stateController.text.trim(),
                                        country: _countryController.text.trim(),
                                        pin: _pinController.text.trim(),
                                        remitterAddressProof:
                                            remitterAddressProof,
                                        placeOfIssue:
                                            _placeOfIssueController.text.trim(),
                                        dateOfIssue:
                                            _dateOfIssueController.text.trim(),
                                        dateOfExpiry:
                                            _dateOfExpiryController.text.trim(),
                                        relationship:
                                            _relationshipController.text.trim(),
                                        travellerFullName:
                                            _travellerFullNameController.text
                                                .trim(),
                                        passportNo:
                                            _passportNoController.text.trim(),
                                        studentPlaceOfIssue:
                                            _studentPlaceOfIssueController.text
                                                .trim(),
                                        studentDateOfIssue:
                                            _studentDateOfIssueController.text
                                                .trim(),
                                        studentDateOfExpiry:
                                            _studentDateOfExpiryController.text
                                                .trim(),
                                        studentAddress:
                                            _studentAddressController.text
                                                .trim(),
                                      );

                                      if (remitterProvider.error != null) {
                                        SnackBarUtils.showSnackBar(
                                          context,
                                          message:
                                              "Error: ${remitterProvider.error}",
                                          isError: true,
                                        );
                                      } else {
                                        SnackBarUtils.showSnackBar(
                                          context,
                                          message:
                                              "Remitter added successfully",
                                        );
                                        Navigator.pop(context);
                                      }
                                    }
                                  },
                                  style: TextButton.styleFrom(
                                    backgroundColor: const Color(0xFF1E88E5),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text(
                                    "Submit",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    bool isRequired = false,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        validator: validator,
        textCapitalization: textCapitalization,
        style: const TextStyle(fontSize: 16, color: Colors.black87),
        decoration: InputDecoration(
          labelText: isRequired ? "$label *" : label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
          border: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF1E88E5), width: 2),
          ),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
      ),
    );
  }

  Widget _buildDropdownField(
    String label,
    String? value,
    List<String> items,
    void Function(String?) onChanged, {
    bool isRequired = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        value: items.contains(value) ? value : null,
        items:
            items
                .map(
                  (String item) => DropdownMenuItem<String>(
                    value: item,
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                )
                .toList(),
        onChanged: onChanged,
        validator:
            isRequired
                ? (value) =>
                    value == null || value.isEmpty
                        ? 'Please select $label'
                        : null
                : null,
        decoration: InputDecoration(
          labelText: isRequired ? "$label *" : label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
          border: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF1E88E5), width: 2),
          ),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
        icon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
      ),
    );
  }

  Widget _buildDateField(
    String label,
    TextEditingController controller, {
    bool isRequired = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        readOnly: true,
        style: const TextStyle(fontSize: 16, color: Colors.black87),
        decoration: InputDecoration(
          labelText: isRequired ? "$label *" : label,
          labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
          border: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF1E88E5), width: 2),
          ),
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
        ),
        onTap: () async {
          final DateTime? picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(1900),
            lastDate: DateTime(2100),
          );
          if (picked != null) {
            controller.text =
                "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
          }
        },
        validator:
            isRequired
                ? (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select $label';
                  }
                  final now = DateTime.now();
                  final date = DateTime.tryParse(value);
                  if (date == null) return 'Invalid date';
                  if (label.contains('Issue') && date.isAfter(now)) {
                    return 'Date of Issue cannot be in the future';
                  }
                  if (label.contains('Expiry') && date.isBefore(now)) {
                    return 'Date of Expiry cannot be in the past';
                  }
                  return null;
                }
                : null,
      ),
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
