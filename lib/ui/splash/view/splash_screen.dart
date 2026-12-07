import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/api_services/api_client.dart';
import 'package:raiser_amc/core/notifications/notification_navigation_service.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/ui/authentication/view/login_screen.dart';
import 'package:raiser_amc/ui/home_screen/view/client_home_screen.dart';
import 'package:raiser_amc/ui/home_screen/view/company_home_screen.dart';
import 'package:raiser_amc/ui/home_screen/view/technician_home_screen.dart';
import 'package:sizer/sizer.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _pulseController;
  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _taglineFade;
  late final Animation<Offset> _taglineSlide;
  late final Animation<double> _footerFade;

  Future<void> _checkLoginSession() async {
    if (!mounted) return;

    try {
      final bool hasSession = await SaveDataLocal.hasLoginSession();
      if (!hasSession) {
        Get.offAll(() => const LoginScreen());
        return;
      }

      // If 24h accessToken expired locally, try refreshing via 7d refreshToken cookie
      final bool isAccessValid = await SaveDataLocal.isTokenValid();
      if (!isAccessValid) {
        final String? newToken = await ApiClient.refreshAccessToken();
        if (newToken == null || newToken.isEmpty) {
          await SaveDataLocal.clearUserData();
          await ApiClient.clearCookies();
          Get.offAll(() => const LoginScreen());
          return;
        }
      }

      // Valid saved session -> preload role & go directly to role Home Screen
      final String role = (await SaveDataLocal.getRole())
          .toString()
          .trim()
          .toLowerCase();

      if (role == 'technician') {
        Get.offAll(() => const TechnicianHomeScreen());
      } else if (role == 'client') {
        Get.offAll(() => const ClientHomeScreen());
      } else {
        Get.offAll(() => const CompanyHomeScreen());
      }

      await NotificationNavigationService.initListeners();
      await NotificationNavigationService.handleInitialMessageIfAny();
    } catch (e) {
      debugPrint('Splash Session Check Error: $e');
      Get.offAll(() => const LoginScreen());
    }
  }

  @override
  void initState() {
    super.initState();

    // Dark status bar icons on white background
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _logoFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutBack),
      ),
    );

    _titleFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.25, 0.75, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.25, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _taglineFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.45, 0.95, curve: Curves.easeOut),
    );
    _taglineSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.45, 0.95, curve: Curves.easeOutCubic),
      ),
    );

    _footerFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.55, 1.0, curve: Curves.easeIn),
    );

    _entranceController.forward();

    // 3 સેકન્ડ પછી Login અથવા Home Screen પર નેવિગેટ કરો
    Timer(const Duration(seconds: 3), () {
      _checkLoginSession();
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          // Subtle top-right & bottom-left soft ambient accents on white
          Positioned(
            top: -12.h,
            right: -18.w,
            child: Container(
              height: 36.h,
              width: 36.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.045),
              ),
            ),
          ),
          Positioned(
            bottom: -14.h,
            left: -20.w,
            child: Container(
              height: 38.h,
              width: 38.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.04),
              ),
            ),
          ),

          SafeArea(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  const Spacer(),

                  // 1. CENTER LOGO WITH PULSING RINGS
                  FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          final double ring1Scale =
                              1.0 + (_pulseController.value * 0.48);
                          final double ring1Alpha =
                              (1.0 - _pulseController.value) * 0.18;
                          final double ring2Progress =
                              (_pulseController.value + 0.5) % 1.0;
                          final double ring2Scale = 1.0 + (ring2Progress * 0.48);
                          final double ring2Alpha = (1.0 - ring2Progress) * 0.14;

                          return SizedBox(
                            height: 32.w,
                            width: 32.w,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Transform.scale(
                                  scale: ring1Scale,
                                  child: Container(
                                    height: 21.w,
                                    width: 21.w,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(26),
                                      color: AppColors.primary.withValues(
                                        alpha: ring1Alpha,
                                      ),
                                    ),
                                  ),
                                ),
                                Transform.scale(
                                  scale: ring2Scale,
                                  child: Container(
                                    height: 21.w,
                                    width: 21.w,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(26),
                                      color: AppColors.primary.withValues(
                                        alpha: ring2Alpha,
                                      ),
                                    ),
                                  ),
                                ),
                                child!,
                              ],
                            ),
                          );
                        },
                        child: Container(
                          height: 20.w,
                          width: 20.w,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                            ),
                            borderRadius: BorderRadius.circular(23),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.28),
                                blurRadius: 24,
                                spreadRadius: 0,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.verified_user_rounded,
                            size: 29.sp,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 2.2.h),

                  // 2. APP NAME: Raiser AMC
                  FadeTransition(
                    opacity: _titleFade,
                    child: SlideTransition(
                      position: _titleSlide,
                      child: Text(
                        'Raiser AMC',
                        style: TextStyle(
                          fontSize: 23.sp,
                          fontFamily: AppFonts.bold,
                          color: AppColors.textPrimary,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 0.8.h),

                  // 3. TAGLINE
                  FadeTransition(
                    opacity: _taglineFade,
                    child: SlideTransition(
                      position: _taglineSlide,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        child: Text(
                          'Contracts, Service Visits & Billing Operations',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontFamily: AppFonts.medium,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.2,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),

                  // 4. BOTTOM PROGRESS BAR & FOOTER
                  FadeTransition(
                    opacity: _footerFade,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 34.w,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                minHeight: 4,
                                backgroundColor: AppColors.primarySurface,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 1.8.h),
                          Text(
                            'Secure AMC Management',
                            style: TextStyle(
                              fontSize: 10.5.sp,
                              fontFamily: AppFonts.medium,
                              color: AppColors.textMuted,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
