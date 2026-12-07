import 'dart:developer';

import 'package:dio/dio.dart' as dio;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/api_services/api_client.dart';
import 'package:raiser_amc/core/api_services/api_endpoint.dart';
import 'package:raiser_amc/core/api_services/const.dart';
import 'package:raiser_amc/core/network/internet_controller.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/utils/custom_error_dialog.dart';
import 'package:raiser_amc/core/utils/custom_loader.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/ui/authentication/modal/forget_password_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/forgetpassword_reset_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/login_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/login_otp_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/register_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/signup_otp_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/signup_otp_varified_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/verify_otp_modal.dart';
import 'package:raiser_amc/ui/authentication/modal/verify_reset_otp_modal.dart';
import 'package:raiser_amc/ui/authentication/view/forget_password_change.dart';
import 'package:raiser_amc/ui/authentication/view/forget_password_otp_screen.dart';
import 'package:raiser_amc/ui/authentication/view/login_screen.dart';
import 'package:raiser_amc/ui/authentication/view/otp_verify_screen.dart';
import 'package:raiser_amc/ui/company_profile/view/company_profile.dart';
import 'package:raiser_amc/ui/home_screen/view/client_home_screen.dart';
import 'package:raiser_amc/ui/home_screen/view/company_home_screen.dart';
import 'package:raiser_amc/ui/home_screen/view/technician_home_screen.dart';

class AuthenticationController extends GetxController {
  final RxBool isLoading = false.obs;
  final RxBool isLogoutLoading = false.obs;
  final GetConnect _api = GetConnect();

  // Stored registration fields across steps
  final RxString signupName = ''.obs;
  final RxString signupEmail = ''.obs;
  final RxString signupPhone = ''.obs;
  final RxString signupPassword = ''.obs;
  final RxString signupOtp = ''.obs;
  final RxString signupOtpToken = ''.obs;
  final RxString verifiedResetToken = ''.obs;
  final RxString fcmToken = ''.obs;

  String get _deviceType => GetPlatform.isIOS ? 'ios' : 'android';

  @override
  void onInit() {
    super.onInit();
    _initFcmToken();
  }

