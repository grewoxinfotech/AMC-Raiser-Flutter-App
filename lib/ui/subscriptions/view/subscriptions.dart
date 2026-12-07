import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/currency_formatter.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/ui/subscriptions/controller/subscriptions_controller.dart';
import 'package:raiser_amc/ui/subscriptions/modal/subscriptions_modal.dart'
    as sub_modal;
import 'package:sizer/sizer.dart';

class Subscriptions extends StatefulWidget {
  const Subscriptions({super.key});

  @override
  State<Subscriptions> createState() => _SubscriptionsState();
}

class _SubscriptionsState extends State<Subscriptions> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final SubscriptionsController subscriptionsController = Get.put(
    SubscriptionsController(),
  );

  String _formatFullDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return raw;
    return DateFormat('MMMM dd, yyyy').format(dt.toLocal());
  }

  String _formatShortDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return raw;
    return DateFormat('MMM dd, yyyy').format(dt.toLocal());
  }

  String _formatDateRange(String? start, String? end) {
    if ((start == null || start.trim().isEmpty) &&
        (end == null || end.trim().isEmpty)) {
      return '—';
    }
    return '${_formatShortDate(start)} — ${_formatShortDate(end)}';
  }

  String _remainingDaysLabel(sub_modal.Subscriptions? sub) {
    if (sub == null || sub.endDate == null || sub.endDate!.trim().isEmpty) {
      return '0 days left';
    }
    final end = DateTime.tryParse(sub.endDate!.trim());
    if (end == null) return '0 days left';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endLocal = end.toLocal();
    final endDay = DateTime(endLocal.year, endLocal.month, endLocal.day);
    final int days = endDay.difference(today).inDays;
    if (days <= 0) return 'Expired';
    if (days == 1) return '1 day left';
    return '$days days left';
  }

  String _formatAmount(String? raw, String? symbol) {
    return CurrencyFormatter.format(raw, symbol: symbol ?? '₹');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'subscriptions'),
      bottomNavigationBar: const CustomBottomBar(selected: -1),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),
              CustomAppBar(
                title: 'Subscriptions',
                isBack: false,
                isMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ).paddingSymmetric(horizontal: 4.w),

              SizedBox(height: 2.h),

              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => subscriptionsController.refreshList(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 1.h,
                    ),

                    child: Obx(() {
                      final active = subscriptionsController.activeSubscription;
                      final history = subscriptionsController.items;
                      final plans = subscriptionsController.planList
                          .where((p) => p.isTrialPlan != true)
                          .toList();
                      final bool isCurrentActive =
                          (active?.status ?? '').trim().toLowerCase() ==
                          'active';
                      final String currencySymbol =
                          active?.company?.currencySymbol ?? '₹';
                      final String billingCycle =
                          (active?.billingCycle ??
                                  active?.plan?.billingCycle ??
                                  'Monthly')
                              .trim();
                      final String statusText =
                          (active?.status ?? '').trim().isNotEmpty
                          ? active!.status!.trim()
                          : 'Inactive';

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AMC Plan Management',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontFamily: AppFonts.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 0.6.h),
                          Text(
                            "Manage your company's subscription plan and view billing history.",
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontFamily: AppFonts.regular,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),

                          SizedBox(height: 2.h),

                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: AppColors.white.withOpacity(0.95),
                                width: 1.2,
                              ),
                              boxShadow: [
                                // Deep ambient shadow
                                BoxShadow(
                                  color: AppColors.black.withOpacity(0.12),
                                  offset: const Offset(0, 10),
                                  blurRadius: 25,
                                  spreadRadius: 1,
                                ),

                                // Bottom contact shadow
                                BoxShadow(
                                  color: AppColors.black.withOpacity(0.05),
                                  offset: const Offset(0, 4),
                                  blurRadius: 10,
                                  spreadRadius: 0,
                                ),

                                // Blue ambient glow
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.10),
                                  offset: const Offset(0, 6),
                                  blurRadius: 18,
                                  spreadRadius: -2,
                                ),

                                // Top-left 3D highlight
                                BoxShadow(
                                  color: AppColors.white.withOpacity(0.95),
                                  offset: const Offset(-4, -4),
                                  blurRadius: 10,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: Container(
                                // Left Blue Accent Stripe[cite: 18]
                                decoration: const BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                      color: AppColors.white,
                                      width: 5,
                                    ),
                                  ),
                                ),
                                padding: EdgeInsets.all(4.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                            borderRadius: BorderRadius.circular(
                                              11,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.verified_outlined,
                                            color: AppColors.white,
                                            size: 20.sp,
                                          ),
                                        ),
                                        SizedBox(width: 3.w),
                                        Expanded(
                                          child: Text(
                                            'Subscription Status',
                                            style: TextStyle(
                                              fontSize: 15.sp,
                                              fontFamily: AppFonts.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              'REMAINING ACCESS',
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.textMuted,
                                                letterSpacing: 0.4,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 3,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primarySurface,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                _remainingDaysLabel(active),
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  fontFamily: AppFonts.bold,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 2.h),

                                    // ==========================================
                                    // 2. INNER PLAN CARD: Professional Business Plan[cite: 18]
                                    // ==========================================
                                    Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.all(3.8.w),
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            Color(0xFFF8FAFF),
                                            Color(0xFFEFF6FF),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: AppColors.primary.withOpacity(
                                            0.18,
                                          ),
                                          width: 1,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Badges Row: CURRENT ACTIVE PLAN + Active[cite: 18]
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: AppColors.primary
                                                        .withOpacity(0.20),
                                                  ),
                                                ),
                                                child: Text(
                                                  'CURRENT ACTIVE PLAN',
                                                  style: TextStyle(
                                                    fontSize: 13.sp,
                                                    fontFamily: AppFonts.bold,
                                                    color: AppColors.primary,
                                                    letterSpacing: 0.4,
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: isCurrentActive
                                                      ? AppColors.successSurface
                                                      : AppColors.dangerSurface,
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Container(
                                                      width: 7,
                                                      height: 7,
                                                      decoration: BoxDecoration(
                                                        color: isCurrentActive
                                                            ? AppColors.success
                                                            : AppColors.danger,
                                                        shape: BoxShape.circle,
                                                      ),
                                                    ),
                                                    const SizedBox(width: 5),
                                                    Text(
                                                      statusText,
                                                      style: TextStyle(
                                                        fontSize: 13.sp,
                                                        fontFamily:
                                                            AppFonts.bold,
                                                        color: isCurrentActive
                                                            ? AppColors.success
                                                            : AppColors.danger,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),

                                          SizedBox(height: 1.5.h),

                                          Text(
                                            active?.plan?.displayName ??
                                                active?.plan?.name ??
                                                'No Active Plan',
                                            style: TextStyle(
                                              fontSize: 15.sp,
                                              fontFamily: AppFonts.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),

                                          SizedBox(height: 0.6.h),

                                          Text(
                                            active?.plan?.description ??
                                                'No active subscription details available.',
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontFamily: AppFonts.regular,
                                              color: AppColors.textSecondary,
                                              height: 1.35,
                                            ),
                                          ),

                                          SizedBox(height: 1.6.h),
                                          Divider(
                                            height: 1,
                                            thickness: 1,
                                            color: AppColors.primary
                                                .withOpacity(0.10),
                                          ),
                                          SizedBox(height: 1.4.h),

                                          // Price & Billing Cycle Row[cite: 18]
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.baseline,
                                            textBaseline:
                                                TextBaseline.alphabetic,
                                            children: [
                                              Text(
                                                _formatAmount(
                                                  active?.amount ??
                                                      active?.plan?.price,
                                                  currencySymbol,
                                                ),
                                                style: TextStyle(
                                                  fontSize: 18.sp,
                                                  fontFamily: AppFonts.bold,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              Text(
                                                ' / $billingCycle',
                                                style: TextStyle(
                                                  fontSize: 13.5.sp,
                                                  fontFamily: AppFonts.medium,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                              const Spacer(),
                                              Text(
                                                'Billed $billingCycle',
                                                style: TextStyle(
                                                  fontSize: 12.5.sp,
                                                  fontFamily: AppFonts.medium,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),

                                    SizedBox(height: 1.8.h),

                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 3.5.w,
                                        vertical: 1.5.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.background,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Start Date',
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontFamily: AppFonts.medium,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          Text(
                                            _formatFullDate(active?.startDate),
                                            style: TextStyle(
                                              fontSize: 15.sp,
                                              fontFamily: AppFonts.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    SizedBox(height: 1.2.h),

                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 3.5.w,
                                        vertical: 1.5.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.background,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Renewal / Expiry Date',
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontFamily: AppFonts.medium,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          Text(
                                            _formatFullDate(active?.endDate),
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontFamily: AppFonts.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    SizedBox(height: 1.2.h),

                                    // Container(
                                    //   padding: EdgeInsets.symmetric(
                                    //     horizontal: 3.5.w,
                                    //     vertical: 1.h,
                                    //   ),
                                    //   decoration: BoxDecoration(
                                    //     color: AppColors.background,
                                    //     borderRadius: BorderRadius.circular(12),
                                    //   ),
                                    //   child: Row(
                                    //     children: [
                                    //       Icon(
                                    //         Icons.sync_rounded,
                                    //         color: AppColors.primary,
                                    //         size: 19.sp,
                                    //       ),
                                    //       SizedBox(width: 2.5.w),
                                    //       Expanded(
                                    //         child: Text(
                                    //           'Auto Renewal',
                                    //           style: TextStyle(
                                    //             fontSize: 15.sp,
                                    //             fontFamily: AppFonts.semiBold,
                                    //             color: AppColors.textPrimary,
                                    //           ),
                                    //         ),
                                    //       ),
                                    //       SizedBox(
                                    //         height: 24,
                                    //         width: 42,
                                    //         child: Transform.scale(
                                    //           scale: 0.78,
                                    //           child: Switch(
                                    //             value: subscriptionsController
                                    //                 .isAutoRenew
                                    //                 .value,
                                    //             activeThumbColor: AppColors.white,
                                    //             activeTrackColor: AppColors.primary,
                                    //             materialTapTargetSize:
                                    //                 MaterialTapTargetSize
                                    //                     .shrinkWrap,
                                    //             onChanged: subscriptionsController
                                    //                     .isTogglingAutoRenew
                                    //                     .value
                                    //                 ? null
                                    //                 : (val) {
                                    //                     subscriptionsController
                                    //                         .toggleAutoRenew(val);
                                    //                   },
                                    //           ),
                                    //         ),
                                    //       ),
                                    //     ],
                                    //   ),
                                    // ),
                                    //
                                    // SizedBox(height: 2.h),

                                    // CustomButton(
                                    //   text: 'Renew / Upgrade Plan',
                                    //   icon: Icons.sync_rounded,
                                    //   iconAtStart: true,
                                    //   height: 5.8.h,
                                    //   fontSize: 15.sp,
                                    //   onPressed: () {},
                                    // ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          SizedBox(height: 2.h),

                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Section Header: Clock Icon + Title + Records Badge
                              Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.access_time_rounded,
                                      color: AppColors.white,
                                      size: 19.sp,
                                    ),
                                  ),
                                  SizedBox(width: 2.w),
                                  Expanded(
                                    child: Text(
                                      'Subscription & Payment History',
                                      style: TextStyle(
                                        fontSize: 15.5.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 1.8.h),

                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(4.w),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: AppColors.border,
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    // Top-left white highlight (3D ઉપસેલો લુક)
                                    BoxShadow(
                                      color: AppColors.white.withOpacity(0.95),
                                      offset: const Offset(-4, -4),
                                      blurRadius: 10,
                                      spreadRadius: 1,
                                    ),
                                    // Main ambient black shadow
                                    BoxShadow(
                                      color: AppColors.black.withOpacity(0.08),
                                      offset: const Offset(0, 8),
                                      blurRadius: 20,
                                      spreadRadius: 1,
                                    ),
                                    BoxShadow(
                                      color: AppColors.black.withOpacity(0.03),
                                      offset: const Offset(0, 2),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // 1. Header Row: Clock Icon + Title + Records Badge
                                    Row(
                                      children: [
                                        Container(
                                          width: 38,
                                          height: 38,
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.access_time_rounded,
                                            color: AppColors.white,
                                            size: 19.sp,
                                          ),
                                        ),
                                        SizedBox(width: 2.5.w),
                                        Expanded(
                                          child: Text(
                                            'Subscription & Payment History',
                                            style: TextStyle(
                                              fontSize: 15.sp,
                                              fontFamily: AppFonts.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 2.8.w,
                                            vertical: 0.5.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceSecondary,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            '${history.length} records',
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontFamily: AppFonts.semiBold,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 1.8.h),
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: AppColors.divider,
                                    ),
                                    SizedBox(height: 1.8.h),

                                    if (history.isEmpty &&
                                        !subscriptionsController
                                            .isLoading
                                            .value)
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 3.h,
                                        ),
                                        child: Center(
                                          child: Text(
                                            'No subscription history found.',
                                            style: TextStyle(
                                              fontSize: 13.5.sp,
                                              fontFamily: AppFonts.medium,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      )
                                    else
                                      SizedBox(
                                        height: history.length > 3
                                            ? 39.h
                                            : null,
                                        child: ListView.separated(
                                          shrinkWrap: true,
                                          primary: false,
                                          physics: history.length > 3
                                              ? const BouncingScrollPhysics()
                                              : const NeverScrollableScrollPhysics(),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 1.w,
                                            vertical: 0.5.h,
                                          ),
                                          itemCount: history.length,
                                          separatorBuilder: (context, index) =>
                                              SizedBox(height: 1.4.h),
                                          itemBuilder: (context, index) {
                                            final item = history[index];
                                            final String itemCycle =
                                                (item.billingCycle ??
                                                        item
                                                            .plan
                                                            ?.billingCycle ??
                                                        'Monthly')
                                                    .trim();
                                            final String itemStatus =
                                                (item.status ?? 'Inactive')
                                                    .trim();
                                            final bool itemIsActive =
                                                itemStatus.toLowerCase() ==
                                                'active';
                                            return _buildSubscriptionHistoryCard(
                                              planName:
                                                  item.plan?.displayName ??
                                                  item.plan?.name ??
                                                  'Subscription Plan',
                                              cycle: '$itemCycle Cycle',
                                              price: _formatAmount(
                                                item.amount ?? item.plan?.price,
                                                item.company?.currencySymbol,
                                              ),
                                              status: itemStatus,
                                              isActive: itemIsActive,
                                              dateRange: _formatDateRange(
                                                item.startDate,
                                                item.endDate,
                                              ),
                                              onInvoiceTap: () {
                                                // Download / View Invoice logic
                                              },
                                            );
                                          },
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 2.h),

                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // ==========================================
                                  // 1. HEADER: Sparkle Icon + Available Plans to Upgrade
                                  // ==========================================
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.auto_awesome_outlined,
                                        color: AppColors.primary,
                                        size: 20.sp,
                                      ),
                                      SizedBox(width: 2.w),
                                      Expanded(
                                        child: Text(
                                          'Available Plans to Upgrade',
                                          style: TextStyle(
                                            fontSize: 16.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 0.5.h),
                                  Text(
                                    'Choose from the available plans below to upgrade your workspace.',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),

                                  SizedBox(height: 2.h),

                                  if (plans.isEmpty &&
                                      !subscriptionsController
                                          .isLoading
                                          .value &&
                                      !subscriptionsController
                                          .isPlansLoading
                                          .value)
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        vertical: 3.h,
                                      ),
                                      child: Center(
                                        child: Text(
                                          'No plans available.',
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontFamily: AppFonts.medium,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    )
                                  else if (plans.isNotEmpty)
                                    SizedBox(
                                      height: 62.h,
                                      child: PageView.builder(
                                        controller: _planPageController,
                                        clipBehavior: Clip.none,
                                        itemCount: plans.length,
                                        onPageChanged: (index) {
                                          setState(() {
                                            _currentPlanPage = index;
                                          });
                                        },
                                        itemBuilder: (context, index) {
                                          final plan = plans[index];
                                          final bool isCurrentPlan =
                                              (active?.planId != null &&
                                                  plan.id == active?.planId) ||
                                              ((plan.displayName ?? '')
                                                      .trim()
                                                      .isNotEmpty &&
                                                  (plan.displayName ?? '')
                                                          .trim()
                                                          .toLowerCase() ==
                                                      (active
                                                                  ?.plan
                                                                  ?.displayName ??
                                                              '')
                                                          .trim()
                                                          .toLowerCase());
                                          final String planCycle =
                                              (plan.billingCycle ?? 'Monthly')
                                                  .trim()
                                                  .toLowerCase();
                                          final planData = <String, dynamic>{
                                            'id': plan.id,
                                            'title':
                                                plan.displayName ??
                                                plan.name ??
                                                'Plan',
                                            'subtitle': plan.description ?? '',
                                            'price': _formatAmount(
                                              plan.price,
                                              currencySymbol,
                                            ),
                                            'rawPrice': plan.price,
                                            'billingCycle':
                                                plan.billingCycle ?? 'Monthly',
                                            'cycle': '/ $planCycle',
                                            'isPopular':
                                                plan.isPopular ?? false,
                                            'isCurrent': isCurrentPlan,
                                            'features':
                                                plan.features ?? <String>[],
                                          };

                                          return AnimatedBuilder(
                                            animation: _planPageController,
                                            builder: (context, child) {
                                              double value = 1.0;
                                              if (_planPageController
                                                      .hasClients &&
                                                  _planPageController
                                                      .position
                                                      .haveDimensions) {
                                                value =
                                                    _planPageController.page! -
                                                    index;
                                                value =
                                                    (1 - (value.abs() * 0.14))
                                                        .clamp(0.86, 1.0);
                                              } else {
                                                value =
                                                    (index == _currentPlanPage)
                                                    ? 1.0
                                                    : 0.86;
                                              }

                                              return Center(
                                                child: Transform.scale(
                                                  scale: Curves.easeOut
                                                      .transform(value),
                                                  child: Opacity(
                                                    opacity: (value < 0.92)
                                                        ? 0.78
                                                        : 1.0,
                                                    child: child,
                                                  ),
                                                ),
                                              );
                                            },
                                            child: _buildPlanSliderCard(
                                              planData,
                                            ),
                                          );
                                        },
                                      ),
                                    ),

                                  SizedBox(height: 1.5.h),
                                ],
                              ),

                              SizedBox(height: 5.h),
                            ],
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionHistoryCard({
    required String planName,
    required String cycle,
    required String price,
    required String status,
    required bool isActive,
    required String dateRange,
    required VoidCallback onInvoiceTap,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.white.withOpacity(0.95),
            offset: const Offset(-3, -3),
            blurRadius: 8,
            spreadRadius: 1,
          ),

          BoxShadow(
            color: AppColors.black.withOpacity(0.07),
            offset: const Offset(0, 6),
            blurRadius: 16,
            spreadRadius: 1,
          ),
          BoxShadow(
            color: AppColors.black.withOpacity(0.03),
            offset: const Offset(0, 2),
            blurRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Plan Name + Active/Expired Status Badge[cite: 19]
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      planName,
                      style: TextStyle(
                        fontSize: 15.5.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Row(
                      children: [
                        Text(
                          cycle,
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontFamily: AppFonts.medium,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 2.w),
                          child: Text(
                            '•',
                            style: TextStyle(
                              fontSize: 13.sp,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        Text(
                          price,
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontFamily: AppFonts.bold,
                            color: isActive
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 2.w),
              // Status Pill Badge (Green for Active, Red for Expired)[cite: 19]
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.successSurface
                      : AppColors.dangerSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isActive
                        ? AppColors.success.withOpacity(0.35)
                        : AppColors.danger.withOpacity(0.30),
                    width: 1,
                  ),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontFamily: AppFonts.bold,
                    color: isActive ? AppColors.success : AppColors.danger,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 1.6.h),
          Divider(height: 1, thickness: 1, color: AppColors.borderLight),
          SizedBox(height: 1.4.h),

          // Bottom Row: Calendar Date Range + Invoice Download Button[cite: 19]
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 18.sp,
                color: AppColors.primary,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  dateRange,
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontFamily: AppFonts.medium,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // SizedBox(width: 2.w),
              // InkWell(
              //   onTap: onInvoiceTap,
              //   borderRadius: BorderRadius.circular(10),
              //   child: Container(
              //     padding: EdgeInsets.symmetric(
              //       horizontal: 3.2.w,
              //       vertical: 0.8.h,
              //     ),
              //     decoration: BoxDecoration(
              //       color: isActive
              //           ? AppColors.primarySurface
              //           : AppColors.surfaceSecondary,
              //       borderRadius: BorderRadius.circular(10),
              //     ),
              //     child: Row(
              //       mainAxisSize: MainAxisSize.min,
              //       children: [
              //         Icon(
              //           Icons.download_rounded,
              //           size: 16.sp,
              //           color: isActive
              //               ? AppColors.primary
              //               : AppColors.iconSecondary,
              //         ),
              //         SizedBox(width: 1.2.w),
              //         Text(
              //           'Invoice',
              //           style: TextStyle(
              //             fontSize: 12.5.sp,
              //             fontFamily: AppFonts.bold,
              //             color: isActive
              //                 ? AppColors.primary
              //                 : AppColors.textSecondary,
              //           ),
              //         ),
              //       ],
              //     ),
              //   ),
              // ),
            ],
          ),
        ],
      ),
    );
  }

  late PageController _planPageController;
  int _currentPlanPage = 0;

  @override
  void initState() {
    super.initState();
    _planPageController = PageController(
      viewportFraction: 0.84,
      initialPage: 0,
    );
  }

  @override
  void dispose() {
    _planPageController.dispose();
    super.dispose();
  }

  Widget _buildPlanSliderCard(Map<String, dynamic> plan) {
    final bool isPopular = plan['isPopular'] as bool;
    final bool isCurrent = plan['isCurrent'] as bool;
    final List<String> features = plan['features'] as List<String>;

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(top: 16, bottom: 16, left: 4, right: 4),
          padding: EdgeInsets.fromLTRB(
            4.5.w,
            isPopular ? 2.8.h : 2.2.h,
            4.5.w,
            2.h,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isPopular ? AppColors.primary : AppColors.border,
              width: isPopular ? 1.8 : 1.1,
            ),
            boxShadow: [
              // Top-left white highlight (3D ઉપસેલો લુક)
              BoxShadow(
                color: AppColors.white.withOpacity(0.95),
                offset: const Offset(-4, -4),
                blurRadius: 10,
                spreadRadius: 1,
              ),
              // Primary glow for Popular card, soft black for others
              BoxShadow(
                color: isPopular
                    ? AppColors.primary.withOpacity(0.16)
                    : AppColors.black.withOpacity(0.08),
                offset: const Offset(0, 10),
                blurRadius: 22,
                spreadRadius: 1,
              ),
              BoxShadow(
                color: AppColors.black.withOpacity(0.03),
                offset: const Offset(0, 3),
                blurRadius: 6,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Plan Title & Subtitle
              Text(
                plan['title'] as String,
                style: TextStyle(
                  fontSize: 16.5.sp,
                  fontFamily: AppFonts.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 0.6.h),
              Text(
                plan['subtitle'] as String,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontFamily: AppFonts.regular,
                  color: AppColors.textSecondary,
                  height: 1.35,
                ),
              ),

              SizedBox(height: 1.6.h),
              Divider(height: 1, thickness: 1, color: AppColors.borderLight),
              SizedBox(height: 1.6.h),

              // Price Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    plan['price'] as String,
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontFamily: AppFonts.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(width: 1.w),
                  Text(
                    plan['cycle'] as String,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontFamily: AppFonts.medium,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 1.6.h),
              Divider(height: 1, thickness: 1, color: AppColors.borderLight),
              SizedBox(height: 1.4.h),

              // FEATURES Label[cite: 20]
              Text(
                'FEATURES',
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontFamily: AppFonts.bold,
                  color: AppColors.textMuted,
                  letterSpacing: 0.6,
                ),
              ),
              SizedBox(height: 1.h),

              // Features Checklist[cite: 20]
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: features.length,
                  itemBuilder: (context, idx) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 0.9.h),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_rounded,
                            color: AppColors.primary,
                            size: 17.sp,
                          ),
                          SizedBox(width: 2.5.w),
                          Expanded(
                            child: Text(
                              features[idx],
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontFamily: AppFonts.medium,
                                color: AppColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 1.h),

              // Bottom Action Button (Hidden for currently active plan)
              if (!isCurrent)
                CustomButton(
                  text: 'Upgrade to this Plan',
                  height: 5.4.h,
                  fontSize: 14.sp,
                  isOutlined: true,
                  onPressed: () {
                    _showConfirmPlanPurchaseSheet(plan);
                  },
                ),
            ],
          ),
        ),

        // Top Floating "MOST POPULAR" Pill Badge[cite: 20]
        if (isPopular)
          Positioned(
            top: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 4.5,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1D74F5), Color(0xFF4F46E5)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.30),
                    offset: const Offset(0, 4),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Text(
                'MOST POPULAR',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontFamily: AppFonts.bold,
                  color: AppColors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _showConfirmPlanPurchaseSheet(Map<String, dynamic> plan) {
    final String planTitle = (plan['title'] ?? 'Plan').toString();
    final String planSubtitle = (plan['subtitle'] ?? '').toString().trim();
    final String planPrice = (plan['price'] ?? '₹0').toString();

    final String initialRawCycle = (plan['billingCycle'] ?? 'Monthly')
        .toString()
        .trim()
        .toLowerCase();

    String selectedCycle = initialRawCycle == 'yearly'
        ? 'Yearly'
        : (initialRawCycle == 'quarterly' ? 'Quarterly' : 'Monthly');

    const List<String> cycles = ['Monthly', 'Quarterly', 'Yearly'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(5.w, 1.4.h, 5.w, 2.4.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Drag Handle
                      Center(
                        child: Container(
                          width: 12.w,
                          height: 0.5.h,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // Header
                      Row(
                        children: [
                          Container(
                            height: 5.2.h,
                            width: 5.2.h,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(
                                    alpha: 0.25,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.workspace_premium_rounded,
                              color: AppColors.white,
                              size: 20.sp,
                            ),
                          ),
                          SizedBox(width: 3.2.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Confirm Purchase',
                                  style: TextStyle(
                                    fontSize: 16.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 0.25.h),
                                Text(
                                  'Review your plan & billing preference',
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    fontFamily: AppFonts.regular,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () => Navigator.of(sheetContext).pop(),
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.borderLight,
                                ),
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                size: 17.sp,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 2.4.h),

                      // Premium Selected Plan Card
                      Container(
                        width: double.infinity,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF1E40AF),
                              Color(0xFF2563EB),
                              Color(0xFF3B82F6),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.28),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -24,
                              top: -24,
                              child: Container(
                                height: 110,
                                width: 110,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.08),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 26,
                              bottom: -36,
                              child: Container(
                                height: 86,
                                width: 86,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.06),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(4.2.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 2.6.w,
                                          vertical: 0.55.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.18,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: 0.28,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'SELECTED PLAN',
                                          style: TextStyle(
                                            fontSize: 9.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.white,
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                      ),
                                      const Spacer(),
                                      Icon(
                                        Icons.verified_rounded,
                                        color: AppColors.white,
                                        size: 18.sp,
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 1.6.h),
                                  Text(
                                    planTitle,
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.white,
                                    ),
                                  ),
                                  if (planSubtitle.isNotEmpty) ...[
                                    SizedBox(height: 0.5.h),
                                    Text(
                                      planSubtitle,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        fontFamily: AppFonts.regular,
                                        color: Colors.white.withValues(
                                          alpha: 0.85,
                                        ),
                                        height: 1.35,
                                      ),
                                    ),
                                  ],
                                  SizedBox(height: 1.6.h),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        planPrice,
                                        style: TextStyle(
                                          fontSize: 23.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.white,
                                          height: 1.0,
                                        ),
                                      ),
                                      SizedBox(width: 1.8.w),
                                      Padding(
                                        padding: EdgeInsets.only(bottom: 0.2.h),
                                        child: Text(
                                          '/ ${selectedCycle.toLowerCase()}',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontFamily: AppFonts.medium,
                                            color: Colors.white.withValues(
                                              alpha: 0.85,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.4.h),

                      // Billing Cycle Header
                      Row(
                        children: [
                          Icon(
                            Icons.autorenew_rounded,
                            color: AppColors.primary,
                            size: 20.sp,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Choose Billing Cycle',
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontFamily: AppFonts.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 1.2.h),

                      // Billing Cycle Selector

                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(1.2.w),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSecondary,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.border.withOpacity(0.6),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.white.withOpacity(0.9),
                              offset: const Offset(-2, -2),
                              blurRadius: 6,
                            ),
                            BoxShadow(
                              color: AppColors.black.withOpacity(0.04),
                              offset: const Offset(0, 3),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final itemWidth = constraints.maxWidth / cycles.length;

                            return Stack(
                              children: [
                                // Animated Selected Background
                                AnimatedPositioned(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOutCubic,
                                  left: cycles.indexOf(selectedCycle) * itemWidth,
                                  top: 0,
                                  bottom: 0,
                                  width: itemWidth,
                                  child: Container(
                                    margin: EdgeInsets.symmetric(horizontal: 0.4.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.primary.withOpacity(0.10),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.white.withOpacity(0.95),
                                          offset: const Offset(-2, -2),
                                          blurRadius: 5,
                                        ),
                                        BoxShadow(
                                          color: AppColors.black.withOpacity(0.07),
                                          offset: const Offset(0, 3),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // Cycle Options
                                Row(
                                  children: cycles.map((cycle) {
                                    final bool isSelected = selectedCycle == cycle;

                                    return Expanded(
                                      child: GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onTap: () {
                                          setSheetState(() {
                                            selectedCycle = cycle;
                                          });
                                        },
                                        child: Container(
                                          alignment: Alignment.center,
                                          padding: EdgeInsets.symmetric(
                                            vertical: 1.25.h,
                                            horizontal: 1.w,
                                          ),
                                          child: AnimatedDefaultTextStyle(
                                            duration: const Duration(milliseconds: 250),
                                            curve: Curves.easeInOut,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontFamily: isSelected
                                                  ? AppFonts.bold
                                                  : AppFonts.medium,
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : AppColors.textSecondary,
                                            ),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                if (isSelected) ...[
                                                  Icon(
                                                    Icons.check_circle_rounded,
                                                    color: AppColors.primary,
                                                    size: 18.sp,
                                                  ),
                                                  SizedBox(width: 1.w),
                                                ],
                                                Flexible(
                                                  child: Text(
                                                    cycle,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            );
                          },
                        ),
                      ),


                      SizedBox(height: 2.2.h),

                      // Activation Information
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(3.5.w),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.success.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 3.8.h,
                              width: 3.8.h,
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(
                                  alpha: 0.14,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.bolt_rounded,
                                color: AppColors.success,
                                size: 17.sp,
                              ),
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Instant Activation',
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 0.4.h),
                                  RichText(
                                    text: TextSpan(
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: AppFonts.regular,
                                        color: AppColors.textSecondary,
                                        height: 1.45,
                                      ),
                                      children: [
                                        const TextSpan(text: 'Your '),
                                        TextSpan(
                                          text: planTitle,
                                          style: TextStyle(
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const TextSpan(
                                          text: ' plan will activate on a ',
                                        ),
                                        TextSpan(
                                          text: selectedCycle,
                                          style: TextStyle(
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const TextSpan(
                                          text:
                                              ' basis right after successful payment.',
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.2.h),

                      Divider(height: 1, color: AppColors.borderLight),

                      SizedBox(height: 2.h),

                      // Bottom Buttons
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: CustomButton(
                              text: 'Cancel',
                              height: 5.8.h,
                              fontSize: 14.5.sp,
                              isOutlined: true,
                              onPressed: () {
                                Navigator.of(sheetContext).pop();
                              },
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            flex: 3,
                            child: CustomButton(
                              text: 'Proceed to Pay',
                              height: 5.8.h,
                              fontSize: 14.5.sp,
                              icon: Icons.lock_outline_rounded,
                              iconAtStart: true,
                              onPressed: () {
                                final int? planId = plan['id'] as int?;
                                Navigator.of(sheetContext).pop();
                                if (planId != null) {
                                  subscriptionsController.startRazorpayUpgrade(
                                    planId: planId,
                                    planName: planTitle,
                                    billingCycle: selectedCycle,
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
