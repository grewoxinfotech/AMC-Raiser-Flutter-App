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
import 'package:raiser_amc/ui/amc_contracts/modal/amc_details_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/amc_overview_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/create_amc_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/delete_amc_modal.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/update_amc_modal.dart';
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
  final RxBool isCreating = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isDeleting = false.obs;
  final RxBool isDetailsLoading = false.obs;
  final Rxn<AmcDetailsModal> amcDetails = Rxn<AmcDetailsModal>();
  final RxBool isOverviewLoading = false.obs;
  final Rxn<AmcOverviewModal> amcOverview = Rxn<AmcOverviewModal>();
  final RxList<client_modal.Users> clientDropdownList =
      <client_modal.Users>[].obs;
  final RxList<equip_modal.Equipments> equipmentDropdownList =
      <equip_modal.Equipments>[].obs;
  final RxList<Amcs> amcsByClientDropdownList = <Amcs>[].obs;
  final RxBool isAmcsByClientLoading = false.obs;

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

  Future<void> fetchAmcsForClientDropdown({required int clientId}) async {
    try {
      isAmcsByClientLoading.value = true;
      amcsByClientDropdownList.clear();

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) return;

      final String companyId = await SaveDataLocal.getCompanyId() ?? '';

      final Uri uri = Uri.parse(ApiEndpoint.amcContractsList).replace(
        queryParameters: {
          'page': '1',
          'limit': '100',
          'clientId': clientId.toString(),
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

      log('AMC BY CLIENT URL: $uri');
      log('AMC BY CLIENT STATUS: ${response.statusCode}');

      if (response.body is Map) {
        final result = AmcContractsModal.fromJson(
          Map<String, dynamic>.from(response.body),
        );
        if (result.status?.toLowerCase() == 'success') {
          final filtered = (result.data?.amcs ?? [])
              .where((e) => e.clientId == clientId || e.client?.id == clientId)
              .toList();
          amcsByClientDropdownList.assignAll(filtered);
        }
      }
    } catch (e) {
      log('AMC BY CLIENT DROPDOWN ERROR: $e');
    } finally {
      isAmcsByClientLoading.value = false;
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

  Future<void> createAmc({
    required String clientId,
    required String equipmentId,
    required String amcType,
    required int numberOfServices,
    String? assignedTechnicianId,
    required DateTime startDate,
    required DateTime endDate,
    required String serviceFrequency,
    required num totalAmount,
    String hsnCode = '9987',
    num taxRate = 0,
    num paidAmount = 0,
    String paymentStatus = 'Pending',
    String status = 'Active',
    String terms = '',
  }) async {
    if (isCreating.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => createAmc(
            clientId: clientId,
            equipmentId: equipmentId,
            amcType: amcType,
            numberOfServices: numberOfServices,
            assignedTechnicianId: assignedTechnicianId,
            startDate: startDate,
            endDate: endDate,
            serviceFrequency: serviceFrequency,
            totalAmount: totalAmount,
            hsnCode: hsnCode,
            taxRate: taxRate,
            paidAmount: paidAmount,
            paymentStatus: paymentStatus,
            status: status,
            terms: terms,
          ),
        );
      }
      return;
    }

    try {
      isCreating.value = true;
      CustomLoader.show(icon: Icons.assignment_add);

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

      final Map<String, dynamic> body = {
        'clientId': clientId,
        'equipmentId': equipmentId,
        'amcType': amcType,
        'numberOfServices': numberOfServices,
        if (assignedTechnicianId != null && assignedTechnicianId.trim().isNotEmpty)
          'assignedTechnicianId': assignedTechnicianId.trim(),
        'startDate': startDate.toUtc().toIso8601String(),
        'endDate': endDate.toUtc().toIso8601String(),
        'serviceFrequency': serviceFrequency,
        'totalAmount': totalAmount,
        'hsnCode': hsnCode.trim().isEmpty ? '9987' : hsnCode.trim(),
        'taxRate': taxRate,
        'paidAmount': paidAmount,
        'paymentStatus': paymentStatus,
        'status': status,
        'terms': terms,
      };

      final response = await _api.post(
        ApiEndpoint.createAmc,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CREATE AMC URL: ${ApiEndpoint.createAmc}');
      log('CREATE AMC REQUEST: $body');
      log('CREATE AMC STATUS: ${response.statusCode}');
      log('CREATE AMC RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Create AMC Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = CreateAmcModal.fromJson(responseData);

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
        createAmcModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'AMC Created',
          message: result.message ?? 'AMC created successfully.',
          isSuccess: true,
        );
        await refreshList();
      } else {
        AppSnackbar.show(
          title: 'Create AMC Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to create AMC. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('CREATE AMC ERROR: $e');
      log('CREATE AMC STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
    } finally {
      CustomLoader.hide();
      isCreating.value = false;
    }
  }

  Future<AmcDetailsModal?> getAmcDetails({required int id}) async {
    if (isDetailsLoading.value) return null;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => getAmcDetails(id: id),
        );
      }
      return null;
    }

    try {
      isDetailsLoading.value = true;
      CustomLoader.show(icon: Icons.assignment_outlined);

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        AppSnackbar.show(
          title: 'Session Error',
          message: 'Authentication token not found.',
          isSuccess: false,
        );
        return null;
      }

      final String url = '${ApiEndpoint.amcDetails}/$id';
      final response = await _api.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('AMC DETAILS URL: $url');
      log('AMC DETAILS STATUS: ${response.statusCode}');
      log('AMC DETAILS RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Details Error',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return null;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = AmcDetailsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        amcDetailsModal = result;
        amcDetails.value = result;
        return result;
      } else {
        AppSnackbar.show(
          title: 'Details Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to fetch AMC details.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e, stackTrace) {
      log('AMC DETAILS ERROR: $e');
      log('AMC DETAILS STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return null;
    } finally {
      CustomLoader.hide();
      isDetailsLoading.value = false;
    }
  }

  Future<AmcOverviewModal?> getAmcOverview({required int id}) async {
    if (isOverviewLoading.value) return null;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => getAmcOverview(id: id),
        );
      }
      return null;
    }

    try {
      isOverviewLoading.value = true;
      CustomLoader.show(icon: Icons.assignment_outlined);

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        AppSnackbar.show(
          title: 'Session Error',
          message: 'Authentication token not found.',
          isSuccess: false,
        );
        return null;
      }

      final String url = '${ApiEndpoint.amcOverview}/$id';
      final response = await _api.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('AMC OVERVIEW URL: $url');
      log('AMC OVERVIEW STATUS: ${response.statusCode}');
      log('AMC OVERVIEW RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Overview Error',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return null;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = AmcOverviewModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        amcOverviewModal = result;
        amcOverview.value = result;
        return result;
      } else {
        AppSnackbar.show(
          title: 'Overview Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to fetch AMC overview.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e, stackTrace) {
      log('AMC OVERVIEW ERROR: $e');
      log('AMC OVERVIEW STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return null;
    } finally {
      CustomLoader.hide();
      isOverviewLoading.value = false;
    }
  }

  Future<void> updateAmc({
    required int id,
    String? contractNumber,
    required String clientId,
    required String equipmentId,
    required String amcType,
    required int numberOfServices,
    String? assignedTechnicianId,
    required DateTime startDate,
    required DateTime endDate,
    required String serviceFrequency,
    required num totalAmount,
    String hsnCode = '9987',
    num taxRate = 0,
    num paidAmount = 0,
    String paymentStatus = 'Pending',
    String status = 'Active',
    String terms = '',
  }) async {
    if (isUpdating.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => updateAmc(
            id: id,
            contractNumber: contractNumber,
            clientId: clientId,
            equipmentId: equipmentId,
            amcType: amcType,
            numberOfServices: numberOfServices,
            assignedTechnicianId: assignedTechnicianId,
            startDate: startDate,
            endDate: endDate,
            serviceFrequency: serviceFrequency,
            totalAmount: totalAmount,
            hsnCode: hsnCode,
            taxRate: taxRate,
            paidAmount: paidAmount,
            paymentStatus: paymentStatus,
            status: status,
            terms: terms,
          ),
        );
      }
      return;
    }

    try {
      isUpdating.value = true;
      CustomLoader.show(icon: Icons.assignment_outlined);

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

      final Map<String, dynamic> body = {
        if (contractNumber != null && contractNumber.trim().isNotEmpty)
          'contractNumber': contractNumber.trim(),
        'clientId': clientId,
        'equipmentId': equipmentId,
        'amcType': amcType,
        'numberOfServices': numberOfServices,
        if (assignedTechnicianId != null && assignedTechnicianId.trim().isNotEmpty)
          'assignedTechnicianId': assignedTechnicianId.trim(),
        'startDate': startDate.toUtc().toIso8601String(),
        'endDate': endDate.toUtc().toIso8601String(),
        'serviceFrequency': serviceFrequency,
        'totalAmount': totalAmount,
        'hsnCode': hsnCode.trim().isEmpty ? '9987' : hsnCode.trim(),
        'taxRate': taxRate,
        'paidAmount': paidAmount,
        'paymentStatus': paymentStatus,
        'status': status,
        'terms': terms,
      };

      final String url = '${ApiEndpoint.updateAmc}/$id';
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

      log('UPDATE AMC URL: $url');
      log('UPDATE AMC REQUEST: $body');
      log('UPDATE AMC STATUS: ${response.statusCode}');
      log('UPDATE AMC RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Update AMC Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = UpdateAmcModal.fromJson(responseData);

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
        updateAmcModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'AMC Updated',
          message: result.message ?? 'AMC updated successfully.',
          isSuccess: true,
        );
        await refreshList();
      } else {
        AppSnackbar.show(
          title: 'Update AMC Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update AMC. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('UPDATE AMC ERROR: $e');
      log('UPDATE AMC STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
    } finally {
      CustomLoader.hide();
      isUpdating.value = false;
    }
  }

  Future<void> deleteAmc({required int id}) async {
    if (isDeleting.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => deleteAmc(id: id),
        );
      }
      return;
    }

    try {
      isDeleting.value = true;
      CustomLoader.show(icon: Icons.delete_outline_rounded);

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

      final String url = '${ApiEndpoint.deleteAmc}/$id';
      final response = await _api.delete(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('DELETE AMC URL: $url');
      log('DELETE AMC STATUS: ${response.statusCode}');
      log('DELETE AMC RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Delete Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = DeleteAmcModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        deleteAmcModal = result;
        items.removeWhere((e) => e.id == id);
        if (totalItems.value > 0) {
          totalItems.value -= 1;
        }

        AppSnackbar.show(
          title: 'AMC Deleted',
          message: result.message ?? 'AMC deleted successfully.',
          isSuccess: true,
        );
      } else {
        AppSnackbar.show(
          title: 'Delete Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to delete AMC. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('DELETE AMC ERROR: $e');
      log('DELETE AMC STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
    } finally {
      CustomLoader.hide();
      isDeleting.value = false;
    }
  }
}