  Future<void> _initFcmToken() async {
    try {
      await FirebaseMessaging.instance.requestPermission();
      final String? token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.trim().isNotEmpty) {
        fcmToken.value = token.trim();
        log('FCM TOKEN FETCHED: ${fcmToken.value}');
      }
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
        if (newToken.trim().isNotEmpty) {
          fcmToken.value = newToken.trim();
        }
      });
    } catch (e) {
      log('FCM INIT ERROR: $e');
    }
  }

  Future<String> _getFcmToken() async {
    if (fcmToken.value.trim().isNotEmpty) {
      return fcmToken.value.trim();
    }
    try {
      final String? token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.trim().isNotEmpty) {
        fcmToken.value = token.trim();
      }
    } catch (e) {
      log('FCM TOKEN ERROR: $e');
    }
    return fcmToken.value.trim();
  }



  Future<void> login({required String email, required String password}) async {
    if (isLoading.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => login(email: email, password: password),
        );
      }
      return;
    }

    try {
      isLoading.value = true;
      CustomLoader.show(icon: Icons.lock_rounded);

      final String tokenForDevice = await _getFcmToken();
      final Map<String, dynamic> payload = {
        'email': email.trim(),
        'password': password,
        'fcmToken': tokenForDevice,
        'deviceType': _deviceType,
      };
      log('LOGIN URL: ${ApiEndpoint.login}');
      log('LOGIN PAYLOAD: $payload');

      final response = await ApiClient.dio.post(
        '/auth/login',
        data: payload,
        options: dio.Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      CustomLoader.hide();

      if (response.data is! Map) {
        AppSnackbar.show(
          title: 'Login Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.data as Map,
      );

      loginModal = LoginModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          loginModal?.statusCode == null || loginModal?.statusCode == 200;

      final bool statusSuccess = loginModal?.status?.toLowerCase() == 'success';

      log('LOGIN URL: ${ApiEndpoint.login}');
      log('LOGIN RESPONSE: $responseData');

      if (httpSuccess && apiSuccess && statusSuccess) {
        final String? accessToken = loginModal?.data?.accessToken;

        if (accessToken == null || accessToken.isEmpty) {
          AppSnackbar.show(
            title: 'Login Failed',
            message: 'Access token not received from server.',
            isSuccess: false,
          );
          return;
        }

        // SAVE LOGIN DATA IN SECURE STORAGE
        await SaveDataLocal.saveLoginData(responseData, email: email.trim());

        CustomLoader.hide();

        AppSnackbar.show(
          title: 'Login Successful',
          message: loginModal?.message ?? 'Welcome back!',
          isSuccess: true,
        );

        if (SaveDataLocal.isTechnicianCached) {
          Get.offAll(() => const TechnicianHomeScreen());
        } else if (SaveDataLocal.isClientCached) {
          Get.offAll(() => const ClientHomeScreen());
        } else {
          Get.offAll(() => CompanyHomeScreen());
        }
      } else {
        AppSnackbar.show(
          title: 'Login Failed',
          message: loginModal?.message ?? 'Invalid email or password.',
          isSuccess: false,
        );
      }
    } catch (e) {
      log('LOGIN API ERROR: $e');
      CustomLoader.hide();

      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
    } finally {
      CustomLoader.hide();
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    if (isLogoutLoading.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => logout(),
        );
      }
      return;
    }

    try {
      isLogoutLoading.value = true;
      CustomLoader.show(icon: Icons.logout_rounded);


      final String? accessToken = await SaveDataLocal.getToken();

      if (accessToken == null || accessToken.isEmpty) {
        await SaveDataLocal.clearUserData();
        await ApiClient.clearCookies();
        CustomLoader.hide();

        Get.offAll(() => LoginScreen());
        return;
      }

      // 1. Remove FCM token on backend so push notifications stop for this device
      try {
        final String tokenForDevice = await _getFcmToken();
        if (tokenForDevice.isNotEmpty) {
          await ApiClient.dio.post(
            '/notifications/remove-token',
            data: {'token': tokenForDevice},
            options: dio.Options(
              headers: {'Authorization': 'Bearer $accessToken'},
              validateStatus: (status) => status != null && status < 500,
            ),
          );
        }
      } catch (e) {
        log('REMOVE FCM TOKEN ERROR: $e');
      }

      // 2. Call /auth/logout
      final response = await ApiClient.dio.post(
        '/auth/logout',
        data: {},
        options: dio.Options(
          headers: {'Authorization': 'Bearer $accessToken'},
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      log('LOGOUT URL: ${ApiEndpoint.logout}');
      log('LOGOUT RESPONSE: ${response.data}');
      CustomLoader.hide();

      String? serverMsg;
      if (response.data is Map) {
        serverMsg = (response.data as Map)['message']?.toString();
      }

      // 3. Always clear local storage & refresh cookie on logout
      await SaveDataLocal.clearUserData();
      await ApiClient.clearCookies();

      AppSnackbar.show(
        title: 'Logout Successful',
        message: serverMsg ?? 'Logged out successfully.',
        isSuccess: true,
      );

      Get.offAll(() => const LoginScreen());
      return;
    } catch (e) {
      log('LOGOUT API ERROR: $e');
      CustomLoader.hide();

      await SaveDataLocal.clearUserData();
      await ApiClient.clearCookies();
      Get.offAll(() => const LoginScreen());
    } finally {
      CustomLoader.hide();
      isLogoutLoading.value = false;
    }
  }

 Future<String?> loginOtp({
    required String phoneNumber,
    bool isResend = false,
  }) async {
    if (isLoading.value) return null;

    final String mobile = phoneNumber.trim();

    if (mobile.isEmpty) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'Please enter your mobile number.',
        isSuccess: false,
      );
      return null;
    }

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => loginOtp(phoneNumber: mobile, isResend: isResend),
        );
      }
      return null;
    }

    try {
      isLoading.value = true;
      CustomLoader.show(icon: Icons.lock_rounded);

      final response = await _api.post(
        ApiEndpoint.loginOtp,
        {
          'phone': mobile,
        },
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      log('LOGIN OTP URL: ${ApiEndpoint.loginOtp}');
      log('LOGIN OTP REQUEST: $mobile');
      log('LOGIN OTP RESPONSE: ${response.body}');
      CustomLoader.hide();

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'OTP Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return null;
      }

      final Map<String, dynamic> responseData =
      Map<String, dynamic>.from(response.body);

      loginOtpModal = LoginOtpModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
              response.statusCode! >= 200 &&
              response.statusCode! < 300;

      final bool apiSuccess =
          loginOtpModal?.statusCode == 200;

      final bool statusSuccess =
          loginOtpModal?.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        final String? otpToken = loginOtpModal?.data?.otpToken;

        if (otpToken == null || otpToken.isEmpty) {
          AppSnackbar.show(
            title: 'OTP Failed',
            message: 'OTP token not received from server.',
            isSuccess: false,
          );
          return null;
        }

        AppSnackbar.show(
          title: 'OTP Sent',
          message: loginOtpModal?.message ?? 'OTP sent successfully.',
          isSuccess: true,
        );

        if (!isResend) {
          Get.to(() => OtpVerifyScreen(
            isLoginOtp: true,
            mobileNumber: mobile,
            otpToken: otpToken,
          ));
        }

        return otpToken;
      } else {

        AppSnackbar.show(
          title: 'OTP Failed',
          message: loginOtpModal?.message ??
              responseData['message']?.toString() ??
              'Unable to send OTP. Please try again.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e) {
      log('LOGIN OTP API ERROR: $e');
      CustomLoader.hide();

      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return null;
    } finally {

      CustomLoader.hide();
      isLoading.value = false;
    }
  }


  Future<void> verifyOtp({required String otp, String? otpToken}) async {
    if (isLoading.value) return;

    final String code = otp.trim();
    if (code.length != 4) {
      AppSnackbar.show(
        title: 'Invalid OTP',
        message: 'Please enter a valid 4 digit OTP.',
        isSuccess: false,
      );
      return;
    }

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => verifyOtp(otp: code, otpToken: otpToken),
        );
      }
      return;
    }

    try {
      isLoading.value = true;
      CustomLoader.show(icon: Icons.lock_rounded);

      final String tokenForDevice = await _getFcmToken();
      final Map<String, dynamic> body = {
        'otp': code,
        if (otpToken != null && otpToken.trim().isNotEmpty)
          'otpToken': otpToken.trim(),
        'fcmToken': tokenForDevice,
        'deviceType': _deviceType,
      };

      final response = await ApiClient.dio.post(
        '/auth/verify-otp',
        data: body,
        options: dio.Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      CustomLoader.hide();

      log('VERIFY OTP URL: ${ApiEndpoint.verifyOtp}');
      log('VERIFY OTP REQUEST: $body');
      log('VERIFY OTP RESPONSE: ${response.data}');

      if (response.data is! Map) {
        AppSnackbar.show(
          title: 'Verification Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.data as Map,
      );

      verifyOtpModal = VerifyOtpModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          verifyOtpModal?.statusCode == null ||
          verifyOtpModal?.statusCode == 200;

      final bool statusSuccess =
          verifyOtpModal?.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        final String? accessToken = verifyOtpModal?.data?.accessToken;

        if (accessToken == null || accessToken.isEmpty) {
          AppSnackbar.show(
            title: 'Verification Failed',
            message: 'Access token not received from server.',
            isSuccess: false,
          );
          return;
        }

        // SAVE LOGIN DATA IN SECURE STORAGE
        await SaveDataLocal.saveLoginData(
          responseData,
          email: verifyOtpModal?.data?.user?.email ?? '',
        );

        AppSnackbar.show(
          title: 'Login Successful',
          message: verifyOtpModal?.message ?? 'Welcome back!',
          isSuccess: true,
        );

        if (SaveDataLocal.isTechnicianCached) {
          Get.offAll(() => const TechnicianHomeScreen());
        } else if (SaveDataLocal.isClientCached) {
          Get.offAll(() => const ClientHomeScreen());
        } else {
          Get.offAll(() => CompanyHomeScreen());
        }
      } else {
        AppSnackbar.show(
          title: 'Verification Failed',
          message:
              verifyOtpModal?.message ??
              responseData['message']?.toString() ??
              'Invalid OTP. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e) {
      log('VERIFY OTP API ERROR: $e');
      CustomLoader.hide();

      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
    } finally {
      CustomLoader.hide();
      isLoading.value = false;
    }
  }

  Future<SignupOtpModal?> sendSignupOtp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    if (isLoading.value) return null;

    signupName.value = name.trim();
    signupEmail.value = email.trim();
    signupPhone.value = phone.trim();
    signupPassword.value = password;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => sendSignupOtp(
            name: name,
            email: email,
            phone: phone,
            password: password,
          ),
        );
      }
      return null;
    }

    try {
      isLoading.value = true;
      CustomLoader.show(icon: Icons.sms_outlined);

      final Map<String, dynamic> body = {
        'phone': phone.trim(),
        'email': email.trim(),
      };

      final response = await _api.post(
        ApiEndpoint.otpRegister,
        body,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );
      CustomLoader.hide();

      log('SIGNUP OTP URL: ${ApiEndpoint.otpRegister}');
      log('SIGNUP OTP REQUEST: $body');
      log('SIGNUP OTP RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'OTP Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return null;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = SignupOtpModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;
      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        signupOtpModal = result;
        signupOtp.value = (result.data?.otp ?? '').trim();
        signupOtpToken.value = (result.data?.otpToken ?? '').trim();

        AppSnackbar.show(
          title: 'OTP Sent',
          message: result.message ?? 'OTP Sent successfully.',
          isSuccess: true,
        );
        return result;
      } else {
        AppSnackbar.show(
          title: 'OTP Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to send OTP.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e) {
      log('SIGNUP OTP API ERROR: $e');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return null;
    } finally {
      CustomLoader.hide();
      isLoading.value = false;
    }
  }

  Future<void> verifySignupOtpAndRegister({required String otp}) async {
    if (isLoading.value) return;

    final String code = otp.trim();
    if (code.length != 4) {
      AppSnackbar.show(
        title: 'Invalid OTP',
        message: 'Please enter a valid 4 digit OTP.',
        isSuccess: false,
      );
      return;
    }

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();
    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => verifySignupOtpAndRegister(otp: code),
        );
      }
      return;
    }

    try {
      isLoading.value = true;
      CustomLoader.show(icon: Icons.verified_user_outlined);

      // Step 1: Verify signup OTP silently
      final Map<String, dynamic> verifyBody = {
        'otp': code,
        if (signupOtpToken.value.trim().isNotEmpty)
          'otpToken': signupOtpToken.value.trim(),
      };

      final verifyResponse = await _api.post(
        ApiEndpoint.signupOtpVerified,
        verifyBody,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      log('VERIFY SIGNUP OTP URL: ${ApiEndpoint.signupOtpVerified}');
      log('VERIFY SIGNUP OTP BODY: $verifyBody');
      log('VERIFY SIGNUP OTP RESPONSE: ${verifyResponse.body}');

      if (verifyResponse.body is! Map) {
        CustomLoader.hide();
        AppSnackbar.show(
          title: 'Verification Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> verifyData = Map<String, dynamic>.from(
        verifyResponse.body,
      );
      final verifiedResult = SignupOtpVarifiedModal.fromJson(verifyData);

      final bool verifyHttpOk =
          verifyResponse.statusCode != null &&
          verifyResponse.statusCode! >= 200 &&
          verifyResponse.statusCode! < 300;
      final bool verifyApiOk =
          verifiedResult.statusCode == null || verifiedResult.statusCode == 200;
      final bool verifyStatusOk =
          verifiedResult.status?.toLowerCase() == 'success';

      if (!(verifyHttpOk &&
          verifyApiOk &&
          verifyStatusOk &&
          verifiedResult.data?.success != false)) {
        CustomLoader.hide();
        AppSnackbar.show(
          title: 'Verification Failed',
          message:
              verifiedResult.message ??
              verifyData['message']?.toString() ??
              'Invalid OTP. Please try again.',
          isSuccess: false,
        );
        return;
      }

      signupOtpVarifiedModal = verifiedResult;
      final String proofToken =
          (verifiedResult.data?.signupProofToken ?? '').trim();

      // Step 2: Register user
      final String nameVal = signupName.value.trim();
      final String tokenForDevice = await _getFcmToken();
      final Map<String, dynamic> registerBody = {
        'name': nameVal,
        'email': signupEmail.value.trim(),
        'phone': signupPhone.value.trim(),
        'password': signupPassword.value,
        'companyName': nameVal.isNotEmpty ? "$nameVal's Company" : 'My Company',
        if (proofToken.isNotEmpty) 'signupProofToken': proofToken,
        'fcmToken': tokenForDevice,
        'deviceType': _deviceType,
      };

      final registerResponse = await ApiClient.dio.post(
        '/auth/register',
        data: registerBody,
        options: dio.Options(
          validateStatus: (status) => status != null && status < 500,
        ),
      );

      CustomLoader.hide();

      log('REGISTER URL: ${ApiEndpoint.register}');
      log('REGISTER BODY: $registerBody');
      log('REGISTER STATUS: ${registerResponse.statusCode}');
      log('REGISTER RESPONSE: ${registerResponse.data}');

      if (registerResponse.data is! Map) {
        AppSnackbar.show(
          title: 'Registration Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> regData = Map<String, dynamic>.from(
        registerResponse.data as Map,
      );
      final regResult = RegisterModal.fromJson(regData);

      final bool regHttpOk =
          registerResponse.statusCode != null &&
          registerResponse.statusCode! >= 200 &&
          registerResponse.statusCode! < 300;
      final bool regApiOk =
          regResult.statusCode == null ||
          regResult.statusCode == 200 ||
          regResult.statusCode == 201;
      final bool regStatusOk = regResult.status?.toLowerCase() == 'success';

      if (regHttpOk && regApiOk && regStatusOk) {
        registerModal = regResult;
        final String? accessToken = regResult.data?.accessToken;
        if (accessToken == null || accessToken.isEmpty) {
          AppSnackbar.show(
            title: 'Registration Failed',
            message: 'Access token not received from server.',
            isSuccess: false,
          );
          return;
        }

        await SaveDataLocal.saveLoginData(
          regData,
          email: signupEmail.value.trim(),
        );

        AppSnackbar.show(
          title: 'Success',
          message: regResult.message ?? 'User registered successfully.',
          isSuccess: true,
        );

        Get.offAll(() => const CompanyProfile());
      } else {
        AppSnackbar.show(
          title: 'Registration Failed',
          message:
              regResult.message ??
              regData['message']?.toString() ??
              'Unable to register user.',
          isSuccess: false,
        );
      }
    } catch (e) {
      log('VERIFY SIGNUP / REGISTER ERROR: $e');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
    } finally {
      CustomLoader.hide();
      isLoading.value = false;
    }
  }

  Future<String?> forgotPasswordOtp({
    required String phoneNumber,
    bool isResend = false,
  }) async {
    if (isLoading.value) return null;

    final String mobile = phoneNumber.trim();

    if (mobile.isEmpty) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'Please enter your mobile number.',
        isSuccess: false,
      );
      return null;
    }

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => forgotPasswordOtp(
            phoneNumber: mobile,
            isResend: isResend,
          ),
        );
      }
      return null;
    }

    try {
      isLoading.value = true;
      CustomLoader.show(icon: Icons.lock_reset_rounded);

      final response = await _api.post(
        ApiEndpoint.forgatPassword,
        {'phone': mobile},
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      log('FORGOT PASSWORD OTP URL: ${ApiEndpoint.forgatPassword}');
      log('FORGOT PASSWORD OTP REQUEST: $mobile');
      log('FORGOT PASSWORD OTP STATUS: ${response.statusCode}');
      log('FORGOT PASSWORD OTP RESPONSE: ${response.body}');
      CustomLoader.hide();

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'OTP Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return null;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      forgetPasswordModal = ForgetPasswordModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          forgetPasswordModal?.statusCode == null ||
          forgetPasswordModal?.statusCode == 200;

      final bool statusSuccess =
          forgetPasswordModal?.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        final String? otpToken = forgetPasswordModal?.data?.otpToken;

        if (otpToken == null || otpToken.isEmpty) {
          AppSnackbar.show(
            title: 'OTP Failed',
            message: 'OTP token not received from server.',
            isSuccess: false,
          );
          return null;
        }

        AppSnackbar.show(
          title: 'OTP Sent',
          message:
              forgetPasswordModal?.data?.message ??
              forgetPasswordModal?.message ??
              'OTP sent to mobile phone.',
          isSuccess: true,
        );

        if (!isResend) {
          Get.to(
            () => ForgetPasswordOtpScreen(
              emailOrPhone: mobile,
              otpToken: otpToken,
            ),
          );
        }

        return otpToken;
      } else {
        AppSnackbar.show(
          title: 'OTP Failed',
          message:
              forgetPasswordModal?.message ??
              responseData['message']?.toString() ??
              'Unable to send OTP. Please try again.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e) {
      log('FORGOT PASSWORD OTP API ERROR: $e');
      CustomLoader.hide();

      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return null;
    } finally {
      CustomLoader.hide();
      isLoading.value = false;
    }
  }

  Future<String?> verifyResetOtp({
    required String otp,
    required String? otpToken,
  }) async {
    if (isLoading.value) return null;

    final String cleanOtp = otp.trim();
    if (cleanOtp.length != 4) {
      AppSnackbar.show(
        title: 'Invalid OTP',
        message: 'Please enter a valid 4-digit OTP.',
        isSuccess: false,
      );
      return null;
    }

    if (otpToken == null || otpToken.trim().isEmpty) {
      AppSnackbar.show(
        title: 'Session Expired',
        message: 'OTP token missing. Please request a new OTP.',
        isSuccess: false,
      );
      return null;
    }

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => verifyResetOtp(otp: cleanOtp, otpToken: otpToken),
        );
      }
      return null;
    }

    try {
      isLoading.value = true;
      CustomLoader.show(icon: Icons.verified_user_rounded);

      final response = await _api.post(
        ApiEndpoint.virifyResetOtp,
        {
          'otp': cleanOtp,
          'otpToken': otpToken.trim(),
        },
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      log('VERIFY RESET OTP URL: ${ApiEndpoint.virifyResetOtp}');
      log('VERIFY RESET OTP REQUEST: otp=$cleanOtp');
      log('VERIFY RESET OTP STATUS: ${response.statusCode}');
      log('VERIFY RESET OTP RESPONSE: ${response.body}');
      CustomLoader.hide();

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Verification Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return null;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      verifyResetOtpModal = VerifyResetOtpModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          verifyResetOtpModal?.statusCode == null ||
          verifyResetOtpModal?.statusCode == 200;

      final bool statusSuccess =
          verifyResetOtpModal?.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        final String? resetToken =
            verifyResetOtpModal?.data?.verifiedResetToken;

        if (resetToken == null || resetToken.isEmpty) {
          AppSnackbar.show(
            title: 'Verification Failed',
            message: 'Verified reset token not received from server.',
            isSuccess: false,
          );
          return null;
        }

        verifiedResetToken.value = resetToken;

        AppSnackbar.show(
          title: 'OTP Verified',
          message:
              verifyResetOtpModal?.message ?? 'OTP verified successfully.',
          isSuccess: true,
        );

        Get.to(() => ForgetPasswordChange(verifiedResetToken: resetToken));

        return resetToken;
      } else {
        AppSnackbar.show(
          title: 'Verification Failed',
          message:
              verifyResetOtpModal?.message ??
              responseData['message']?.toString() ??
              'Invalid or expired OTP. Please try again.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e) {
      log('VERIFY RESET OTP API ERROR: $e');
      CustomLoader.hide();

      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return null;
    } finally {
      CustomLoader.hide();
      isLoading.value = false;
    }
  }

  Future<void> resetPasswordWithOtp({
    required String newPassword,
    required String? otpToken,
  }) async {
    if (isLoading.value) return;

    final String cleanPassword = newPassword.trim();
    final String effectiveToken =
        (otpToken ?? '').trim().isNotEmpty
            ? otpToken!.trim()
            : verifiedResetToken.value.trim();

    if (cleanPassword.isEmpty) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'Please enter a new password.',
        isSuccess: false,
      );
      return;
    }

    if (effectiveToken.isEmpty) {
      AppSnackbar.show(
        title: 'Session Expired',
        message: 'Reset token missing. Please verify OTP again.',
        isSuccess: false,
      );
      return;
    }

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => resetPasswordWithOtp(
            newPassword: cleanPassword,
            otpToken: effectiveToken,
          ),
        );
      }
      return;
    }

    try {
      isLoading.value = true;
      CustomLoader.show(icon: Icons.lock_reset_rounded);

      final response = await _api.post(
        ApiEndpoint.resetPassword,
        {
          'newPassword': cleanPassword,
          'otp': null,
          'otpToken': effectiveToken,
        },
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      log('RESET PASSWORD URL: ${ApiEndpoint.resetPassword}');
      log('RESET PASSWORD STATUS: ${response.statusCode}');
      log('RESET PASSWORD RESPONSE: ${response.body}');
      CustomLoader.hide();

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Reset Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      forgetPasswordResetModal = ForgetPasswordResetModal.fromJson(
        responseData,
      );

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          forgetPasswordResetModal?.statusCode == null ||
          forgetPasswordResetModal?.statusCode == 200;

      final bool statusSuccess =
          forgetPasswordResetModal?.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        verifiedResetToken.value = '';

        AppSnackbar.show(
          title: 'Success',
          message:
              forgetPasswordResetModal?.message ??
              'Password reset successfully.',
          isSuccess: true,
        );

        Get.offAll(() => const LoginScreen());
      } else {
        AppSnackbar.show(
          title: 'Reset Failed',
          message:
              forgetPasswordResetModal?.message ??
              responseData['message']?.toString() ??
              'Unable to reset password. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e) {
      log('RESET PASSWORD API ERROR: $e');
      CustomLoader.hide();

      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
    } finally {
      CustomLoader.hide();
      isLoading.value = false;
    }
  }
}
