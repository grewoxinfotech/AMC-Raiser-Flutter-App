import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/ui/notification/controller/notification_controller.dart';
import 'package:raiser_amc/ui/notification/view/notification_screen.dart';
import 'package:sizer/sizer.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';

class CustomAppBar extends StatelessWidget {
  final bool isMenu;
  final bool isBack;
  final bool isRightMenu;
  final bool showProfile;

  final String title;
  final String subtitle;

  final VoidCallback? onMenuTap;
  final VoidCallback? onBackTap;
  final VoidCallback? onRightMenuTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const CustomAppBar({
    super.key,
    this.isMenu = false,
    this.isBack = false,
    this.isRightMenu = false,
    this.showProfile = false,
    this.title = 'Raiser AMC',
    this.subtitle = '',
    this.onMenuTap,
    this.onBackTap,
    this.onRightMenuTap,
    this.onNotificationTap,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 8.5.h,
      padding: EdgeInsets.symmetric(horizontal: 3.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF8F8F8), Color(0xFFEFEFEF)],
          stops: [0.0, 0.65, 1.0],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: [
          // Main Black Shadow
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 18,
            spreadRadius: 1,
            offset: const Offset(0, 7),
          ),

          // Bottom Depth Shadow
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),

          // Top White Highlight
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.95),
            blurRadius: 7,
            offset: const Offset(-3, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          // LEFT SIDE: MENU / BACK / LOGO
          if (isMenu)
            _iconButton(
              icon: Icons.menu_rounded,
              onTap: onMenuTap,
              background: AppColors.primary,
              iconColor: AppColors.white,
            )
          else if (isBack)
            _iconButton(
              icon: Icons.arrow_back_rounded,
              onTap: onBackTap ?? () => Navigator.pop(context),
              background: AppColors.primary,
              iconColor: AppColors.white,
            )
          else
            Container(
              height: 10.w,
              width: 10.w,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryLight, AppColors.primaryDark],
                ),
                borderRadius: BorderRadius.circular(13),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 8,
                    offset: const Offset(2, 4),
                  ),
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.8),
                    blurRadius: 4,
                    offset: const Offset(-2, -2),
                  ),
                ],
              ),
              child: Icon(
                Icons.apartment_rounded,
                color: AppColors.white,
                size: 21.sp,
              ),
            ),

          SizedBox(width: 3.w),

          // TITLE AND SUBTITLE
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontFamily: AppFonts.bold,
                    color: AppColors.textPrimary,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),

          if (isBack && isRightMenu)
            _iconButton(
              icon: Icons.menu_rounded,
              onTap: onRightMenuTap ?? onMenuTap,
              background: AppColors.primary,
              iconColor: AppColors.white,
            )
          else if (!isBack) ...[
            Builder(
              builder: (context) {
                final NotificationController notificationController =
                    Get.isRegistered<NotificationController>()
                    ? Get.find<NotificationController>()
                    : Get.put(NotificationController(silentInit: true));
                return Obx(
                  () => _iconButton(
                    icon: Icons.notifications_none_rounded,
                    onTap:
                        onNotificationTap ??
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NotificationScreen(),
                            ),
                          );
                        },
                    background: AppColors.primary,
                    iconColor: AppColors.white,
                    badgeCount: notificationController.unreadCount.value,
                  ),
                );
              },
            ),

            if (showProfile) ...[
              SizedBox(width: 2.w),

              GestureDetector(
                onTap: onProfileTap,
                child: Container(
                  height: 9.5.w,
                  width: 9.5.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primaryLight, AppColors.primaryDark],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.45),
                      width: 1,
                    ),
                    // boxShadow: [
                    //   // Deep Black Shadow
                    //   BoxShadow(
                    //     color: Colors.black.withValues(alpha: 0.22),
                    //     blurRadius: 9,
                    //     spreadRadius: 0.5,
                    //     offset: const Offset(2, 5),
                    //   ),
                    //
                    //   // Soft Black Shadow
                    //   BoxShadow(
                    //     color: Colors.black.withValues(alpha: 0.08),
                    //     blurRadius: 12,
                    //     offset: const Offset(0, 3),
                    //   ),
                    //
                    //   // White Top Highlight
                    //   BoxShadow(
                    //     color: Colors.white.withValues(alpha: 0.75),
                    //     blurRadius: 5,
                    //     offset: const Offset(-2, -2),
                    //   ),
                    // ],
                  ),
                  child: Icon(
                    Icons.person,
                    size: 20.sp,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  // REUSABLE 3D BLACK & WHITE ICON BUTTON

  Widget _iconButton({
    required IconData icon,
    VoidCallback? onTap,
    required Color background,
    required Color iconColor,
    int badgeCount = 0,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.only(right: badgeCount > 0 ? 4 : 0),
        child: Container(
        height: 9.5.w,
        width: 9.5.w,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [background, AppColors.primaryDark],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.45),
            width: 1,
          ),
          // boxShadow: [
          //   // Deep Black Shadow
          //   BoxShadow(
          //     color: Colors.black.withValues(alpha: 0.22),
          //     blurRadius: 9,
          //     spreadRadius: 0.5,
          //     offset: const Offset(2, 5),
          //   ),
          //
          //   // Soft Black Shadow
          //   BoxShadow(
          //     color: Colors.black.withValues(alpha: 0.08),
          //     blurRadius: 12,
          //     offset: const Offset(0, 3),
          //   ),
          //
          //   // White Top Highlight
          //   BoxShadow(
          //     color: Colors.white.withValues(alpha: 0.75),
          //     blurRadius: 5,
          //     offset: const Offset(-2, -2),
          //   ),
          // ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 20.sp, color: iconColor),

            if (badgeCount > 0)
              Positioned(
                top: -5,
                right: -5,
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.20),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 9.5.sp,
                      fontFamily: AppFonts.bold,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      ),
    );
  }
}
