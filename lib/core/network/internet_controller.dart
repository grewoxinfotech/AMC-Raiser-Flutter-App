
import 'dart:io';
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:raiser_amc/core/utils/custom_dialog.dart';

class InternetController extends GetxController {
  final Connectivity _connectivity = Connectivity();

  final RxBool isConnected = true.obs;
  final RxBool isChecking = false.obs;
  bool _isNoInternetDialogOpen = false;

  @override
  void onInit() {
    super.onInit();

    ever<bool>(isConnected, _handleConnectivityChange);

    checkInternet();

    _connectivity.onConnectivityChanged.listen((results) {
      checkInternet();
    });
  }

  void _handleConnectivityChange(bool connected) {
    if (!connected) {
      if (Get.overlayContext != null &&
          !_isNoInternetDialogOpen &&
          !(Get.isDialogOpen ?? false)) {
        _isNoInternetDialogOpen = true;
        showCustomDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          yesButtonText: 'Retry',
          onYes: () {
            _isNoInternetDialogOpen = false;
            checkInternet();
          },
          onNo: () {
            _isNoInternetDialogOpen = false;
          },
        );
      }
    } else if (_isNoInternetDialogOpen) {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
      _isNoInternetDialogOpen = false;
    }
  }

  // Check actual internet connection
  Future<bool> checkInternet() async {
    try {
      isChecking.value = true;

      final List<ConnectivityResult> results =
      await _connectivity.checkConnectivity();

      if (results.contains(ConnectivityResult.none)) {
        isConnected.value = false;
        return false;
      }

      // Actual internet verification
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));

      if (result.isNotEmpty &&
          result.first.rawAddress.isNotEmpty) {
        isConnected.value = true;
        return true;
      }

      isConnected.value = false;
      return false;
    } catch (e) {
      isConnected.value = false;
      return false;
    } finally {
      isChecking.value = false;
    }
  }


  Future<bool> hasInternet() async {
    return await checkInternet();
  }
}
