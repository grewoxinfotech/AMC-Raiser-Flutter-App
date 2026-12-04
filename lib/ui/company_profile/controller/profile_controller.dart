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
import 'package:raiser_amc/ui/company_profile/modal/password_change_modal.dart';
import 'package:raiser_amc/ui/company_profile/modal/profile_modal.dart';
import 'package:raiser_amc/ui/company_profile/modal/update_company_profiles_modal.dart'
    as update_company_modal;
import 'package:raiser_amc/ui/company_profile/modal/update_profiles_modal.dart'
    as update_profile_modal;

class ProfileController extends GetxController {
  final GetConnect _api = GetConnect();

  final RxBool isLoading = false.obs;
  final RxBool isUpdatingProfile = false.obs;
  final RxBool isUpdatingCompany = false.obs;
  final RxBool isChangingPassword = false.obs;
  final Rxn<Company> company = Rxn<Company>();
  final Rxn<Users> primaryUser = Rxn<Users>();
  final RxString errorMessage = ''.obs;

  String _computeInitials(String? name) {
    final trimmed = (name ?? '').trim();
    if (trimmed.isEmpty) return 'CO';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String get companyInitials => _computeInitials(company.value?.name);

  String get userInitials =>
      _computeInitials(primaryUser.value?.name ?? company.value?.name);

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      fetchProfile();
    });
  }

  Future<void> fetchProfile() async {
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
          onTap: () => fetchProfile(),
        );
      }
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';
      CustomLoader.show(icon: Icons.business_outlined);

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        errorMessage.value = 'Authentication token not found.';
        AppSnackbar.show(
          title: 'Session Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return;
      }

      final response = await _api.get(
        ApiEndpoint.profile,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('PROFILE URL: ${ApiEndpoint.profile}');
      log('PROFILE STATUS: ${response.statusCode}');
      log('PROFILE RESPONSE: ${response.body}');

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
      final result = ProfilesModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;
      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        profilesModal = result;
        final comp = result.data?.company;
        company.value = comp;
        final usersList = comp?.users ?? [];
        Users? adminUser;
        for (final u in usersList) {
          if ((u.role ?? '').trim().toLowerCase() == 'companyadmin') {
            adminUser = u;
            break;
          }
        }
        primaryUser.value =
            adminUser ?? (usersList.isNotEmpty ? usersList.first : null);
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch profile details.';
        AppSnackbar.show(
          title: 'Profile Error',
          message: errorMessage.value,
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('PROFILE ERROR: $e');
      log('PROFILE STACKTRACE: $stackTrace');
      CustomLoader.hide();
      errorMessage.value = 'Something went wrong while loading profile.';
      AppSnackbar.show(
        title: 'Error',
        message: errorMessage.value,
        isSuccess: false,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> updatePersonalProfile({
    required String name,
    required String email,
    required String phone,
    required String street,
    required String city,
    required String state,
    required String postalCode,
    required String country,
  }) async {
    if (isUpdatingProfile.value) return false;

    if (name.trim().isEmpty || email.trim().isEmpty) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'Name and Email are required.',
        isSuccess: false,
      );
      return false;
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
          onTap: () => updatePersonalProfile(
            name: name,
            email: email,
            phone: phone,
            street: street,
            city: city,
            state: state,
            postalCode: postalCode,
            country: country,
          ),
        );
      }
      return false;
    }

    try {
      isUpdatingProfile.value = true;
      CustomLoader.show(icon: Icons.person_outline);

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

      final Map<String, dynamic> body = {
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'street': street.trim(),
        'city': city.trim(),
        'state': state.trim(),
        'postalCode': postalCode.trim(),
        'country': country.trim(),
      };

      final response = await _api.put(
        ApiEndpoint.updateProfile,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('UPDATE PROFILE URL: ${ApiEndpoint.updateProfile}');
      log('UPDATE PROFILE BODY: $body');
      log('UPDATE PROFILE STATUS: ${response.statusCode}');
      log('UPDATE PROFILE RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Error',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );
      final result = update_profile_modal.UpdateProfilesModal.fromJson(
        responseData,
      );

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;
      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        updateProfilesModal = result;
        final updated = result.data;

        if (primaryUser.value != null) {
          primaryUser.value!.name = updated?.name ?? name.trim();
          primaryUser.value!.email = updated?.email ?? email.trim();
          if (updated?.role != null) {
            primaryUser.value!.role = updated!.role;
          }
          primaryUser.refresh();
        } else {
          primaryUser.value = Users(
            name: updated?.name ?? name.trim(),
            email: updated?.email ?? email.trim(),
            role: updated?.role,
            status: updated?.status,
          );
        }

        if (company.value != null) {
          company.value!.phone = updated?.phone ?? phone.trim();
          company.value!.street = updated?.street ?? street.trim();
          company.value!.city = updated?.city ?? city.trim();
          company.value!.state = updated?.state ?? state.trim();
          company.value!.postalCode = updated?.postalCode ?? postalCode.trim();
          company.value!.country = updated?.country ?? country.trim();
          company.refresh();
        }

        AppSnackbar.show(
          title: 'Success',
          message: result.message ?? 'Profile updated successfully.',
          isSuccess: true,
        );
        return true;
      } else {
        AppSnackbar.show(
          title: 'Update Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update profile.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('UPDATE PROFILE ERROR: $e');
      log('UPDATE PROFILE STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong while updating profile.',
        isSuccess: false,
      );
      return false;
    } finally {
      isUpdatingProfile.value = false;
    }
  }

  Future<bool> updateCompanyDetails({
    required String name,
    required String email,
    required String phone,
    required String gstin,
    required String website,
    required String street,
    required String city,
    required String state,
    required String postalCode,
    required String country,
  }) async {
    if (isUpdatingCompany.value) return false;

    if (name.trim().isEmpty || email.trim().isEmpty) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'Company name and email are required.',
        isSuccess: false,
      );
      return false;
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
          onTap: () => updateCompanyDetails(
            name: name,
            email: email,
            phone: phone,
            gstin: gstin,
            website: website,
            street: street,
            city: city,
            state: state,
            postalCode: postalCode,
            country: country,
          ),
        );
      }
      return false;
    }

    try {
      isUpdatingCompany.value = true;
      CustomLoader.show(icon: Icons.apartment_rounded);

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

      final Map<String, dynamic> body = {
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'gstin': gstin.trim(),
        'website': website.trim(),
        'street': street.trim(),
        'city': city.trim(),
        'state': state.trim(),
        'postalCode': postalCode.trim(),
        'country': country.trim(),
      };

      final response = await _api.put(
        ApiEndpoint.updateCompanyProfile,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('UPDATE COMPANY URL: ${ApiEndpoint.updateCompanyProfile}');
      log('UPDATE COMPANY BODY: $body');
      log('UPDATE COMPANY STATUS: ${response.statusCode}');
      log('UPDATE COMPANY RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Error',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );
      final result = update_company_modal.UpdateCompanyProfilesModal.fromJson(
        responseData,
      );

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;
      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        updateCompanyProfilesModal = result;
        final updatedComp = result.data?.company;

        if (company.value != null) {
          company.value!.name = updatedComp?.name ?? name.trim();
          company.value!.email = updatedComp?.email ?? email.trim();
          company.value!.phone = updatedComp?.phone ?? phone.trim();
          company.value!.gstin = updatedComp?.gstin ?? gstin.trim();
          company.value!.website = updatedComp?.website ?? website.trim();
          company.value!.street = updatedComp?.street ?? street.trim();
          company.value!.city = updatedComp?.city ?? city.trim();
          company.value!.state = updatedComp?.state ?? state.trim();
          company.value!.postalCode =
              updatedComp?.postalCode ?? postalCode.trim();
          company.value!.country = updatedComp?.country ?? country.trim();
          company.refresh();
        } else {
          company.value = Company(
            id: updatedComp?.id,
            name: updatedComp?.name ?? name.trim(),
            email: updatedComp?.email ?? email.trim(),
            phone: updatedComp?.phone ?? phone.trim(),
            gstin: updatedComp?.gstin ?? gstin.trim(),
            website: updatedComp?.website ?? website.trim(),
            street: updatedComp?.street ?? street.trim(),
            city: updatedComp?.city ?? city.trim(),
            state: updatedComp?.state ?? state.trim(),
            postalCode: updatedComp?.postalCode ?? postalCode.trim(),
            country: updatedComp?.country ?? country.trim(),
            currency: updatedComp?.currency,
            currencySymbol: updatedComp?.currencySymbol,
            status: updatedComp?.status,
          );
        }

        final updatedUser = result.data?.user;
        if (updatedUser != null) {
          if (primaryUser.value != null) {
            primaryUser.value!.name = updatedUser.name;
            primaryUser.value!.email = updatedUser.email;
            primaryUser.value!.role = updatedUser.role;
            primaryUser.value!.status = updatedUser.status;
            primaryUser.refresh();
          } else {
            primaryUser.value = Users(
              name: updatedUser.name,
              email: updatedUser.email,
              role: updatedUser.role,
              status: updatedUser.status,
            );
          }
        }

        AppSnackbar.show(
          title: 'Success',
          message:
              result.message ?? 'Company settings updated successfully.',
          isSuccess: true,
        );
        return true;
      } else {
        AppSnackbar.show(
          title: 'Update Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update company details.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('UPDATE COMPANY ERROR: $e');
      log('UPDATE COMPANY STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong while updating company details.',
        isSuccess: false,
      );
      return false;
    } finally {
      isUpdatingCompany.value = false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (isChangingPassword.value) return false;

    if (currentPassword.trim().isEmpty) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'Please enter your current password.',
        isSuccess: false,
      );
      return false;
    }
    if (newPassword.trim().isEmpty) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'Please enter a new password.',
        isSuccess: false,
      );
      return false;
    }
    if (newPassword.trim() != confirmPassword.trim()) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'New password and confirm password do not match.',
        isSuccess: false,
      );
      return false;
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
          onTap: () => changePassword(
            currentPassword: currentPassword,
            newPassword: newPassword,
            confirmPassword: confirmPassword,
          ),
        );
      }
      return false;
    }

    try {
      isChangingPassword.value = true;
      CustomLoader.show(icon: Icons.lock_outline_rounded);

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

      final Map<String, dynamic> body = {
        'currentPassword': currentPassword.trim(),
        'newPassword': newPassword.trim(),
      };

      final response = await _api.post(
        ApiEndpoint.passwordChange,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CHANGE PASSWORD URL: ${ApiEndpoint.passwordChange}');
      log('CHANGE PASSWORD STATUS: ${response.statusCode}');
      log('CHANGE PASSWORD RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Error',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );
      final result = PasswordChangeModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;
      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        passwordChangeModal = result;
        AppSnackbar.show(
          title: 'Success',
          message: result.message ?? 'Password changed successfully.',
          isSuccess: true,
        );
        return true;
      } else {
        AppSnackbar.show(
          title: 'Password Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to change password.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('CHANGE PASSWORD ERROR: $e');
      log('CHANGE PASSWORD STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong while changing password.',
        isSuccess: false,
      );
      return false;
    } finally {
      isChangingPassword.value = false;
    }
  }
}
