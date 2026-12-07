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
import 'package:raiser_amc/ui/technicians/modal/create_technician_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/delete_technicians_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians__list_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians_details_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians_overview_modal.dart';
import 'package:raiser_amc/ui/technicians/modal/update_technician_modal.dart';

class TechniciansController extends PaginatedController<Users> {
  final GetConnect _api = GetConnect();

  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = 'All'.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isCreating = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isDeleting = false.obs;
  final RxBool isDetailsLoading = false.obs;
  final RxBool isOverviewLoading = false.obs;
  final Rxn<TechniciansDetailsModal> technicianDetails =
      Rxn<TechniciansDetailsModal>();
  final Rxn<TechniciansOverviewModal> technicianOverview =
      Rxn<TechniciansOverviewModal>();

  Timer? _searchDebounce;

  String get _statusFilter =>
      selectedStatus.value == 'All' ? '' : selectedStatus.value;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final bool isTech = await SaveDataLocal.isTechnician();
      final bool isClient = await SaveDataLocal.isClient();
      if (isTech || isClient) return;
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

  void onStatusChanged(String status) {
    if (selectedStatus.value == status) return;
    selectedStatus.value = status;
    loadInitial();
  }

  @override
  Future<void> refreshList() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    try {
      final int pagesToReload = currentPage.value < 1 ? 1 : currentPage.value;
      final List<Users> reloaded = [];
      for (int p = 1; p <= pagesToReload; p++) {
        final pageItems = await fetchTechnicians(p);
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
  Future<List<Users>> fetchItems(int page) => fetchTechnicians(page);

  Future<List<Users>> fetchTechnicians(int page) async {
    final bool isTech = await SaveDataLocal.isTechnician();
    final bool isClient = await SaveDataLocal.isClient();
    if (isTech || isClient) return [];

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
        CustomLoader.show(icon: Icons.engineering_outlined);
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

      final Uri uri = Uri.parse(ApiEndpoint.techniciansList).replace(
        queryParameters: {
          'page': page.toString(),
          'limit': '10',
          'search': searchQuery.value.trim(),
          'role': 'Technician',
          'status': _statusFilter,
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

      if (showBlockingLoader) CustomLoader.hide();

      log('TECHNICIANS LIST URL: $uri');
      log('TECHNICIANS LIST STATUS: ${response.statusCode}');
      log('TECHNICIANS LIST RESPONSE: ${response.body}');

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

      final result = TechniciansListModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        techniciansListModal = result;
        totalPages.value = result.data?.pagination?.totalPages ?? 1;
        totalItems.value = result.data?.pagination?.total ?? 0;
        return result.data?.users ?? [];
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch technicians.';
        AppSnackbar.show(
          title: 'Technicians Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }
    } catch (e, stackTrace) {
      log('TECHNICIANS LIST ERROR: $e');
      log('TECHNICIANS LIST STACKTRACE: $stackTrace');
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

  Future<void> createTechnician({
    required String name,
    required String email,
    required String phone,
    String? alternatePhone,
    String? businessName,
    String? gstNumber,
    required String street,
    String? landmark,
    required String city,
    required String state,
    required String postalCode,
    required String country,
    String? mapUrl,
    String? notes,
    required String password,
    String documentStatus = 'Non-Verified',
    String role = 'Technician',
    String status = 'Active',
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
          onTap: () => createTechnician(
            name: name,
            email: email,
            phone: phone,
            alternatePhone: alternatePhone,
            businessName: businessName,
            gstNumber: gstNumber,
            street: street,
            landmark: landmark,
            city: city,
            state: state,
            postalCode: postalCode,
            country: country,
            mapUrl: mapUrl,
            notes: notes,
            password: password,
            documentStatus: documentStatus,
            role: role,
            status: status,
          ),
        );
      }
      return;
    }

    try {
      isCreating.value = true;
      CustomLoader.show(icon: Icons.engineering_outlined);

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

      String? nullableText(String? v) =>
          (v == null || v.trim().isEmpty) ? null : v.trim();

      final Map<String, dynamic> body = {
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'alternatePhone': nullableText(alternatePhone),
        'businessName': nullableText(businessName),
        'gstNumber': nullableText(gstNumber),
        'street': street.trim(),
        'landmark': nullableText(landmark),
        'city': city.trim(),
        'state': state.trim(),
        'postalCode': postalCode.trim(),
        'country': country.trim(),
        'mapUrl': nullableText(mapUrl),
        'notes': nullableText(notes),
        'password': password,
        'role': role,
        'status': status,
        'documentStatus': documentStatus,
      };

      final response = await _api.post(
        ApiEndpoint.createTechnician,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CREATE TECHNICIAN URL: ${ApiEndpoint.createTechnician}');
      log('CREATE TECHNICIAN REQUEST: $body');
      log('CREATE TECHNICIAN STATUS: ${response.statusCode}');
      log('CREATE TECHNICIAN RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Create Technician Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = CreateTechniciansModal.fromJson(responseData);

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
        createTechniciansModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Technician Created',
          message: result.message ?? 'Technician created successfully.',
          isSuccess: true,
        );
        await refreshList();
      } else {
        AppSnackbar.show(
          title: 'Create Technician Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to create technician. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('CREATE TECHNICIAN ERROR: $e');
      log('CREATE TECHNICIAN STACKTRACE: $stackTrace');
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

  Future<TechniciansDetailsModal?> getTechnicianDetails({
    required String uuid,
  }) async {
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
          onTap: () => getTechnicianDetails(uuid: uuid),
        );
      }
      return null;
    }

    try {
      isDetailsLoading.value = true;
      CustomLoader.show(icon: Icons.engineering_outlined);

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

      final String url = '${ApiEndpoint.technicianDetails}/$uuid';
      final response = await _api.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('TECHNICIAN DETAILS URL: $url');
      log('TECHNICIAN DETAILS STATUS: ${response.statusCode}');
      log('TECHNICIAN DETAILS RESPONSE: ${response.body}');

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

      final result = TechniciansDetailsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        techniciansDetailsModal = result;
        technicianDetails.value = result;
        return result;
      } else {
        AppSnackbar.show(
          title: 'Details Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to fetch technician details.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e, stackTrace) {
      log('TECHNICIAN DETAILS ERROR: $e');
      log('TECHNICIAN DETAILS STACKTRACE: $stackTrace');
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

  Future<void> updateTechnician({
    required String uuid,
    required String name,
    required String email,
    required String phone,
    String? alternatePhone,
    String? businessName,
    String? gstNumber,
    required String street,
    String? landmark,
    required String city,
    required String state,
    required String postalCode,
    required String country,
    String? mapUrl,
    String? notes,
    String? password,
    String documentStatus = 'Non-Verified',
    String role = 'Technician',
    String status = 'Active',
  }) async {
    if (isUpdating.value) return;
    if (uuid.trim().isEmpty) {
      AppSnackbar.show(
        title: 'Update Technician Failed',
        message: 'Technician ID is missing.',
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
          onTap: () => updateTechnician(
            uuid: uuid,
            name: name,
            email: email,
            phone: phone,
            alternatePhone: alternatePhone,
            businessName: businessName,
            gstNumber: gstNumber,
            street: street,
            landmark: landmark,
            city: city,
            state: state,
            postalCode: postalCode,
            country: country,
            mapUrl: mapUrl,
            notes: notes,
            password: password,
            documentStatus: documentStatus,
            role: role,
            status: status,
          ),
        );
      }
      return;
    }

    try {
      isUpdating.value = true;
      CustomLoader.show(icon: Icons.engineering_outlined);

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

      String? nullableText(String? v) =>
          (v == null || v.trim().isEmpty) ? null : v.trim();

      final Map<String, dynamic> body = {
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'alternatePhone': nullableText(alternatePhone),
        'businessName': nullableText(businessName),
        'gstNumber': nullableText(gstNumber),
        'street': street.trim(),
        'landmark': nullableText(landmark),
        'city': city.trim(),
        'state': state.trim(),
        'postalCode': postalCode.trim(),
        'country': country.trim(),
        'mapUrl': nullableText(mapUrl),
        'notes': nullableText(notes),
        if (password != null && password.trim().isNotEmpty)
          'password': password,
        'role': role,
        'status': status,
        'documentStatus': documentStatus,
      };

      final String url = '${ApiEndpoint.updateTechnician}/${uuid.trim()}';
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

      log('UPDATE TECHNICIAN URL: $url');
      log('UPDATE TECHNICIAN REQUEST: $body');
      log('UPDATE TECHNICIAN STATUS: ${response.statusCode}');
      log('UPDATE TECHNICIAN RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Update Technician Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = UpdateTechniciansModal.fromJson(responseData);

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
        updateTechniciansModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Technician Updated',
          message: result.message ?? 'Technician updated successfully.',
          isSuccess: true,
        );
        await refreshList();
      } else {
        AppSnackbar.show(
          title: 'Update Technician Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update technician. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('UPDATE TECHNICIAN ERROR: $e');
      log('UPDATE TECHNICIAN STACKTRACE: $stackTrace');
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

  Future<void> deleteTechnician({required String uuid}) async {
    if (isDeleting.value) return;

    final String id = uuid.trim();
    if (id.isEmpty) {
      AppSnackbar.show(
        title: 'Delete Failed',
        message: 'Technician ID is missing.',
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
          onTap: () => deleteTechnician(uuid: id),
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

      final String url = '${ApiEndpoint.deleteTechnician}/$id';
      final response = await _api.delete(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('DELETE TECHNICIAN URL: $url');
      log('DELETE TECHNICIAN STATUS: ${response.statusCode}');
      log('DELETE TECHNICIAN RESPONSE: ${response.body}');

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

      final result = DeleteTechniciansModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        deleteTechniciansModal = result;
        items.removeWhere((e) => e.uuid == id);
        if (totalItems.value > 0) {
          totalItems.value -= 1;
        }

        AppSnackbar.show(
          title: 'Technician Deleted',
          message: result.message ?? 'Technician deleted successfully.',
          isSuccess: true,
        );
      } else {
        AppSnackbar.show(
          title: 'Delete Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to delete technician. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('DELETE TECHNICIAN ERROR: $e');
      log('DELETE TECHNICIAN STACKTRACE: $stackTrace');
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

  Future<void> updateTechnicianStatus({
    required String uuid,
    String status = 'Blocked',
  }) async {
    if (isUpdating.value) return;

    final String id = uuid.trim();
    if (id.isEmpty) {
      AppSnackbar.show(
        title: 'Status Update Failed',
        message: 'Technician ID is missing.',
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
          onTap: () => updateTechnicianStatus(uuid: id, status: status),
        );
      }
      return;
    }

    try {
      isUpdating.value = true;
      CustomLoader.show(icon: Icons.block_rounded);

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

      final Map<String, dynamic> body = {'status': status};
      final String url = '${ApiEndpoint.updateTechnician}/$id';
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

      log('BLOCK/STATUS TECHNICIAN URL: $url');
      log('BLOCK/STATUS TECHNICIAN REQUEST: $body');
      log('BLOCK/STATUS TECHNICIAN STATUS: ${response.statusCode}');
      log('BLOCK/STATUS TECHNICIAN RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Status Update Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = UpdateTechniciansModal.fromJson(responseData);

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
        updateTechniciansModal = result;
        AppSnackbar.show(
          title: status == 'Blocked' ? 'Technician Blocked' : 'Status Updated',
          message: result.message ?? 'Technician status updated successfully.',
          isSuccess: true,
        );
        await refreshList();
      } else {
        AppSnackbar.show(
          title: 'Status Update Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update technician status. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('BLOCK/STATUS TECHNICIAN ERROR: $e');
      log('BLOCK/STATUS TECHNICIAN STACKTRACE: $stackTrace');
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

  Future<TechniciansOverviewModal?> getTechnicianOverview({
    required String uuid,
  }) async {
    if (isOverviewLoading.value) return null;

    final String id = uuid.trim();
    if (id.isEmpty) {
      AppSnackbar.show(
        title: 'Overview Error',
        message: 'Technician ID is missing.',
        isSuccess: false,
      );
      return null;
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
          onTap: () => getTechnicianOverview(uuid: id),
        );
      }
      return null;
    }

    try {
      isOverviewLoading.value = true;
      CustomLoader.show(icon: Icons.engineering_outlined);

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

      final String url = '${ApiEndpoint.technicianOverview}/$id/overview';
      final response = await _api.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('TECHNICIAN OVERVIEW URL: $url');
      log('TECHNICIAN OVERVIEW STATUS: ${response.statusCode}');
      log('TECHNICIAN OVERVIEW RESPONSE: ${response.body}');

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

      final result = TechniciansOverviewModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        techniciansOverviewModal = result;
        technicianOverview.value = result;
        return result;
      } else {
        AppSnackbar.show(
          title: 'Overview Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to fetch technician overview.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e, stackTrace) {
      log('TECHNICIAN OVERVIEW ERROR: $e');
      log('TECHNICIAN OVERVIEW STACKTRACE: $stackTrace');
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
}
