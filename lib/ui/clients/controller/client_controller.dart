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
import 'package:raiser_amc/ui/clients/modal/add_client_modal.dart';
import 'package:raiser_amc/ui/clients/modal/client_details_modal.dart';
import 'package:raiser_amc/ui/clients/modal/client_overview_modal.dart';
import 'package:raiser_amc/ui/clients/modal/clients_list_modal.dart';
import 'package:raiser_amc/ui/clients/modal/delete_client_modal.dart';
import 'package:raiser_amc/ui/clients/modal/update_client_modal.dart';

class ClientController extends PaginatedController<Users> {
  final GetConnect _api = GetConnect();

  final RxInt selectedFilterIndex = 0.obs;
  final RxString searchQuery = ''.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isCreating = false.obs;
  final RxBool isDetailsLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isDeleting = false.obs;
  final RxBool isOverviewLoading = false.obs;
  final Rxn<ClientDetailsModal> clientDetails = Rxn<ClientDetailsModal>();
  final Rxn<ClientOverviewModal> clientOverview = Rxn<ClientOverviewModal>();

  Timer? _searchDebounce;

  String get _statusFilter {
    switch (selectedFilterIndex.value) {
      case 1:
        return 'Active';
      case 2:
        return 'Inactive';
      case 3:
        return 'Blocked';
      default:
        return '';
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

  void onFilterChanged(int index) {
    if (selectedFilterIndex.value == index) return;
    selectedFilterIndex.value = index;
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
  Future<List<Users>> fetchItems(int page) async {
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
        CustomLoader.show(icon: Icons.groups_outlined);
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

      final Uri uri = Uri.parse('${ApiEndpoint.clients}/list').replace(
        queryParameters: {
          'page': page.toString(),
          'limit': '10',
          'search': searchQuery.value.trim(),
          'role': 'Client',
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

      log('CLIENTS LIST URL: $uri');
      log('CLIENTS LIST STATUS: ${response.statusCode}');
      log('CLIENTS LIST RESPONSE: ${response.body}');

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

      final result = ClientsListModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        clientsListModal = result;
        totalPages.value = result.data?.pagination?.totalPages ?? 1;
        totalItems.value = result.data?.pagination?.total ?? 0;
        return result.data?.users ?? [];
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch clients.';
        AppSnackbar.show(
          title: 'Clients Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }
    } catch (e, stackTrace) {
      log('CLIENTS LIST ERROR: $e');
      log('CLIENTS LIST STACKTRACE: $stackTrace');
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

  Future<void> addClient({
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
    String role = 'Client',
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
          onTap: () => addClient(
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
            role: role,
            status: status,
          ),
        );
      }
      return;
    }

    try {
      isCreating.value = true;
      CustomLoader.show(icon: Icons.person_add_alt_1_rounded);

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
      };

      final response = await _api.post(
        ApiEndpoint.addClients,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('ADD CLIENT URL: ${ApiEndpoint.addClients}');
      log('ADD CLIENT REQUEST: $body');
      log('ADD CLIENT STATUS: ${response.statusCode}');
      log('ADD CLIENT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Create Client Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = AddClientsModal.fromJson(responseData);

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
        addClientsModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Client Created',
          message: result.message ?? 'Client created successfully.',
          isSuccess: true,
        );
        await refreshList();
      } else {
        AppSnackbar.show(
          title: 'Create Client Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to create client. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('ADD CLIENT ERROR: $e');
      log('ADD CLIENT STACKTRACE: $stackTrace');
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

  Future<ClientDetailsModal?> getClientDetails({required String uuid}) async {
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
          onTap: () => getClientDetails(uuid: uuid),
        );
      }
      return null;
    }

    try {
      isDetailsLoading.value = true;
      CustomLoader.show(icon: Icons.person_outline_rounded);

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

      final String url = '${ApiEndpoint.detailClients}/$uuid';
      final response = await _api.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CLIENT DETAILS URL: $url');
      log('CLIENT DETAILS STATUS: ${response.statusCode}');
      log('CLIENT DETAILS RESPONSE: ${response.body}');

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

      final result = ClientDetailsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        clientDetailsModal = result;
        clientDetails.value = result;
        return result;
      } else {
        AppSnackbar.show(
          title: 'Details Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to fetch client details.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e, stackTrace) {
      log('CLIENT DETAILS ERROR: $e');
      log('CLIENT DETAILS STACKTRACE: $stackTrace');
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

  Future<void> updateClient({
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
    String role = 'Client',
    String status = 'Active',
  }) async {
    if (isUpdating.value) return;

    if (uuid.trim().isEmpty) {
      AppSnackbar.show(
        title: 'Update Failed',
        message: 'Client ID is missing.',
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
          onTap: () => updateClient(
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
            role: role,
            status: status,
          ),
        );
      }
      return;
    }

    try {
      isUpdating.value = true;
      CustomLoader.show(icon: Icons.edit_rounded);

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
      };

      final String url = '${ApiEndpoint.editClients}${uuid.trim()}';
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

      log('UPDATE CLIENT URL: $url');
      log('UPDATE CLIENT REQUEST: $body');
      log('UPDATE CLIENT STATUS: ${response.statusCode}');
      log('UPDATE CLIENT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Update Client Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = UpdateClientModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        updateClientModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Client Updated',
          message: result.message ?? 'User updated successfully.',
          isSuccess: true,
        );
        await refreshList();
      } else {
        AppSnackbar.show(
          title: 'Update Client Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update client. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('UPDATE CLIENT ERROR: $e');
      log('UPDATE CLIENT STACKTRACE: $stackTrace');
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

  Future<void> deleteClient({required String uuid}) async {
    if (isDeleting.value) return;

    final String id = uuid.trim();
    if (id.isEmpty) {
      AppSnackbar.show(
        title: 'Delete Failed',
        message: 'Client ID is missing.',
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
          onTap: () => deleteClient(uuid: id),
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

      final String url = '${ApiEndpoint.deleteClients}$id';
      final response = await _api.delete(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('DELETE CLIENT URL: $url');
      log('DELETE CLIENT STATUS: ${response.statusCode}');
      log('DELETE CLIENT RESPONSE: ${response.body}');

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

      final result = DeleteClientModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        deleteClientModal = result;
        items.removeWhere((e) => e.uuid == id);
        if (totalItems.value > 0) {
          totalItems.value -= 1;
        }

        AppSnackbar.show(
          title: 'Client Deleted',
          message: result.message ?? 'Client deleted successfully.',
          isSuccess: true,
        );
      } else {
        AppSnackbar.show(
          title: 'Delete Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to delete client. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('DELETE CLIENT ERROR: $e');
      log('DELETE CLIENT STACKTRACE: $stackTrace');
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

  Future<ClientOverviewModal?> getClientOverview({required String uuid}) async {
    if (isOverviewLoading.value) return null;

    final String id = uuid.trim();
    if (id.isEmpty) {
      AppSnackbar.show(
        title: 'Overview Error',
        message: 'Client ID is missing.',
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
          onTap: () => getClientOverview(uuid: id),
        );
      }
      return null;
    }

    try {
      isOverviewLoading.value = true;
      CustomLoader.show(icon: Icons.person_outline_rounded);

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

      final String url = '${ApiEndpoint.clientOverview}/$id/overview';
      final response = await _api.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CLIENT OVERVIEW URL: $url');
      log('CLIENT OVERVIEW STATUS: ${response.statusCode}');
      log('CLIENT OVERVIEW RESPONSE: ${response.body}');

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

      final result = ClientOverviewModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        clientOverviewModal = result;
        clientOverview.value = result;
        return result;
      } else {
        AppSnackbar.show(
          title: 'Overview Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to fetch client overview.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e, stackTrace) {
      log('CLIENT OVERVIEW ERROR: $e');
      log('CLIENT OVERVIEW STACKTRACE: $stackTrace');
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
