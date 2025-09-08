import 'dart:developer';

import 'package:credbird/model/auth_models/user_model.dart';
import 'package:credbird/model/user_models/addtional_details.dart';
import 'package:credbird/repositories/auth_repository/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthViewModel extends ChangeNotifier {
  bool _isLoggedIn = false;
  String? _userName;
  String? _userEmail;
  String? _userId;
  String? _dialCode;
  String? _phone;
  String? _userType;
  bool _rememberMe = false;
  User? _user;
  bool _isLoading = false;
  String? _error;
  final AuthRepository authRepository;
  AdditionalDetailsModel? _additionalDetails;
  String? _contactId;
  Map<String, dynamic>? _userProfile;
  String? _registrationId;
  String? _accountStatus;
  bool? _userProfileStatus;

  bool get isLoggedIn => _isLoggedIn;
  String? get userName {
    if (_userName == null || _userName!.trim().isEmpty) {
      return 'User';
    }
    return _userName;
  }

  String? get userEmail => _userEmail;
  String? get userId => _userId;
  String? get accountStatus => _accountStatus;
  bool? get userProfileStatus => _userProfileStatus;
  String? get dialCode => _dialCode;
  String? get phone => _phone;
  String? get userType => _userType;
  bool get rememberMe => _rememberMe;
  bool get isLoading => _isLoading;
  String? get error => _error;
  AdditionalDetailsModel? get additionalDetails => _additionalDetails;
  String? get contactId => _contactId;
  Map<String, dynamic>? get userProfile => _userProfile;
  String? get registrationId => _registrationId;
  set registrationId(String? value) => _registrationId = value;

  AuthViewModel(this.authRepository) {
    _loadUserSession();
  }

  Future<void> _loadUserSession() async {
    final prefs = await SharedPreferences.getInstance();
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _rememberMe = prefs.getBool('rememberMe') ?? false;
    _contactId = prefs.getString('contactId');
    _registrationId = prefs.getString('registrationId');

    await fetchBankDetail();

    if (_isLoggedIn) {
      log("fecthing user data");
      _user = User(
        id: prefs.getString('userId') ?? '',
        name: prefs.getString('userName') ?? '',
        email: prefs.getString('userEmail') ?? '',
        phone: prefs.getString('phone') ?? '',
        userType: prefs.getString('userType') ?? 'STUDENT',
        token: prefs.getString('token') ?? '',
        accountVerified: prefs.getBool('accountVerified') ?? false,
        isActive: prefs.getBool('isActive') ?? false,
        walletAmount: prefs.getDouble('walletAmount') ?? 0,
        lastOnline:
            prefs.getString('lastOnline') != null
                ? DateTime.tryParse(prefs.getString('lastOnline')!)
                : null,
      );
      _userId = _user?.id;
    }
    notifyListeners();
  }

  // Utility method to log all SharedPreferences data
  Future<void> logAllSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final allKeys = prefs.getKeys();
    debugPrint('--- SharedPreferences Contents ---');
    for (final key in allKeys) {
      final value = prefs.get(key);
      debugPrint(' [33m$key: $value [0m');
    }
    debugPrint('--- End of SharedPreferences ---');
  }

  Future<void> login({
    required String username,
    required String password,
    required bool rememberMe,
  }) async {
    if (username.isEmpty || password.isEmpty) {
      throw Exception('Username and password are required');
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await authRepository.login(
        username: username,
        password: password,
        rememberMe: rememberMe,
      );

      await _saveUserData(user, rememberMe);
      _isLoggedIn = true;
      _user = user;
      _rememberMe = rememberMe;
      _userId = user.id;

      // Store login time
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lastLoginTime', DateTime.now().toIso8601String());

      // Log all SharedPreferences data
      await logAllSharedPreferences();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String username,
    required String otp,
  }) async {
    if (username.isEmpty || otp.isEmpty) {
      throw Exception('Username and OTP are required');
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await authRepository.verifyOtp(
        username: username,
        otp: otp,
      );

      log("TempToken: $response");

      // For signup flow, don't automatically log in the user
      // The user should complete registration first
      // Only store the token temporarily for registration completion
      if (response['token'] != null) {
        // Store token temporarily without setting isLoggedIn = true
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', response['token']);
        await prefs.setString('tempToken', response['token']);
      }

      return response;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signup({
    required String email,
    required String password,
    required String dialCode,
    required String phone,
    required String userType,
  }) async {
    if (email.isEmpty || password.isEmpty || phone.isEmpty) {
      throw Exception('Email, password and phone are required');
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await authRepository.signup(
        email: email,
        password: password,
        dialCode: dialCode,
        phone: phone,
        userType: userType,
      );

      _user = user;
      _userId = user.id;
      // Do NOT fetchUserDetails here; it will be called when needed (e.g., in KYCView)
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signupwithoutOtp({
    required String email,
    required String password,
    required String dialCode,
    required String phone,
    required String userType,
  }) async {
    if (email.isEmpty || password.isEmpty || phone.isEmpty) {
      throw Exception('Email, password and phone are required');
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await authRepository.signupwithoutOtp(
        email: email,
        password: password,
        dialCode: dialCode,
        phone: phone,
        userType: userType,
      );
      _user = user;
      _userId = user.id;
      // Do NOT fetchUserDetails here; it will be called when needed (e.g., in KYCView)
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> completeRegistrationAndLogin({
    required String email,
    required String name,
    required String userType,
  }) async {
    _isLoading = true;
    _error = null;

    try {
      final prefs = await SharedPreferences.getInstance();
      final tempToken =
          prefs.getString('tempToken') ?? prefs.getString('token');

      if (tempToken == null) {
        throw Exception('No temporary token found. Please verify OTP again.');
      }

      // Create user object with the data from registration
      final user = User(
        id: '', // Will be set from API response
        name: name,
        email: email,
        phone: '', // Will be set from API response
        userType: userType,
        token: tempToken,
        accountVerified: true, // Since OTP is verified
        isActive: true,
        walletAmount: 0,
        lastOnline: DateTime.now(),
      );

      log("Okay..");

      // Save user data and log in
      await _saveUserData(user, false);
      _isLoggedIn = true;
      _user = user;
      _userId = user.id;
      _userName = user.name;
      _userEmail = user.email;
      _userType = user.userType;
      log("Okay.. 1");

      // Clear temporary token
      await prefs.remove('tempToken');

      log("Okay..2");
      await _loadUserSession();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveUserData(User user, bool rememberMe) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userId', user.id);
      await prefs.setString('userName', user.name);
      await prefs.setString('userEmail', user.email);
      await prefs.setString('phone', user.phone);
      await prefs.setString('userType', user.userType);
      await prefs.setString('token', user.token);
      await prefs.setBool('accountVerified', user.accountVerified);
      await prefs.setBool('isActive', user.isActive);
      await prefs.setDouble('walletAmount', user.walletAmount);
      if (user.lastOnline != null) {
        await prefs.setString('lastOnline', user.lastOnline!.toIso8601String());
      }
      await prefs.setBool('rememberMe', rememberMe);
      if (_registrationId != null) {
        await prefs.setString('registrationId', _registrationId!);
      }
      log("okay.. finally");
    } catch (e) {
      log("Hmm Error: $e");
    }
  }

  Future<bool> logout(BuildContext context) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Logout'),
                content: const Text('Are you sure you want to logout?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text(
                      'Logout',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
        ) ??
        false;

    if (confirmed) {
      final prefs = await SharedPreferences.getInstance();
      // Explicitly remove only user-related keys
      await prefs.remove('isLoggedIn');
      await prefs.remove('userId');
      await prefs.remove('userName');
      await prefs.remove('userEmail');
      await prefs.remove('phone');
      await prefs.remove('userType');
      await prefs.remove('token');
      await prefs.remove('accountVerified');
      await prefs.remove('isActive');
      await prefs.remove('walletAmount');
      await prefs.remove('lastOnline');
      await prefs.remove('rememberMe');
      await prefs.remove('registrationId');
      await prefs.remove('contactId');
      await prefs.remove('tempToken'); // Clear temporary token on logout
      // Add any other user-specific keys here if needed

      // Store logout time
      await prefs.setString('lastLogoutTime', DateTime.now().toIso8601String());

      _isLoggedIn = false;
      _user = null;
      _userId = null;
      _userName = null;
      _userEmail = null;
      _userType = null;
      _contactId = null;
      _registrationId = null;
      _additionalDetails = null;
      _userProfile = null;

      notifyListeners();
    }
    return confirmed;
  }

  Future<void> clearTemporaryToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('tempToken');
  }

  Future<void> updateProfile(
    String name,
    String email,
    String dialCode,
    String phone,
    String userType,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', name);
    await prefs.setString('userEmail', email);
    await prefs.setString('dialCode', dialCode);
    await prefs.setString('phone', phone);
    await prefs.setString('userType', userType);

    _userName = name;
    _userEmail = email;
    _dialCode = dialCode;
    _phone = phone;
    _userType = userType;
    notifyListeners();
  }

  Future<void> forgotPassword({required String email}) async {
    if (email.isEmpty) {
      throw Exception('Email is required');
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await authRepository.forgotPassword(email: email);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resetPassword({required String password, String? token}) async {
    if (password.isEmpty) {
      throw Exception('Password is required');
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await authRepository.resetPassword(password: password, token: token);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUserDetails() async {
    _isLoading = true;

    try {
      final response = await authRepository.getUserDetails();
      _userProfile = response; // Store the full response

      final userData = response['findUser'];
      final contactData =
          response['findContact']?.isNotEmpty == true
              ? response['findContact'][0]
              : null;

      _userName = userData['name'];
      _userEmail = userData['email'];
      _phone = userData['phone']?.toString();
      _userType = userData['userType'];
      _userId = userData['_id'];

      if (contactData != null) {
        _contactId = contactData['_id'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('contactId', _contactId!);
      }

      if (contactData != null) {
        _additionalDetails = AdditionalDetailsModel();
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userName', _userName ?? '');
      await prefs.setString('userEmail', _userEmail ?? '');
      await prefs.setString('phone', _phone ?? '');
      await prefs.setString('userType', _userType ?? 'STUDENT');
      await prefs.setString('userId', _userId ?? '');

      // Extract registration ID from the main response first
      if (response['findRegistration'] != null) {
        _registrationId = response['findRegistration']['_id']?.toString();
        debugPrint(
          '[fetchUserDetails] registrationId from main response: $_registrationId',
        );

        // Store registration ID in SharedPreferences if found
        if (_registrationId != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('registrationId', _registrationId!);
          debugPrint(
            '[fetchUserDetails] Registration ID saved to SharedPreferences: $_registrationId',
          );
        }
      }

      // Fetch registrationId from /myProfile as backup
      if (_registrationId == null) {
        try {
          final myProfile = await authRepository.getMyProfile();
          _registrationId =
              myProfile['registrationId']?.toString() ??
              myProfile['findRegistration']?['_id']?.toString();
          debugPrint(
            '[fetchUserDetails] registrationId from myProfile: $_registrationId',
          );

          // Store registration ID in SharedPreferences if found
          if (_registrationId != null) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('registrationId', _registrationId!);
            debugPrint(
              '[fetchUserDetails] Registration ID saved to SharedPreferences: $_registrationId',
            );
          }
        } catch (e) {
          debugPrint(
            '[fetchUserDetails] Failed to fetch registrationId from myProfile: ${e.toString()}',
          );
        }
      }

      debugPrint(
        '[fetchUserDetails] User profile stored: \\${_userProfile?['data']?['findRegistration']}\\',
      );
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      // rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateAdditionalDetails(AdditionalDetailsModel details) async {
    _isLoading = true;
    notifyListeners();

    try {
      await authRepository.updateAdditionalDetails(details);
      _additionalDetails = details;
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateContactDetails({
    required String name,
    required String email,
    required String mobile,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await authRepository.updateContactDetails(
        name: name,
        email: email,
        mobile: mobile,
        id: _contactId!,
      );

      _userName = name;
      _userEmail = email;
      _phone = mobile;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userName', name);
      await prefs.setString('userEmail', email);
      await prefs.setString('phone', mobile);

      if (_user != null) {
        _user = _user!.copyWith(name: name, email: email, phone: mobile);
      }
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String? getRegistrationId() {
    try {
      if (_userProfile != null && _userProfile!['findRegistration'] != null) {
        return _userProfile!['findRegistration']['_id'];
      }
    } catch (e) {
      debugPrint('Error getting registration ID from profile: $e');
    }
    return null;
  }

  Future<void> fetchBankDetail() async {
    try {
      final res = await authRepository.getProfileStatus();
      if (res.isNotEmpty) {
        _accountStatus = res['bankVerifiedStatus'];
        _userProfileStatus = res['accountVerified'];
      }
      log("Res:: $res");
    } catch (e) {
      log("$e");
    }
  }
}
