
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/ui/authentication/controller/authentication_controller.dart';
import 'package:raiser_amc/ui/authentication/view/login_screen.dart';
import 'package:sizer/sizer.dart';

class OtpVerifyScreen extends StatefulWidget {
  final bool isLoginOtp;
  final String? mobileNumber;
  final String? otpToken;

  const OtpVerifyScreen({
    super.key,
    this.isLoginOtp = false,
    this.mobileNumber,
    this.otpToken,
  });

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  final List<TextEditingController> otpControllers =
  List.generate(4, (_) => TextEditingController());

  final List<FocusNode> otpFocusNodes =
  List.generate(4, (_) => FocusNode());

  String? _otpToken;
  Timer? _resendTimer;
  int _resendSeconds = 60;

  @override
  void initState() {
    super.initState();
    _otpToken = widget.otpToken;
    _startResendTimer();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        otpFocusNodes[0].requestFocus();
      }
    });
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
    for (final controller in otpControllers) {
      controller.dispose();
    }

    for (final node in otpFocusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  
  Future<void> verifyOtp() async {
    final otp = otpControllers.map((e) => e.text).join();

    if (otp.length != 4) {
      AppSnackbar.show(
        title: 'Invalid OTP',
        message: 'Please enter a valid 4 digit OTP',
        isSuccess: false,
      );

      otpFocusNodes[0].requestFocus();
      return;
    }

    FocusScope.of(context).unfocus();

    final authController = Get.isRegistered<AuthenticationController>()
        ? Get.find<AuthenticationController>()
        : Get.put(AuthenticationController());

    await authController.verifyOtp(
      otp: otp,
      otpToken: _otpToken ?? widget.otpToken,
    );
  }

  // CLEAR OTP & RESEND
  Future<void> clearOtp() async {
    if (_resendSeconds > 0) return;

    for (final controller in otpControllers) {
      controller.clear();
    }

    otpFocusNodes[0].requestFocus();

    final phone = (widget.mobileNumber ?? '').trim();
    if (phone.isEmpty) return;

    final authController = Get.isRegistered<AuthenticationController>()
        ? Get.find<AuthenticationController>()
        : Get.put(AuthenticationController());

    final newToken = await authController.loginOtp(
      phoneNumber: phone,
      isResend: true,
    );
    if (newToken != null && newToken.isNotEmpty) {
      _otpToken = newToken;
      _startResendTimer();
    }
  }

  // OTP BOXES
  Widget buildOtpBoxes() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(4, (index) {
        return SizedBox(
          width: 14.w,
          height: 7.h,
          child: TextField(
            controller: otpControllers[index],
            focusNode: otpFocusNodes[index],
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            textInputAction: index == 3
                ? TextInputAction.done
                : TextInputAction.next,
            maxLength: 1,
            autofillHints: index == 0
                ? const [AutofillHints.oneTimeCode]
                : null,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(1),
            ],
            style: TextStyle(
              fontSize: 20.sp,
              fontFamily: AppFonts.bold,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              counterText: '',
              filled: true,
              fillColor: AppColors.white,
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.border,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: AppColors.primary,
                  width: 1.5,
                ),
              ),
            ),
            onChanged: (value) {
              if (value.isNotEmpty) {
                if (index < 3) {
                  otpFocusNodes[index + 1].requestFocus();
                } else {
                  FocusScope.of(context).unfocus();
                }
              } else {
                if (index > 0) {
                  otpFocusNodes[index - 1].requestFocus();
                }
              }
            },
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.w),
            child: Column(
              children: [
                SizedBox(height: 4.h),

                // LOGO HEADER
                Center(
                  child: Column(
                    children: [
                      Container(
                        height: 25.w,
                        width: 25.w,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF3978FF),
                              Color(0xFF4F46E5),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(
                                alpha: 0.25,
                              ),
                              blurRadius: 15,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            'R',
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontFamily: AppFonts.bold,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: 2.h),

                      Text(
                        'RAISER AMC',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontFamily: AppFonts.bold,
                          color: AppColors.primary,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 4.h),

                // VERIFICATION ICON
                Icon(
                  Icons.verified_user_outlined,
                  size: 38.sp,
                  color: AppColors.primary,
                ),

                SizedBox(height: 2.h),

                Text(
                  'Mobile OTP Verification',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontFamily: AppFonts.bold,
                    color: AppColors.textPrimary,
                  ),
                ),

                SizedBox(height: 1.h),

                Text(
                  'Enter the 4 digit OTP sent to',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: AppFonts.regular,
                    color: AppColors.textSecondary,
                  ),
                ),

                if (widget.mobileNumber != null &&
                    widget.mobileNumber!.isNotEmpty) ...[
                  SizedBox(height: 0.5.h),

                  Text(
                    '+91 ${widget.mobileNumber}',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontFamily: AppFonts.semiBold,
                      color: AppColors.primary,
                    ),
                  ),
                ],

                SizedBox(height: 3.5.h),

                // OTP INPUT BOXES
                buildOtpBoxes(),

                SizedBox(height: 2.h),

                // RESEND OTP BUTTON
                TextButton(
                  onPressed: _resendSeconds > 0 ? null : clearOtp,
                  child: Text(
                    _resendSeconds > 0
                        ? 'Resend OTP in ${_resendSeconds}s'
                        : 'Resend OTP',
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontFamily: AppFonts.semiBold,
                      color: _resendSeconds > 0
                          ? AppColors.textSecondary
                          : AppColors.primary,
                    ),
                  ),
                ),

                SizedBox(height: 3.h),

                // VERIFY BUTTON
                CustomButton(
                  text: 'Verify OTP',
                  width: double.infinity,
                  height: 5.8.h,
                  showArrow: true,
                  onPressed: verifyOtp,
                ),

                SizedBox(height: 2.5.h),

                // BACK TO LOGIN LINK
                GestureDetector(
                  onTap: () {
                    Get.offAll(() => const LoginScreen());
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.arrow_back_rounded,
                        size: 16.sp,
                        color: AppColors.primary,
                      ),

                      SizedBox(width: 1.5.w),

                      Text(
                        'Back to Login',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: AppFonts.semiBold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 3.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
