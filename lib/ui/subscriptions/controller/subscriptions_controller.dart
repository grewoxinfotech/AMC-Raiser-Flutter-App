import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:raiser_amc/core/api_services/api_endpoint.dart';
import 'package:raiser_amc/core/api_services/const.dart';
import 'package:raiser_amc/core/network/internet_controller.dart';
import 'package:raiser_amc/core/pagination/controller/pagination_controller.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/utils/custom_error_dialog.dart';
import 'package:raiser_amc/core/utils/custom_loader.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/ui/subscriptions/modal/auto_renew_modal.dart';
import 'package:raiser_amc/ui/subscriptions/modal/create_order_modal.dart'
    as create_order_modal;
import 'package:raiser_amc/ui/subscriptions/modal/payment_verify_modal.dart'
    as payment_verify_modal;
import 'package:raiser_amc/ui/subscriptions/modal/plans_list_modal.dart'
    as plans_modal;
import 'package:raiser_amc/ui/subscriptions/modal/subscriptions_modal.dart';
import 'package:raiser_amc/ui/subscriptions/view/subscription_payment_failed_screen.dart';
import 'package:raiser_amc/ui/subscriptions/view/subscription_thank_you_screen.dart';

class SubscriptionsController extends PaginatedController<Subscriptions> {
  final GetConnect _api = GetConnect();

  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = ''.obs;
  final Rxn<DateTimeRange> selectedDateRange = Rxn<DateTimeRange>();
  final RxString errorMessage = ''.obs;
  final RxBool isAutoRenew = true.obs;
  final RxBool isTogglingAutoRenew = false.obs;
  final RxBool isPlansLoading = false.obs;
  final RxBool isUpgrading = false.obs;
  final RxList<plans_modal.Data> planList = <plans_modal.Data>[].obs;

  late final Razorpay _razorpay;
  int? _pendingPlanId;
  String? _pendingPlanName;
  String? _pendingBillingCycle;
  int? _pendingCompanyId;
  num? _pendingAmountInRupees;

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

