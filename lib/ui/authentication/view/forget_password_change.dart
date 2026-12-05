import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/app_validators.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/authentication/controller/authentication_controller.dart';
import 'package:raiser_amc/ui/authentication/view/login_screen.dart';
import 'package:sizer/sizer.dart';

class ForgetPasswordChange extends StatefulWidget {
  final String? verifiedResetToken;

  const ForgetPasswordChange({
    super.key,
    this.verifiedResetToken,
  });

  @override
  State<ForgetPasswordChange> createState() => _ForgetPasswordChangeState();
}

class _ForgetPasswordChangeState extends State<ForgetPasswordChange> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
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
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }



  Widget _requirementItem(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 0.7.h),
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            size: 14.sp,
            color: AppColors.primary,
          ),
          SizedBox(width: 2.w),
          Text(
            text,
            style: TextStyle(
              fontSize: 10.5.sp,
              fontFamily: AppFonts.regular,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildResetCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 5.w,
        vertical: 3.5.h,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(23),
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
                'Create New Password',
                style: TextStyle(
                  fontSize: 19.sp,
                  fontFamily: AppFonts.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),

            SizedBox(height: 1.h),

            Text(
              'Your identity has been verified. Please create a strong new password for your account.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                height: 1.6,
                fontFamily: AppFonts.regular,
                color: AppColors.textSecondary,
              ),
            ),

            SizedBox(height: 3.h),

            // CustomTextField for New Password
            CustomTextField(
              label: 'New Password',
              hintText: 'Enter new password',
              prefixIcon: Icons.lock_outline_rounded,
              controller: passwordController,
              isPassword: true,
              validator: AppValidators.validatePassword,
            ),

            SizedBox(height: 2.2.h),

            // CustomTextField for Confirm Password
            CustomTextField(
              label: 'Confirm Password',
              hintText: 'Re-enter new password',
              prefixIcon: Icons.lock_outline_rounded,
              controller: confirmPasswordController,
              isPassword: true,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Please confirm your password';
                }
                if (val.trim() != passwordController.text.trim()) {
                  return 'Passwords do not match';
                }
                return null;
              },
            ),

            SizedBox(height: 3.h),

            Center(
              child: CustomButton(
                text: 'Reset Password',
                width: 50.w,
                fontSize: 15.sp,
                height: 5.5.h,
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

                  await authController.resetPasswordWithOtp(
                    newPassword: passwordController.text.trim(),
                    otpToken: widget.verifiedResetToken,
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

                buildResetCard(),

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
                    fontSize: 9.5.sp,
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
