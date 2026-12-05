import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/authentication/controller/authentication_controller.dart';
import 'package:raiser_amc/ui/authentication/view/login_screen.dart';
import 'package:sizer/sizer.dart';

class ForgetPasswordOtpScreen extends StatefulWidget {
  final String? emailOrPhone;
  final String? otpToken;

  const ForgetPasswordOtpScreen({
    super.key,
    this.emailOrPhone,
    this.otpToken,
  });

  @override
  State<ForgetPasswordOtpScreen> createState() =>
      _ForgetPasswordOtpScreenState();
}

class _ForgetPasswordOtpScreenState extends State<ForgetPasswordOtpScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController otpController = TextEditingController();

  String? _otpToken;
  Timer? _resendTimer;
  int _resendSeconds = 60;

  @override
  void initState() {
    super.initState();
    _otpToken = widget.otpToken;
    _startResendTimer();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    if (mounted) {
      setState(() {
        _resendSeconds = 60;
      });
    }
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() {
          _resendSeconds = 0;
        });
      } else {
        setState(() {
          _resendSeconds--;
        });
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    otpController.dispose();
    super.dispose();
  }

  Future<void> verifyOtp() async {
    FocusScope.of(context).unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final otp = otpController.text.trim();

    final authController = Get.isRegistered<AuthenticationController>()
        ? Get.find<AuthenticationController>()
        : Get.put(AuthenticationController());

    await authController.verifyResetOtp(
      otp: otp,
      otpToken: _otpToken ?? widget.otpToken,
    );
  }

  Future<void> clearOtp() async {
    if (_resendSeconds > 0) return;

    otpController.clear();

    final phone = (widget.emailOrPhone ?? '').trim();
    if (phone.isEmpty) {
      AppSnackbar.show(
        title: 'Error',
        message: 'Mobile number not found.',
        isSuccess: false,
      );
      return;
    }

    final authController = Get.isRegistered<AuthenticationController>()
        ? Get.find<AuthenticationController>()
        : Get.put(AuthenticationController());

    final newToken = await authController.forgotPasswordOtp(
      phoneNumber: phone,
      isResend: true,
    );
    if (newToken != null && newToken.isNotEmpty) {
      _otpToken = newToken;
      _startResendTimer();
    }
  }

  Widget buildLogo() {
    return Column(
      children: [
        Container(
          height: 23.w,
          width: 23.w,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF2563EB),
                Color(0xFF1D4ED8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 22,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: Center(
            child: Text(
              'R',
              style: TextStyle(
                fontSize: 29.sp,
                fontFamily: AppFonts.bold,
                color: AppColors.white,
              ),
            ),
          ),
        ),
        SizedBox(height: 1.8.h),
        Text(
          'RAISER AMC',
          style: TextStyle(
            fontSize: 17.sp,
            fontFamily: AppFonts.bold,
            color: AppColors.textPrimary,
            letterSpacing: 1.5,
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          'AMC MANAGEMENT SYSTEM',
          style: TextStyle(
            fontSize: 14.sp,
            fontFamily: AppFonts.medium,
            color: AppColors.textSecondary,
            letterSpacing: 1.8,
          ),
        ),
      ],
    );
  }

  Widget buildVerificationCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 5.w,
        vertical: 3.5.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.045),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Container(
              height: 17.w,
              width: 17.w,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.mark_email_read_rounded,
                size: 24.sp,
                color: AppColors.white,
              ),
            ),

            SizedBox(height: 2.5.h),

            Text(
              'Verify Your Identity',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19.sp,
                fontFamily: AppFonts.bold,
                color: AppColors.textPrimary,
              ),
            ),

            SizedBox(height: 1.h),

            Text(
              'We have sent a 4-digit verification code to your registered email or mobile number.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5.sp,
                height: 1.6,
                fontFamily: AppFonts.regular,
                color: AppColors.textSecondary,
              ),
            ),

            if (widget.emailOrPhone != null &&
                widget.emailOrPhone!.trim().isNotEmpty) ...[
              SizedBox(height: 1.8.h),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 3.w,
                  vertical: 1.2.h,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 18.sp,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 2.w),
                    Flexible(
                      child: Text(
                        widget.emailOrPhone!.trim(),
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontFamily: AppFonts.semiBold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            SizedBox(height: 3.h),

            // CustomTextField for 4-digit OTP Code
            CustomTextField(
              label: 'Verification OTP Code',
              hintText: 'Enter 4-digit OTP',
              prefixIcon: Icons.key_outlined,
              controller: otpController,
              inputType: TextInputType.number,
              maxLength: 4,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter 4-digit OTP code';
                }
                if (value.trim().length != 4) {
                  return 'Please enter a valid 4-digit OTP';
                }
                return null;
              },
            ),

            SizedBox(height: 1.5.h),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Didn't receive the code? ",
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontFamily: AppFonts.regular,
                    color: AppColors.textSecondary,
                  ),
                ),
                GestureDetector(
                  onTap: _resendSeconds > 0 ? null : clearOtp,
                  child: Text(
                    _resendSeconds > 0
                        ? 'Resend in ${_resendSeconds}s'
                        : 'Resend OTP',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontFamily: AppFonts.bold,
                      color: _resendSeconds > 0
                          ? AppColors.textSecondary
                          : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 3.h),

            // CustomButton for Verify & Reset Password
            CustomButton(
              text: 'Verify & Reset Password',
              width: double.infinity,
              height: 5.8.h,
              fontSize: 14.5.sp,
              showArrow: true,
              onPressed: verifyOtp,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Column(
              children: [
                SizedBox(height: 5.h),

                buildLogo(),

                SizedBox(height: 5.h),

                buildVerificationCard(),

                SizedBox(height: 3.h),

                GestureDetector(
                  onTap: () {
                    Get.offAll(() => const LoginScreen());
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 5.w,
                      vertical: 1.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_back_rounded,
                          size: 16.sp,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 2.w),
                        Text(
                          'Back to Login',
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontFamily: AppFonts.semiBold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 3.h),

                Text(
                  'Secure Authentication • Raiser AMC',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontFamily: AppFonts.regular,
                    color: AppColors.textSecondary,
                  ),
                ),

                SizedBox(height: 2.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
