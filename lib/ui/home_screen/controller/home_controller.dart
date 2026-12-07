import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/api_services/api_endpoint.dart';
import 'package:raiser_amc/core/api_services/const.dart';
import 'package:raiser_amc/core/network/internet_controller.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/utils/custom_error_dialog.dart';
import 'package:raiser_amc/core/utils/custom_loader.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/ui/home_screen/modal/client_home_modal.dart';
import 'package:raiser_amc/ui/home_screen/modal/home_modal.dart';
import 'package:raiser_amc/ui/home_screen/modal/technician_home_modal.dart';

class HomeController extends GetxController {
  final GetConnect _api = GetConnect();

  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;

  Rxn<HomeModal> homeData = Rxn<HomeModal>();
  Rxn<TechnicianHomeModal> technicianHomeData = Rxn<TechnicianHomeModal>();
  Rxn<ClientHomeModal> clientHomeData = Rxn<ClientHomeModal>();

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final isTech = await SaveDataLocal.isTechnician();
      final isClient = await SaveDataLocal.isClient();
      if (isTech) {
        getTechnicianHomeData();
      } else if (isClient) {
        getClientHomeData();
      } else {
        getHomeData();
      }
    });
  }

  Future<void> getHomeData() async {
    if (isLoading.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => getHomeData(),
        );
      }
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';
      CustomLoader.show(icon: Icons.dashboard_rounded);

      final token = await SaveDataLocal.getToken();

      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        errorMessage.value = 'Authentication token not found';
        AppSnackbar.show(
          title: 'Session Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return;
      }

      final response = await _api.get(
        ApiEndpoint.home,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      CustomLoader.hide();

      log('HOME API URL: ${ApiEndpoint.home}');
      log('HOME API STATUS: ${response.statusCode}');
      log('HOME API RESPONSE: ${response.body}');

      if (response.body is! Map) {
        errorMessage.value = 'Invalid server response. Please try again.';
        AppSnackbar.show(
          title: 'Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = HomeModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {

        homeData.value = result;
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch dashboard data.';
        AppSnackbar.show(
          title: 'Dashboard Error',
          message: errorMessage.value,
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('HOME API ERROR: $e');
      log('HOME API STACKTRACE: $stackTrace');
      CustomLoader.hide();
      errorMessage.value = 'Something went wrong. Please try again.';
      AppSnackbar.show(
        title: 'Error',
        message: errorMessage.value,
        isSuccess: false,
      );
    } finally {
      CustomLoader.hide();
      isLoading.value = false;
    }
  }

  Future<void> getTechnicianHomeData() async {
    if (isLoading.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => getTechnicianHomeData(),
        );
      }
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';
      CustomLoader.show(icon: Icons.dashboard_rounded);

      final token = await SaveDataLocal.getToken();

      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        errorMessage.value = 'Authentication token not found';
        AppSnackbar.show(
          title: 'Session Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return;
      }

      final response = await _api.get(
        ApiEndpoint.TechnicianHome,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      CustomLoader.hide();

      log('TECHNICIAN HOME API URL: ${ApiEndpoint.TechnicianHome}');
      log('TECHNICIAN HOME API STATUS: ${response.statusCode}');
      log('TECHNICIAN HOME API RESPONSE: ${response.body}');

      if (response.body is! Map) {
        errorMessage.value = 'Invalid server response. Please try again.';
        AppSnackbar.show(
          title: 'Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = TechnicianHomeModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        technicianHomeModal = result;
        technicianHomeData.value = result;
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch dashboard data.';
        AppSnackbar.show(
          title: 'Dashboard Error',
          message: errorMessage.value,
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('TECHNICIAN HOME API ERROR: $e');
      log('TECHNICIAN HOME API STACKTRACE: $stackTrace');
      CustomLoader.hide();
      errorMessage.value = 'Something went wrong. Please try again.';
      AppSnackbar.show(
        title: 'Error',
        message: errorMessage.value,
        isSuccess: false,
      );
    } finally {
      CustomLoader.hide();
      isLoading.value = false;
    }
  }

  Future<void> getClientHomeData() async {
    if (isLoading.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => getClientHomeData(),
        );
      }
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';
      CustomLoader.show(icon: Icons.dashboard_rounded);

      final token = await SaveDataLocal.getToken();

      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        errorMessage.value = 'Authentication token not found';
        AppSnackbar.show(
          title: 'Session Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return;
      }

      final response = await _api.get(
        ApiEndpoint.clientHome,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      CustomLoader.hide();

      log('CLIENT HOME API URL: ${ApiEndpoint.clientHome}');
      log('CLIENT HOME API STATUS: ${response.statusCode}');
      log('CLIENT HOME API RESPONSE: ${response.body}');

      if (response.body is! Map) {
        errorMessage.value = 'Invalid server response. Please try again.';
        AppSnackbar.show(
          title: 'Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = ClientHomeModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        clientHomeModal = result;
        clientHomeData.value = result;
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch dashboard data.';
        AppSnackbar.show(
          title: 'Dashboard Error',
          message: errorMessage.value,
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('CLIENT HOME API ERROR: $e');
      log('CLIENT HOME API STACKTRACE: $stackTrace');
      CustomLoader.hide();
      errorMessage.value = 'Something went wrong. Please try again.';
      AppSnackbar.show(
        title: 'Error',
        message: errorMessage.value,
        isSuccess: false,
      );
    } finally {
      CustomLoader.hide();
      isLoading.value = false;
    }
  }

  // Refresh dashboard
  Future<void> refreshHome() async {
    final isTech = await SaveDataLocal.isTechnician();
    final isClient = await SaveDataLocal.isClient();
    if (isTech) {
      await getTechnicianHomeData();
    } else if (isClient) {
      await getClientHomeData();
    } else {
      await getHomeData();
    }
  }
}
