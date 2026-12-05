import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/ui/authentication/view/login_screen.dart';
import 'package:raiser_amc/ui/home_screen/view/company_home_screen.dart';
import 'package:raiser_amc/ui/home_screen/view/technician_home_screen.dart';
import 'package:sizer/sizer.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  Future<void> _checkLoginSession() async {
    if (!mounted) return;

    try {
      final bool hasSession = await SaveDataLocal.hasLoginSession();
      if (!hasSession) {
        Get.offAll(() => const LoginScreen());
        return;
      }

      // Valid saved session -> preload role & go directly to role Home Screen
      final bool isTech = await SaveDataLocal.isTechnician();
      if (isTech) {
        Get.offAll(() => const TechnicianHomeScreen());
      } else {
        Get.offAll(() => const CompanyHomeScreen());
      }
    } catch (e) {
      debugPrint('Splash Session Check Error: $e');
      Get.offAll(() => const LoginScreen());
    }
  }

  @override
  void initState() {
    super.initState();

    // Status bar icons white રાખવા માટે
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _animationController.forward();

    // 3 સેકન્ડ પછી Login અથવા Home Screen પર નેવિગેટ કરો
    Timer(const Duration(seconds: 3), () {
      _checkLoginSession();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryDark, AppColors.primary],
          ),
        ),
        child: Column(
          children: [
            const Spacer(),

            // 1. CENTER LOGO, TITLE & SUBTITLE
            FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // White Rounded App Icon Box with Blue Verified Shield
                    Container(
                      height: 19.w,
                      width: 19.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.black.withOpacity(0.18),
                            blurRadius: 24,
                            spreadRadius: 0,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.verified_user_rounded,
                        size: 28.sp,
                        color: AppColors.primary,
                      ),
                    ),

                    SizedBox(height: 2.5.h),

                    // App Name: Raiser AMC
                    Text(
                      'Raiser AMC',
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.white,
                        letterSpacing: 0.4,
                      ),
                    ),

                    SizedBox(height: 0.8.h),

                    // Tagline: Contracts, Service Visits & Billing Operations
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      child: Text(
                        'Contracts, Service Visits & Billing Operations',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontFamily: AppFonts.regular,
                          color: AppColors.white.withOpacity(0.88),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),

            Padding(
              padding: EdgeInsets.only(bottom: 4.5.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Animated Thin White Progress Bar
                  SizedBox(
                    width: 32.w,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        minHeight: 3.5,
                        backgroundColor: AppColors.white.withOpacity(0.25),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.white,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 1.6.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
