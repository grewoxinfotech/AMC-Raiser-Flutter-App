import 'dart:async';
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
import 'package:raiser_amc/ui/subscriptions/modal/auto_renew_modal.dart';
import 'package:raiser_amc/ui/subscriptions/modal/subscriptions_modal.dart';

class SubscriptionsController extends PaginatedController<Subscriptions> {
  final GetConnect _api = GetConnect();

  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = ''.obs;
  final Rxn<DateTimeRange> selectedDateRange = Rxn<DateTimeRange>();
  final RxString errorMessage = ''.obs;
  final RxBool isAutoRenew = true.obs;
  final RxBool isTogglingAutoRenew = false.obs;

  String _formatIsoDateOnly(DateTime? dt) {
    if (dt == null) return '';
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Subscriptions? get activeSubscription {
    for (final s in items) {
      if ((s.status ?? '').trim().toLowerCase() == 'active') {
        return s;
      }
    }
    return items.isNotEmpty ? items.first : null;
  }

  List<Plan> get availablePlans {
    final Map<String, Plan> uniquePlans = {};
    for (final sub in items) {
      final p = sub.plan;
      if (p == null) continue;
      final key = (p.id?.toString() ?? p.name ?? p.displayName ?? '').trim();
      if (key.isNotEmpty && !uniquePlans.containsKey(key)) {
        uniquePlans[key] = p;
      }
    }
    return uniquePlans.values.toList();
  }

  Future<void> toggleAutoRenew(bool value) async {
    if (isTogglingAutoRenew.value) return;

    final current = activeSubscription;
    if (current == null || current.id == null) {
      AppSnackbar.show(
        title: 'Subscriptions Error',
        message: 'No active subscription found.',
        isSuccess: false,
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
          onTap: () => toggleAutoRenew(value),
        );
      }
      return;
    }

    final bool previousValue = isAutoRenew.value;
    isAutoRenew.value = value;
    isTogglingAutoRenew.value = true;

    try {
      CustomLoader.show(icon: Icons.sync_rounded);

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        isAutoRenew.value = previousValue;
        AppSnackbar.show(
          title: 'Session Error',
          message: 'Authentication token not found.',
          isSuccess: false,
        );
        return;
      }

      final String url =
          '${ApiEndpoint.autoRenew}/${current.id}/toggle-auto-renew';
      final response = await _api.patch(
        url,
        {'autoRenew': value},
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('AUTO RENEW URL: $url');
      log('AUTO RENEW STATUS: ${response.statusCode}');
      log('AUTO RENEW RESPONSE: ${response.body}');

      if (response.body is! Map) {
        isAutoRenew.value = previousValue;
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
      final result = AutoRenewModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;
      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        autoRenewModal = result;
        final bool updatedValue = result.data?.autoRenew ?? value;
        isAutoRenew.value = updatedValue;
        current.autoRenew = updatedValue;
        items.refresh();

        AppSnackbar.show(
          title: 'Success',
          message:
              result.message ??
              (updatedValue
                  ? 'Auto-renewal enabled successfully.'
                  : 'Auto-renewal disabled successfully.'),
          isSuccess: true,
        );
      } else {
        isAutoRenew.value = previousValue;
        AppSnackbar.show(
          title: 'Auto Renewal Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update auto-renewal.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('AUTO RENEW ERROR: $e');
      log('AUTO RENEW STACKTRACE: $stackTrace');
      CustomLoader.hide();
      isAutoRenew.value = previousValue;
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong while updating auto-renewal.',
        isSuccess: false,
      );
    } finally {
      isTogglingAutoRenew.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadInitial();
    });
  }

  @override
  Future<void> refreshList() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    try {
      final int pagesToReload = currentPage.value < 1 ? 1 : currentPage.value;
      final List<Subscriptions> reloaded = [];
      for (int p = 1; p <= pagesToReload; p++) {
        final pageItems = await fetchSubscriptions(p);
        reloaded.addAll(pageItems);
      }
      if (reloaded.isNotEmpty || errorMessage.value.isEmpty) {
        items.assignAll(reloaded);
        isAutoRenew.value = activeSubscription?.autoRenew ?? true;
      }
    } finally {
      isRefreshing.value = false;
    }
  }

  @override
  Future<List<Subscriptions>> fetchItems(int page) => fetchSubscriptions(page);

  Future<List<Subscriptions>> fetchSubscriptions(int page) async {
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

    final bool showBlockingLoader = page == 1 && !isRefreshing.value;

    try {
      errorMessage.value = '';
      if (showBlockingLoader) {
        CustomLoader.show(icon: Icons.workspace_premium_outlined);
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

      final Uri uri = Uri.parse(ApiEndpoint.subscriptions).replace(
        queryParameters: {
          'page': page.toString(),
          'limit': '10',
          'search': searchQuery.value.trim(),
          'status': selectedStatus.value.trim(),
          'startDate': _formatIsoDateOnly(selectedDateRange.value?.start),
          'endDate': _formatIsoDateOnly(selectedDateRange.value?.end),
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

      log('SUBSCRIPTIONS URL: $uri');
      log('SUBSCRIPTIONS STATUS: ${response.statusCode}');
      log('SUBSCRIPTIONS RESPONSE: ${response.body}');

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

      final result = SubscriptionsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        subscriptionsModal = result;
        totalPages.value = result.data?.pagination?.totalPages ?? 1;
        totalItems.value = result.data?.pagination?.total ?? 0;
        final fetched = result.data?.subscriptions ?? [];
        if (page == 1 && fetched.isNotEmpty) {
          Subscriptions? active;
          for (final s in fetched) {
            if ((s.status ?? '').trim().toLowerCase() == 'active') {
              active = s;
              break;
            }
          }
          active ??= fetched.first;
          isAutoRenew.value = active.autoRenew ?? true;
        }
        return fetched;
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch subscriptions.';
        AppSnackbar.show(
          title: 'Subscriptions Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }
    } catch (e, stackTrace) {
      log('SUBSCRIPTIONS ERROR: $e');
      log('SUBSCRIPTIONS STACKTRACE: $stackTrace');
      if (showBlockingLoader) CustomLoader.hide();
      errorMessage.value = 'Something went wrong while loading subscriptions.';
      AppSnackbar.show(
        title: 'Error',
        message: errorMessage.value,
        isSuccess: false,
      );
      return [];
    }
  }
}
