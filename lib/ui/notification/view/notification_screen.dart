import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:raiser_amc/core/notifications/notification_navigation_service.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/ui/amc_contracts/view/amc_contracts_details.dart';
import 'package:raiser_amc/ui/amc_contracts/view/amc_contracts_list.dart';
import 'package:raiser_amc/ui/complaints/view/complaints_details.dart';
import 'package:raiser_amc/ui/complaints/view/complaints_list.dart';
import 'package:raiser_amc/ui/invoices/view/invoice_list.dart';
import 'package:raiser_amc/ui/notification/controller/notification_controller.dart';
import 'package:raiser_amc/ui/notification/modal/notifications_modal.dart';
import 'package:raiser_amc/ui/notification/widget/notification_card_widget.dart';
import 'package:raiser_amc/ui/payment/view/payment_list.dart';
import 'package:raiser_amc/ui/service_visits/view/service_visits_details.dart';
import 'package:raiser_amc/ui/service_visits/view/service_visits_list.dart';
import 'package:raiser_amc/ui/subscriptions/view/subscriptions.dart';
import 'package:sizer/sizer.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final NotificationController notificationController =
      Get.isRegistered<NotificationController>()
      ? Get.find<NotificationController>()
      : Get.put(NotificationController());
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      notificationController.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _handleNotificationTap(int index, Notifications item) {
    notificationController.markNotificationAsRead(index);

    final String type = (item.type ?? '').trim().toLowerCase();
    final String link = (item.link ?? '').trim().toLowerCase();

    if (type == 'invoice' || link.startsWith('/invoices')) {
      Get.to(() => const InvoiceList());
    } else if (type == 'complaint' || link.startsWith('/complaints')) {
      final int? complaintId =
          item.data?.complaintId ?? int.tryParse(link.split('/').last);
      if (complaintId != null) {
        Get.to(() => ComplaintsDetails(complaintId: complaintId));
      } else {
        Get.to(() => const ComplaintsList());
      }
    } else if (type == 'payment' || link.startsWith('/payments')) {
      Get.to(() => const PaymentList());
    } else if (type == 'service_visit' ||
        type == 'service-visit' ||
        link.startsWith('/service-visits')) {
      final int? visitId = int.tryParse(link.split('/').last);
      if (visitId != null) {
        Get.to(() => ServiceVisitsDetails(visitId: visitId));
      } else {
        Get.to(() => const ServiceVisitsList());
      }
    } else if (type == 'amc' || link.startsWith('/amcs')) {
      final int? amcId = int.tryParse(link.split('/').last);
      if (amcId != null) {
        Get.to(() => AmcContractsDetails(amcId: amcId));
      } else {
        Get.to(() => AmcContractsList());
      }
    } else if (type == 'subscription' || link.startsWith('/subscriptions')) {
      Get.to(() => const Subscriptions());
    } else if (type == 'system' ||
        type == 'dashboard' ||
        type == 'overview' ||
        link == '/dashboard' ||
        link == '/overview' ||
        link == '/') {
      NotificationNavigationService.openOverviewScreen();
    }
  }

  String _formatTimeAgo(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return '';
    final dt = DateTime.tryParse(rawDate.trim());
    if (dt == null) return '';
    final local = dt.toLocal();
    final diff = DateTime.now().difference(local);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('dd MMM yyyy').format(local);
  }

  ({String prefix, String highlight, String suffix}) _splitMessage(
    String? raw,
  ) {
    final text = (raw ?? '').trim();
    if (text.isEmpty) {
      return (prefix: '', highlight: '', suffix: '');
    }
    final match = RegExp(r'(₹[\d,]+(?:\.\d+)?|#\S+)').firstMatch(text);
    if (match == null) {
      return (prefix: text, highlight: '', suffix: '');
    }
    return (
      prefix: text.substring(0, match.start),
      highlight: text.substring(match.start, match.end),
      suffix: text.substring(match.end),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'notifications'),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),

              CustomAppBar(
                title: 'Notifications',
                isBack: true,
                isRightMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),

              SizedBox(height: 1.8.h),

              // Mark All As Read Row
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 1.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Obx(() {
                      final count = notificationController.unreadCount.value;
                      return Row(
                        children: [
                          Text(
                            'RECENT',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontFamily: AppFonts.bold,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.8,
                            ),
                          ),
                          if (count > 0) ...[
                            SizedBox(width: 2.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 2.2.w,
                                vertical: 0.3.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '$count New',
                                style: TextStyle(
                                  fontSize: 10.5.sp,
                                  fontFamily: AppFonts.bold,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    }),
                    InkWell(
                      onTap: () {
                        notificationController.markAllNotificationsAsRead();
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 2.w,
                          vertical: 0.6.h,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.done_all_rounded,
                              size: 16.sp,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 1.5.w),
                            Text(
                              'Mark all as read',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 1.2.h),

              Expanded(
                child: Obx(() {
                  final list = notificationController.items;
                  final bool isLoading =
                      notificationController.isLoading.value;
                  final bool isPaging = notificationController.isPaging.value;

                  if (list.isEmpty && !isLoading) {
                    return RefreshIndicator(
                      onRefresh: () => notificationController.refreshList(),
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: 25.h),
                          Center(
                            child: Text(
                              'No notifications available',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontFamily: AppFonts.medium,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => notificationController.refreshList(),
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 3.h),
                      itemCount: list.length + (isPaging ? 1 : 0),
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 1.4.h),
                      itemBuilder: (context, index) {
                        if (index >= list.length) {
                          return Padding(
                            padding: EdgeInsets.symmetric(vertical: 1.5.h),
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        final item = list[index];
                        final parts = _splitMessage(item.message);
                        final rawType = (item.type ?? '').trim().toLowerCase();
                        final String cardType =
                            (rawType == 'invoice' || rawType == 'payment')
                            ? 'payment'
                            : 'complaint';

                        return NotificationCardWidget(
                          title: item.title ?? 'Notification',
                          prefixText: parts.prefix,
                          highlightText: parts.highlight,
                          suffixText: parts.suffix,
                          timeAgo: _formatTimeAgo(item.createdAt),
                          type: cardType,
                          isUnread: item.isRead != true,
                          onTap: () => _handleNotificationTap(index, item),
                        );
                      },
                    ),
                  );
                }),
              ),
            ],
          ).paddingSymmetric(horizontal: 4.w, vertical: 1.h),
        ],
      ),
    );
  }
}
