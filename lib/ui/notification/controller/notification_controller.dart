import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/api_services/api_endpoint.dart';
import 'package:raiser_amc/core/api_services/const.dart';
import 'package:raiser_amc/core/network/internet_controller.dart';
import 'package:raiser_amc/core/pagination/controller/pagination_controller.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/utils/custom_error_dialog.dart';
import 'package:raiser_amc/core/utils/custom_loader.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/ui/notification/modal/notifications_modal.dart';
import 'package:raiser_amc/ui/notification/modal/notifications_read_modal.dart';
import 'package:raiser_amc/ui/notification/modal/read_allnotification_modal.dart';

class NotificationController extends PaginatedController<Notifications> {
  final bool silentInit;
  NotificationController({this.silentInit = false});

  final GetConnect _api = GetConnect();

  final RxInt unreadCount = 0.obs;
  final RxString errorMessage = ''.obs;
  bool _suppressLoaderOnce = false;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (silentInit) {
        _suppressLoaderOnce = true;
      }
      loadInitial();
    });
  }

  Future<void> markNotificationAsRead(int index) async {
    if (index < 0 || index >= items.length) return;
    final item = items[index];
    if (item.isRead == true || item.id == null) return;

    item.isRead = true;
    if (unreadCount.value > 0) {
      unreadCount.value -= 1;
    }
    items.refresh();

    try {
      final internetController = Get.find<InternetController>();
      final bool hasInternet = await internetController.hasInternet();
      if (!hasInternet) return;

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) return;

      final String url = '${ApiEndpoint.readNotification}/${item.id}/read';
      final response = await _api.patch(
        url,
        {},
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      log('READ NOTIFICATION URL: $url');
      log('READ NOTIFICATION STATUS: ${response.statusCode}');
      log('READ NOTIFICATION RESPONSE: ${response.body}');

      if (response.body is Map) {
        final Map<String, dynamic> responseData = Map<String, dynamic>.from(
          response.body,
        );
        final result = NotificationsReadModal.fromJson(responseData);

        final bool httpSuccess =
            response.statusCode != null &&
            response.statusCode! >= 200 &&
            response.statusCode! < 300;
        final bool apiSuccess =
            result.statusCode == null || result.statusCode == 200;
        final bool statusSuccess = result.status?.toLowerCase() == 'success';

        if (httpSuccess && apiSuccess && statusSuccess) {
          notificationsReadModal = result;
          item.isRead = result.data?.isRead ?? true;
          item.readAt = result.data?.readAt;
          items.refresh();
        }
      }
    } catch (e, stackTrace) {
      log('READ NOTIFICATION ERROR: $e');
      log('READ NOTIFICATION STACKTRACE: $stackTrace');
    }
  }

  Future<void> markAllNotificationsAsRead() async {
    final bool hasUnread =
        unreadCount.value > 0 || items.any((e) => e.isRead != true);

    if (!hasUnread) {
      AppSnackbar.show(
        title: 'Notifications',
        message: 'All notifications are already marked as read.',
        isSuccess: true,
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
          onTap: () => markAllNotificationsAsRead(),
        );
      }
      return;
    }

    try {
      CustomLoader.show(icon: Icons.done_all_rounded);

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        AppSnackbar.show(
          title: 'Session Error',
          message: 'Authentication token not found.',
          isSuccess: false,
        );
        return;
      }

      final response = await _api.patch(
        ApiEndpoint.readAllNotification,
        {},
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('READ ALL NOTIFICATIONS URL: ${ApiEndpoint.readAllNotification}');
      log('READ ALL NOTIFICATIONS STATUS: ${response.statusCode}');
      log('READ ALL NOTIFICATIONS RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Error',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );
      final result = ReadAllNotificationModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;
      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        readAllNotificationModal = result;
        for (final item in items) {
          item.isRead = true;
        }
        unreadCount.value = 0;
        items.refresh();

        AppSnackbar.show(
          title: 'Success',
          message: result.message ?? 'All notifications marked as read.',
          isSuccess: true,
        );
      } else {
        AppSnackbar.show(
          title: 'Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to mark notifications as read.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('READ ALL NOTIFICATIONS ERROR: $e');
      log('READ ALL NOTIFICATIONS STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
    }
  }

  @override
  Future<void> refreshList() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    try {
      final int pagesToReload = currentPage.value < 1 ? 1 : currentPage.value;
      final List<Notifications> reloaded = [];
      for (int p = 1; p <= pagesToReload; p++) {
        final pageItems = await fetchNotifications(p);
        reloaded.addAll(pageItems);
      }
      if (reloaded.isNotEmpty || errorMessage.value.isEmpty) {
        items.assignAll(reloaded);
      }
    } finally {
      isRefreshing.value = false;
    }
  }

  @override
  Future<List<Notifications>> fetchItems(int page) => fetchNotifications(page);

  Future<List<Notifications>> fetchNotifications(int page) async {
    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => loadInitial(),
        );
      }
      return [];
    }

    final bool showBlockingLoader =
        page == 1 && !isRefreshing.value && !_suppressLoaderOnce;
    _suppressLoaderOnce = false;

    try {
      errorMessage.value = '';
      if (showBlockingLoader) {
        CustomLoader.show(icon: Icons.notifications_outlined);
      }

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        if (showBlockingLoader) CustomLoader.hide();
        errorMessage.value = 'Authentication token not found.';
        AppSnackbar.show(
          title: 'Session Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }

      final Uri uri = Uri.parse(ApiEndpoint.notificationList).replace(
        queryParameters: {
          'page': page.toString(),
          'limit': '15',
        },
      );

      final response = await _api.get(
        uri.toString(),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (showBlockingLoader) CustomLoader.hide();

      log('NOTIFICATIONS URL: $uri');
      log('NOTIFICATIONS STATUS: ${response.statusCode}');
      log('NOTIFICATIONS RESPONSE: ${response.body}');

      if (response.body is! Map) {
        errorMessage.value = 'Invalid server response. Please try again.';
        AppSnackbar.show(
          title: 'Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );
      final result = NotificationsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;
      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        notificationsModal = result;
        unreadCount.value = result.data?.unreadCount ?? 0;
        totalPages.value = result.data?.pagination?.totalPages ?? 1;
        totalItems.value = result.data?.pagination?.total ?? 0;
        return result.data?.notifications ?? [];
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch notifications.';
        AppSnackbar.show(
          title: 'Notifications Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }
    } catch (e, stackTrace) {
      log('NOTIFICATIONS ERROR: $e');
      log('NOTIFICATIONS STACKTRACE: $stackTrace');
      if (showBlockingLoader) CustomLoader.hide();
      errorMessage.value = 'Something went wrong while loading notifications.';
      AppSnackbar.show(
        title: 'Error',
        message: errorMessage.value,
        isSuccess: false,
      );
      return [];
    }
  }
}
