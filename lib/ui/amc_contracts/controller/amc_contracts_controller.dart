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
import 'package:raiser_amc/ui/amc_contracts/modal/amc_contracts_modal.dart';
import 'package:raiser_amc/ui/clients/modal/clients_list_modal.dart'
    as client_modal;
import 'package:raiser_amc/ui/equipment/modal/equipment_list_modal.dart'
    as equip_modal;

class AmcContractsController extends PaginatedController<Amcs> {
  final GetConnect _api = GetConnect();

  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = 'All Statuses'.obs;
  final RxString selectedFrequency = 'All Frequencies'.obs;
  final Rxn<DateTimeRange> selectedDateRange = Rxn<DateTimeRange>();
  final RxString errorMessage = ''.obs;
  final RxList<client_modal.Users> clientDropdownList =
      <client_modal.Users>[].obs;
  final RxList<equip_modal.Equipments> equipmentDropdownList =
      <equip_modal.Equipments>[].obs;

  Timer? _searchDebounce;

  String get _statusFilter =>
      (selectedStatus.value == 'All Statuses' || selectedStatus.value == 'All')
      ? ''
      : selectedStatus.value;

  String get _frequencyFilter =>
      selectedFrequency.value == 'All Frequencies'
      ? ''
      : selectedFrequency.value;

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
    required String status,
    required String frequency,
    DateTimeRange? dateRange,
  }) {
    selectedStatus.value = status;
    selectedFrequency.value = frequency;
    selectedDateRange.value = dateRange;
    loadInitial();
  }

  void resetFilters() {
    selectedStatus.value = 'All Statuses';
    selectedFrequency.value = 'All Frequencies';
    selectedDateRange.value = null;
    loadInitial();
  }

  @override
  Future<void> refreshList() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    try {
      final int pagesToReload = currentPage.value < 1 ? 1 : currentPage.value;
      final List<Amcs> reloaded = [];
      for (int p = 1; p <= pagesToReload; p++) {
        final pageItems = await fetchItems(p);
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
  Future<List<Amcs>> fetchItems(int page) async {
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
        CustomLoader.show(icon: Icons.verified_user_outlined);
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

      final String companyId = await SaveDataLocal.getCompanyId() ?? '';

      final Uri uri = Uri.parse(ApiEndpoint.amcContractsList).replace(
        queryParameters: {
          'page': page.toString(),
          'limit': '10',
          'search': searchQuery.value.trim(),
          'status': _statusFilter,
          'serviceFrequency': _frequencyFilter,
          'companyId': companyId,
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

      log('AMC LIST URL: $uri');
      log('AMC LIST STATUS: ${response.statusCode}');
      log('AMC LIST RESPONSE: ${response.body}');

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

      final result = AmcContractsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        amcContractsModal = result;
        totalPages.value = result.data?.pagination?.totalPages ?? 1;
        totalItems.value = result.data?.pagination?.total ?? 0;
        return result.data?.amcs ?? [];
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch AMC contracts.';
        AppSnackbar.show(
          title: 'AMC Contracts Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }
    } catch (e, stackTrace) {
      log('AMC LIST ERROR: $e');
      log('AMC LIST STACKTRACE: $stackTrace');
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

  Future<void> fetchClientsForDropdown() async {
    try {
      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) return;

      final String companyId = await SaveDataLocal.getCompanyId() ?? '';

      final Uri uri = Uri.parse('${ApiEndpoint.clients}/list').replace(
        queryParameters: {
          'page': '1',
          'limit': '100',
          'search': '',
          'role': 'Client',
          'status': '',
          'companyId': companyId,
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

      if (response.body is Map) {
        final result = client_modal.ClientsListModal.fromJson(
          Map<String, dynamic>.from(response.body),
        );
        if (result.status?.toLowerCase() == 'success') {
          clientDropdownList.assignAll(result.data?.users ?? []);
        }
      }
    } catch (e) {
      log('AMC CLIENT DROPDOWN ERROR: $e');
    }
  }

  Future<void> fetchEquipmentsForDropdown() async {
    try {
      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) return;

      final String companyId = await SaveDataLocal.getCompanyId() ?? '';

      final Uri uri = Uri.parse(ApiEndpoint.equipmentList).replace(
        queryParameters: {
          'page': '1',
          'limit': '100',
          'search': '',
          'category': '',
          'itemType': '',
          'companyId': companyId,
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

      if (response.body is Map) {
        final result = equip_modal.EquipmentListModal.fromJson(
          Map<String, dynamic>.from(response.body),
        );
        if (result.status?.toLowerCase() == 'success') {
          equipmentDropdownList.assignAll(result.data?.equipments ?? []);
        }
      }
    } catch (e) {
      log('AMC EQUIPMENT DROPDOWN ERROR: $e');
    }
  }
}