  Future<void> fetchPlans() async {
    if (isPlansLoading.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();
    if (!hasInternet) return;

    try {
      isPlansLoading.value = true;

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) return;

      final response = await _api.get(
        ApiEndpoint.planLists,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      log('PLANS LIST URL: ${ApiEndpoint.planLists}');
      log('PLANS LIST STATUS: ${response.statusCode}');
      log('PLANS LIST RESPONSE: ${response.body}');

      if (response.body is! Map) return;

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );
      final result = plans_modal.PlansListModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;
      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        plansListModal = result;
        planList.assignAll(result.data ?? <plans_modal.Data>[]);
      }
    } catch (e, stackTrace) {
      log('PLANS LIST ERROR: $e');
      log('PLANS LIST STACKTRACE: $stackTrace');
    } finally {
      isPlansLoading.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadInitial();
      fetchPlans();
    });
  }

  @override
  void onClose() {
    _razorpay.clear();
    super.onClose();
  }

  Future<void> startRazorpayUpgrade({
    required int planId,
    required String planName,
    required String billingCycle,
  }) async {
    if (isUpgrading.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();
    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => startRazorpayUpgrade(
            planId: planId,
            planName: planName,
            billingCycle: billingCycle,
          ),
        );
      }
      return;
    }

    try {
      isUpgrading.value = true;
      CustomLoader.show(icon: Icons.payment_rounded);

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

      final String? companyIdStr = await SaveDataLocal.getCompanyId();
      final int? companyId = int.tryParse((companyIdStr ?? '').trim());

      final Map<String, dynamic> body = {
        if (companyId != null) 'companyId': companyId,
        'planId': planId,
        'billingCycle': billingCycle,
      };

      final response = await _api.post(
        ApiEndpoint.createOrder,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CREATE ORDER URL: ${ApiEndpoint.createOrder}');
      log('CREATE ORDER BODY: $body');
      log('CREATE ORDER STATUS: ${response.statusCode}');
      log('CREATE ORDER RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Order Error',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );
      final result = create_order_modal.CreateOrderModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;
      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess && result.data != null) {
        createOrderModal = result;
        final orderData = result.data!;

        _pendingPlanId = orderData.plan?.id ?? planId;
        _pendingPlanName = orderData.plan?.displayName ?? planName;
        _pendingBillingCycle = orderData.plan?.billingCycle ?? billingCycle;
        _pendingCompanyId = orderData.company?.id ?? companyId;
        _pendingAmountInRupees = orderData.amountInRupees;

        // Read logged-in user's name, phone, and email for Razorpay prefill
        final Map<String, dynamic>? loginData =
            await SaveDataLocal.getDataFromLocal();
        final Map<String, dynamic>? userMap = loginData?['user'] is Map
            ? Map<String, dynamic>.from(loginData!['user'] as Map)
            : null;
        final String loggedUserName =
            ((userMap?['name'] ?? await SaveDataLocal.getUserName()) ?? '')
                .toString()
                .trim();
        final String loggedUserPhone =
            (userMap?['phone'] ?? orderData.company?.phone ?? '')
                .toString()
                .trim();
        final String loggedUserEmail =
            ((userMap?['email'] ??
                        await SaveDataLocal.getEmail() ??
                        orderData.company?.email) ??
                    '')
                .toString()
                .trim();

        final String checkoutName = loggedUserName.isNotEmpty
            ? loggedUserName
            : (orderData.company?.name ?? 'Raiser AMC');

        final Map<String, dynamic> options = {
          'key': orderData.keyId ?? '',
          'amount': orderData.amount ?? 0,
          'order_id': orderData.orderId ?? '',
          'currency': orderData.currency ?? 'INR',
          'name': checkoutName,
          'description':
              '${_pendingPlanName ?? planName} (${_pendingBillingCycle ?? billingCycle})',
          'prefill': {
            'name': checkoutName,
            'contact': loggedUserPhone,
            'email': loggedUserEmail,
          },
          'theme': {'color': '#2563EB'},
        };

        log('RAZORPAY OPTIONS: $options');
        _razorpay.open(options);
      } else {
        AppSnackbar.show(
          title: 'Order Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to create Razorpay order.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('CREATE ORDER ERROR: $e');
      log('CREATE ORDER STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong while initiating payment.',
        isSuccess: false,
      );
    } finally {
      isUpgrading.value = false;
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    log('RAZORPAY SUCCESS: orderId=${response.orderId}, paymentId=${response.paymentId}');

    if (_pendingPlanId == null || _pendingBillingCycle == null) return;

    try {
      CustomLoader.show(icon: Icons.verified_rounded);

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

      final String startDate = _formatIsoDateOnly(DateTime.now());
      final Map<String, dynamic> body = {
        'planId': _pendingPlanId,
        'billingCycle': _pendingBillingCycle,
        'startDate': startDate,
        if (_pendingAmountInRupees != null) 'amount': _pendingAmountInRupees,
        'autoRenew': false,
        if (_pendingCompanyId != null) 'companyId': _pendingCompanyId,
        'razorpay_order_id': response.orderId,
        'razorpay_payment_id': response.paymentId,
        'razorpay_signature': response.signature,
      };

      final apiResponse = await _api.post(
        ApiEndpoint.verifyPayment,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('VERIFY PAYMENT URL: ${ApiEndpoint.verifyPayment}');
      log('VERIFY PAYMENT BODY: $body');
      log('VERIFY PAYMENT STATUS: ${apiResponse.statusCode}');
      log('VERIFY PAYMENT RESPONSE: ${apiResponse.body}');

      if (apiResponse.body is! Map) {
        AppSnackbar.show(
          title: 'Verification Error',
          message: 'Invalid server response while verifying payment.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        apiResponse.body,
      );
      final result = payment_verify_modal.PaymentVerifyModal.fromJson(
        responseData,
      );

      final bool httpSuccess =
          apiResponse.statusCode != null &&
          apiResponse.statusCode! >= 200 &&
          apiResponse.statusCode! < 300;
      final bool apiSuccess =
          result.statusCode == null ||
          result.statusCode == 200 ||
          result.statusCode == 201;
      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        paymentVerifyModal = result;
        final verifiedData = result.data;

        final String confirmedPlanName = _pendingPlanName ?? 'Subscription Plan';
        final String confirmedCycle =
            verifiedData?.billingCycle ?? _pendingBillingCycle ?? 'Monthly';
        final num confirmedAmount =
            verifiedData?.amount ?? _pendingAmountInRupees ?? 0;

        _pendingPlanId = null;
        _pendingPlanName = null;
        _pendingBillingCycle = null;
        _pendingCompanyId = null;
        _pendingAmountInRupees = null;

        await refreshList();

        Get.to(
          () => SubscriptionThankYouScreen(
            planName: confirmedPlanName,
            billingCycle: confirmedCycle,
            amount: confirmedAmount,
            paymentId: response.paymentId,
            startDate: verifiedData?.startDate,
            endDate: verifiedData?.endDate,
          ),
        );
      } else {
        final String failMsg =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to verify payment.';
        _openPaymentFailedScreen(failMsg);
      }
    } catch (e, stackTrace) {
      log('VERIFY PAYMENT ERROR: $e');
      log('VERIFY PAYMENT STACKTRACE: $stackTrace');
      CustomLoader.hide();
      _openPaymentFailedScreen(
        'Payment verification failed. Please contact support.',
      );
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    log('RAZORPAY ERROR: code=${response.code}, message=${response.message}');
    _openPaymentFailedScreen(
      response.message ?? 'Payment was cancelled or failed. Please try again.',
    );
  }

  void _openPaymentFailedScreen(String errorMessage) {
    final int? retryPlanId = _pendingPlanId;
    final String failedPlanName = _pendingPlanName ?? 'Subscription Plan';
    final String failedCycle = _pendingBillingCycle ?? 'Monthly';
    final num? failedAmount = _pendingAmountInRupees;

    _pendingPlanId = null;
    _pendingPlanName = null;
    _pendingBillingCycle = null;
    _pendingCompanyId = null;
    _pendingAmountInRupees = null;

    Get.to(
      () => SubscriptionPaymentFailedScreen(
        planName: failedPlanName,
        billingCycle: failedCycle,
        amount: failedAmount,
        errorMessage: errorMessage,
        onRetry: retryPlanId != null
            ? () => startRazorpayUpgrade(
                planId: retryPlanId,
                planName: failedPlanName,
                billingCycle: failedCycle,
              )
            : null,
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    log('RAZORPAY EXTERNAL WALLET: ${response.walletName}');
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
      await fetchPlans();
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
