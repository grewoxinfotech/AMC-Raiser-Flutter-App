import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sizer/sizer.dart';

import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/app_validators.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/authentication/controller/authentication_controller.dart';
import 'package:raiser_amc/ui/authentication/view/login_screen.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController phoneController = TextEditingController();

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  Widget buildLogo() {
    return Column(
      children: [
        Container(
          height: 23.w,
          width: 23.w,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Center(
            child: Text(
              'R',
              style: TextStyle(
                fontSize: 30.sp,
                fontFamily: AppFonts.bold,
                color: Colors.white,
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
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget buildForgotCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.5.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 17.w,
                width: 17.w,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.09),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_reset_rounded,
                  color: AppColors.primary,
                  size: 32.sp,
                ),
              ),
            ),
            SizedBox(height: 2.5.h),
            Center(
              child: Text(
                'Forgot Password?',
                style: TextStyle(
                  fontSize: 19.sp,
                  fontFamily: AppFonts.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'No worries! Enter your registered mobile number. We will send you an OTP to reset your password.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                height: 1.6,
                fontFamily: AppFonts.regular,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 3.5.h),

            // CustomTextField for Mobile Number
            CustomTextField(
              label: 'Mobile Number',
              hintText: 'Enter mobile number',
              prefixIcon: Icons.phone_android_rounded,
              controller: phoneController,
              inputType: TextInputType.phone,
              validator: AppValidators.validatePhoneNumber,
            ),

            SizedBox(height: 3.h),

            Center(
              child: CustomButton(
                text: 'Send OTP',
                width: 50.w,
                height: 5.5.h,
                fontSize: 14.sp,
                showArrow: true,
                onPressed: () async {
                  FocusScope.of(context).unfocus();

                  if (!(_formKey.currentState?.validate() ?? false)) {
                    return;
                  }

                  final authController =
                      Get.isRegistered<AuthenticationController>()
                          ? Get.find<AuthenticationController>()
                          : Get.put(AuthenticationController());

                  await authController.forgotPasswordOtp(
                    phoneNumber: phoneController.text.trim(),
                  );
                },
              ),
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

                buildForgotCard(),

                SizedBox(height: 3.h),

                CustomButton(
                  text: 'Back to Login',
                  isOutlined: true,
                  textColor: AppColors.primary,
                  fontSize: 14.sp,
                  width: 50.w,
                  height: 5.5.h,
                  onPressed: () {
                    Get.offAll(() => const LoginScreen());
                  },
                ),



                SizedBox(height: 3.h),

                Text(
                  'Secure Authentication • Raiser AMC',
                  style: TextStyle(
                    fontSize: 12.sp,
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
