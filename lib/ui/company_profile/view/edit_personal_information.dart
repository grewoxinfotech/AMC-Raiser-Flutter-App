import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/company_profile/controller/profile_controller.dart';
import 'package:sizer/sizer.dart';

class EditPersonalInformation extends StatefulWidget {
  const EditPersonalInformation({super.key});

  @override
  State<EditPersonalInformation> createState() =>
      _EditPersonalInformationState();
}

class _EditPersonalInformationState extends State<EditPersonalInformation> {
  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
      ? Get.find<ProfileController>()
      : Get.put(ProfileController());

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController streeAddressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController countryController = TextEditingController();

  Worker? _profileWorker;

  void _populateFields() {
    final t = profileController.technicianProfile.value;
    final u = profileController.primaryUser.value;
    final c = profileController.company.value;
    nameController.text = t?.name ?? u?.name ?? c?.name ?? '';
    emailController.text = t?.email ?? u?.email ?? c?.email ?? '';
    phoneController.text = t?.phone ?? c?.phone ?? '';
    streeAddressController.text = t?.street ?? c?.street ?? '';
    cityController.text = t?.city ?? c?.city ?? '';
    stateController.text = t?.state ?? c?.state ?? '';
    postalCodeController.text = t?.postalCode ?? c?.postalCode ?? '';
    countryController.text = t?.country ?? c?.country ?? '';
  }

  @override
  void initState() {
    super.initState();
    _populateFields();
    _profileWorker = ever(profileController.company, (_) {
      if (!mounted) return;
      _populateFields();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final isSubUser =
          await SaveDataLocal.isTechnician() || await SaveDataLocal.isClient();
      if (isSubUser) {
        if (profileController.technicianProfile.value == null &&
            !profileController.isLoading.value) {
          profileController.fetchTechnicianProfile();
        }
      } else {
        if (profileController.company.value == null &&
            !profileController.isLoading.value) {
          profileController.fetchProfile();
        }
      }
    });
  }

  @override
  void dispose() {
    _profileWorker?.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    streeAddressController.dispose();
    cityController.dispose();
    stateController.dispose();
    postalCodeController.dispose();
    countryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),
              CustomAppBar(
                title: 'Edit Personal Information',
                isBack: true,
                isRightMenu: true,
              ),
              SizedBox(height: 2.h),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      CustomTextField(
                        label: 'Name',
                        hintText: 'Enter your name',
                        prefixIcon: Icons.person,
                        controller: nameController,
                      ),
                      SizedBox(height: 2.h),
                      CustomTextField(
                        label: 'Email',
                        hintText: 'Enter your email',
                        prefixIcon: Icons.email,
                        controller: emailController,
                      ),
                      SizedBox(height: 2.h),
                      CustomTextField(
                        label: 'Phone',
                        hintText: 'Enter your phone number',
                        prefixIcon: Icons.phone,
                        controller: phoneController,
                      ),
                      SizedBox(height: 2.h),
                      CustomTextField(
                        label: 'Street Address',
                        hintText: 'Enter your street address',
                        prefixIcon: Icons.home,
                        controller: streeAddressController,
                      ),
                      SizedBox(height: 2.h),

                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              label: 'City',
                              hintText: 'Enter your city',
                              prefixIcon: Icons.location_city,
                              controller: cityController,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: CustomTextField(
                              label: 'State',
                              hintText: 'Enter your state',
                              prefixIcon: Icons.map,
                              controller: stateController,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              label: 'Postal Code',
                              hintText: 'Enter your postal code',
                              prefixIcon: Icons.local_post_office,
                              controller: postalCodeController,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: CustomTextField(
                              label: 'Country',
                              hintText: 'Enter your country',
                              prefixIcon: Icons.public,
                              controller: countryController,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 3.h),

                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              text: "Cancel",
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              isOutlined: true,
                              height: 6.h,
                              backgroundColor: AppColors.textMuted,
                              textColor: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: CustomButton(
                              text: "Save",
                              onPressed: () async {
                                final ok = await profileController
                                    .updatePersonalProfile(
                                      name: nameController.text,
                                      email: emailController.text,
                                      phone: phoneController.text,
                                      street: streeAddressController.text,
                                      city: cityController.text,
                                      state: stateController.text,
                                      postalCode: postalCodeController.text,
                                      country: countryController.text,
                                    );
                                if (ok && mounted) {
                                  Navigator.of(context).pop();
                                }
                              },
                              height: 6.h,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ).paddingSymmetric(horizontal: 4.w),
        ],
      ),
    );
  }
}
