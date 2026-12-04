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
import 'package:raiser_amc/ui/invoices/controller/invoice_controller.dart';
import 'package:raiser_amc/ui/payment/modal/create_payment_modal.dart'
    as create_payment;
import 'package:raiser_amc/ui/payment/modal/payment_list_modal.dart';
import 'package:raiser_amc/ui/payment/modal/update_payment_modal.dart'
    as update_payment;

class PaymentsController extends PaginatedController<Payments> {
  final GetConnect _api = GetConnect();

  final RxString searchQuery = ''.obs;
  final RxString selectedPaymentMethod = 'All'.obs;
  final Rxn<DateTimeRange> selectedDateRange = Rxn<DateTimeRange>();
  final RxString errorMessage = ''.obs;
  final RxBool isCreating = false.obs;
  final RxBool isUpdating = false.obs;

  Timer? _searchDebounce;

  String get _paymentMethodFilter =>
      (selectedPaymentMethod.value == 'All' ||
              selectedPaymentMethod.value == 'All Methods')
          ? ''
          : selectedPaymentMethod.value;

  String _formatIsoDateOnly(DateTime? dt) {
    if (dt == null) return '';
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadInitial();
    });
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    super.onClose();
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 450), () {
      loadInitial();
    });
  }

  void applyFilters({
    required String paymentMethod,
    DateTimeRange? dateRange,
  }) {
    selectedPaymentMethod.value = paymentMethod;
    selectedDateRange.value = dateRange;
    loadInitial();
  }

  void resetFilters() {
    selectedPaymentMethod.value = 'All';
    selectedDateRange.value = null;
    loadInitial();
  }

  @override
  Future<void> refreshList() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    try {
      final int pagesToReload = currentPage.value < 1 ? 1 : currentPage.value;
      final List<Payments> reloaded = [];
      for (int p = 1; p <= pagesToReload; p++) {
        final pageItems = await fetchPayments(p);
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
  Future<List<Payments>> fetchItems(int page) => fetchPayments(page);

  Future<List<Payments>> fetchPayments(int page) async {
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
        CustomLoader.show(icon: Icons.payments_outlined);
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

      final Uri uri = Uri.parse(ApiEndpoint.paymentList).replace(
        queryParameters: {
          'page': page.toString(),
          'limit': '10',
          'search': searchQuery.value.trim(),
          'paymentMethod': _paymentMethodFilter,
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

      log('PAYMENT LIST URL: $uri');
      log('PAYMENT LIST STATUS: ${response.statusCode}');
      log('PAYMENT LIST RESPONSE: ${response.body}');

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

      final result = PaymentListModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        paymentListModal = result;
        totalPages.value = result.data?.totalPages ?? 1;
        totalItems.value = result.data?.total ?? 0;
        return result.data?.payments ?? [];
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch payments.';
        AppSnackbar.show(
          title: 'Payments Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }
    } catch (e, stackTrace) {
      log('PAYMENT LIST ERROR: $e');
      log('PAYMENT LIST STACKTRACE: $stackTrace');
      if (showBlockingLoader) CustomLoader.hide();
      errorMessage.value = 'Something went wrong. Please try again.';
      AppSnackbar.show(
        title: 'Error',
        message: errorMessage.value,
        isSuccess: false,
      );
      return [];
    } finally {
      if (showBlockingLoader) CustomLoader.hide();
    }
  }

  Future<bool> createPayment({
    required int invoiceId,
    required String receiptNumber,
    required num amount,
    required String paymentDate,
    required String paymentMethod,
    String? transactionReference,
    String notes = '',
  }) async {
    if (isCreating.value) return false;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => createPayment(
            invoiceId: invoiceId,
            receiptNumber: receiptNumber,
            amount: amount,
            paymentDate: paymentDate,
            paymentMethod: paymentMethod,
            transactionReference: transactionReference,
            notes: notes,
          ),
        );
      }
      return false;
    }

    try {
      isCreating.value = true;
      CustomLoader.show(icon: Icons.payments_outlined);

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        AppSnackbar.show(
          title: 'Session Error',
          message: 'Authentication token not found.',
          isSuccess: false,
        );
        return false;
      }

      final String trimmedRef = (transactionReference ?? '').trim();
      final Map<String, dynamic> body = {
        if (receiptNumber.trim().isNotEmpty)
          'receiptNumber': receiptNumber.trim(),
        'invoiceId': invoiceId,
        'amount': amount,
        'paymentDate': paymentDate,
        'paymentMethod': paymentMethod,
        'transactionReference': trimmedRef.isEmpty ? null : trimmedRef,
        'notes': notes.trim(),
      };

      final response = await _api.post(
        ApiEndpoint.createPayment,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CREATE PAYMENT URL: ${ApiEndpoint.createPayment}');
      log('CREATE PAYMENT REQUEST: $body');
      log('CREATE PAYMENT STATUS: ${response.statusCode}');
      log('CREATE PAYMENT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Create Payment Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = create_payment.CreatePaymentModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null ||
          result.statusCode == 200 ||
          result.statusCode == 201;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        createPaymentModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Payment Recorded',
          message: result.message ?? 'Payment recorded successfully.',
          isSuccess: true,
        );
        await refreshList();
        if (Get.isRegistered<InvoiceController>()) {
          Get.find<InvoiceController>().refreshList();
        }
        return true;
      } else {
        AppSnackbar.show(
          title: 'Create Payment Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to record payment. Please try again.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('CREATE PAYMENT ERROR: $e');
      log('CREATE PAYMENT STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return false;
    } finally {
      isCreating.value = false;
      CustomLoader.hide();
    }
  }

  Future<bool> updatePayment({
    required int paymentId,
    required String receiptNumber,
    required String paymentDate,
    required String paymentMethod,
    String? transactionReference,
    String notes = '',
  }) async {
    if (isUpdating.value) return false;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => updatePayment(
            paymentId: paymentId,
            receiptNumber: receiptNumber,
            paymentDate: paymentDate,
            paymentMethod: paymentMethod,
            transactionReference: transactionReference,
            notes: notes,
          ),
        );
      }
      return false;
    }

    try {
      isUpdating.value = true;
      CustomLoader.show(icon: Icons.payments_outlined);

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        AppSnackbar.show(
          title: 'Session Error',
          message: 'Authentication token not found.',
          isSuccess: false,
        );
        return false;
      }

      final String trimmedRef = (transactionReference ?? '').trim();
      final Map<String, dynamic> body = {
        'receiptNumber': receiptNumber.trim(),
        'paymentDate': paymentDate,
        'paymentMethod': paymentMethod,
        'transactionReference': trimmedRef.isEmpty ? null : trimmedRef,
        'notes': notes.trim(),
      };

      final String url = '${ApiEndpoint.updatePayment}/$paymentId';
      final response = await _api.put(
        url,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('UPDATE PAYMENT URL: $url');
      log('UPDATE PAYMENT REQUEST: $body');
      log('UPDATE PAYMENT STATUS: ${response.statusCode}');
      log('UPDATE PAYMENT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Update Payment Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = update_payment.UpdatePaymentModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null ||
          result.statusCode == 200 ||
          result.statusCode == 201;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        updatePaymentModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Payment Updated',
          message: result.message ?? 'Payment receipt updated successfully.',
          isSuccess: true,
        );
        await refreshList();
        if (Get.isRegistered<InvoiceController>()) {
          Get.find<InvoiceController>().refreshList();
        }
        return true;
      } else {
        AppSnackbar.show(
          title: 'Update Payment Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update payment receipt. Please try again.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('UPDATE PAYMENT ERROR: $e');
      log('UPDATE PAYMENT STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return false;
    } finally {
      isUpdating.value = false;
      CustomLoader.hide();
    }
  }
}
