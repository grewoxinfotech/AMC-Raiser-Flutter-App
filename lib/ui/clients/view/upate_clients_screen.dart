import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/app_validators.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/clients/controller/client_controller.dart';
import 'package:sizer/sizer.dart';

class UpdateClientsScreen extends StatefulWidget {
  final String? clientUuid;

  const UpdateClientsScreen({super.key, this.clientUuid});

  @override
  State<UpdateClientsScreen> createState() => _UpdateClientsScreenState();
}

class _UpdateClientsScreenState extends State<UpdateClientsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController companyNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController altPhoneController = TextEditingController();
  final TextEditingController gstController = TextEditingController();

  final TextEditingController streetAddressController = TextEditingController();
  final TextEditingController landmarkController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController countryController = TextEditingController(
    text: 'India',
  );
  final TextEditingController mapLinkController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  final TextEditingController portalPasswordController =
      TextEditingController();
  bool obscurePortalPassword = true;
  int portalPasswordStrength = 2;
  int currentStep = 1;
  String _clientRole = 'Client';
  String _clientStatus = 'Active';
  final List<String> _statusOptions = ['Active', 'Inactive', 'Blocked'];
  late final ClientController _clientController;

  @override
  void initState() {
    super.initState();
    _clientController = Get.isRegistered<ClientController>()
        ? Get.find<ClientController>()
        : Get.put(ClientController());

    if (widget.clientUuid != null && widget.clientUuid!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadClientDetails();
      });
    }
  }

  Future<void> _loadClientDetails() async {
    final result = await _clientController.getClientDetails(
      uuid: widget.clientUuid!,
    );
    final data = result?.data;
    if (!mounted || data == null) return;

    setState(() {
      fullNameController.text = data.name ?? '';
      companyNameController.text = data.businessName ?? '';
      emailController.text = data.email ?? '';
      phoneController.text = data.phone ?? '';
      altPhoneController.text = data.alternatePhone ?? '';
      gstController.text = data.gstNumber ?? '';
      streetAddressController.text = data.street ?? '';
      landmarkController.text = data.landmark ?? '';
      pincodeController.text = data.postalCode ?? '';
      cityController.text = data.city ?? '';
      stateController.text = data.state ?? '';
      countryController.text =
          (data.country != null && data.country!.isNotEmpty)
          ? data.country!
          : 'India';
      mapLinkController.text = data.mapUrl?.toString() ?? '';
      notesController.text = data.notes ?? '';
      if (data.role != null && data.role!.isNotEmpty) {
        _clientRole = data.role!;
      }
      if (data.status != null && data.status!.isNotEmpty) {
        _clientStatus = data.status!;
      }
    });
  }

  @override
  void dispose() {
    fullNameController.dispose();
    companyNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    altPhoneController.dispose();
    gstController.dispose();
    streetAddressController.dispose();
    landmarkController.dispose();
    pincodeController.dispose();
    cityController.dispose();
    stateController.dispose();
    countryController.dispose();
    mapLinkController.dispose();
    notesController.dispose();
    portalPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'clients'),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),
              CustomAppBar(
                title: 'Update Client',
                isBack: true,
                isRightMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ).paddingSymmetric(horizontal: 4.w),
              SizedBox(height: 2.h),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  child: Column(
                    children: [
                      if (currentStep == 1) ...[
                        Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(4.w),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: AppColors.white.withOpacity(0.9),
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.white.withOpacity(1),
                                      offset: const Offset(-5, -5),
                                      blurRadius: 12,
                                      spreadRadius: 1,
                                    ),
                                    BoxShadow(
                                      color: AppColors.black.withOpacity(0.12),
                                      offset: const Offset(0, 10),
                                      blurRadius: 24,
                                      spreadRadius: 1,
                                    ),
                                    BoxShadow(
                                      color: AppColors.black.withOpacity(0.06),
                                      offset: const Offset(4, 6),
                                      blurRadius: 14,
                                      spreadRadius: 0,
                                    ),
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.07),
                                      offset: const Offset(0, 4),
                                      blurRadius: 16,
                                      spreadRadius: -2,
                                    ),
                                    BoxShadow(
                                      color: AppColors.black.withOpacity(0.025),
                                      offset: const Offset(0, 2),
                                      blurRadius: 5,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 38,
                                          height: 38,
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.person_outline_rounded,
                                            color: AppColors.white,
                                            size: 19.sp,
                                          ),
                                        ),
                                        SizedBox(width: 3.w),
                                        Text(
                                          'Basic Information',
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 1.6.h),
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: AppColors.borderLight,
                                    ),
                                    SizedBox(height: 1.8.h),
                                    CustomTextField(
                                      hintText: 'John Doe',
                                      controller: fullNameController,
                                      inputType: TextInputType.text,
                                      prefixIcon: Icons.person,
                                      label: 'Full Name',
                                      validator: AppValidators.validateName,
                                    ),
                                    SizedBox(height: 1.8.h),
                                    CustomTextField(
                                      label: 'Business / Company Name',
                                      hintText:
                                          'e.g. Patel Traders, Sunshine Hospital',
                                      prefixIcon: Icons.apartment_rounded,
                                      controller: companyNameController,
                                    ),
                                    SizedBox(height: 1.8.h),
                                    CustomTextField(
                                      hintText: 'john@example.com',
                                      prefixIcon: Icons.mail_outline_rounded,
                                      inputType: TextInputType.emailAddress,
                                      controller: emailController,
                                      label: 'Email Address',
                                      validator: AppValidators.validateEmail,
                                    ),
                                    SizedBox(height: 1.8.h),
                                    CustomTextField(
                                      hintText: 'Enter your phone number',
                                      prefixIcon: Icons.phone,
                                      inputType: TextInputType.phone,
                                      controller: phoneController,
                                      label: 'Phone Number',
                                      validator: AppValidators.validatePhoneNumber,
                                    ),
                                    SizedBox(height: 1.8.h),
                                    CustomTextField(
                                      label: 'Alternate Phone / WhatsApp',
                                      hintText: '9876543211 (Optional)',
                                      prefixIcon: Icons.chat_bubble_outline_rounded,
                                      inputType: TextInputType.phone,
                                      controller: altPhoneController,
                                    ),
                                    SizedBox(height: 1.8.h),
                                    CustomTextField(
                                      label: 'GST Number (GSTIN)',
                                      hintText: '24AAAAA0000A1Z5 (Optional)',
                                      prefixIcon: Icons.credit_card_outlined,
                                      controller: gstController,
                                    ),
                                    SizedBox(height: 1.8.h),
                                    CustomDropdown<String>(
                                      label: 'Account Status',
                                      hintText: 'Select Account Status',
                                      prefixIcon: Icons.shield_outlined,
                                      value: _clientStatus,
                                      items: _statusOptions,
                                      itemLabel: (item) => item,
                                      isSearch: false,
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() {
                                            _clientStatus = value;
                                          });
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(4.w),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: AppColors.white,
                                    width: 1.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.white,
                                      offset: const Offset(-6, -6),
                                      blurRadius: 14,
                                      spreadRadius: 1,
                                    ),
                                    BoxShadow(
                                      color: AppColors.black.withOpacity(0.14),
                                      offset: const Offset(0, 12),
                                      blurRadius: 26,
                                      spreadRadius: 1,
                                    ),
                                    BoxShadow(
                                      color: AppColors.black.withOpacity(0.07),
                                      offset: const Offset(5, 7),
                                      blurRadius: 16,
                                      spreadRadius: 0,
                                    ),
                                    BoxShadow(
                                      color: AppColors.primary.withOpacity(0.10),
                                      offset: const Offset(0, 5),
                                      blurRadius: 20,
                                      spreadRadius: -2,
                                    ),
                                    BoxShadow(
                                      color: AppColors.black.withOpacity(0.04),
                                      offset: const Offset(0, 2),
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 38,
                                          height: 38,
                                          decoration: BoxDecoration(
                                            color: AppColors.primary,
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.lock_outline_rounded,
                                            color: AppColors.white,
                                            size: 19.sp,
                                          ),
                                        ),
                                        SizedBox(width: 3.w),
                                        Text(
                                          'Security',
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 1.6.h),
                                    Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: AppColors.borderLight,
                                    ),
                                    SizedBox(height: 1.6.h),
                                    CustomTextField(
                                      label: 'Password for Client Portal',
                                      hintText: 'Enter password',
                                      prefixIcon: Icons.lock_outline_rounded,
                                      controller: portalPasswordController,
                                      isPassword: true,
                                      onChanged: (val) {
                                        setState(() {
                                          if (val.isEmpty) {
                                            portalPasswordStrength = 0;
                                          } else if (val.length < 6) {
                                            portalPasswordStrength = 1;
                                          } else if (val.length < 8) {
                                            portalPasswordStrength = 2;
                                          } else {
                                            portalPasswordStrength = 3;
                                          }
                                        });
                                      },
                                    ),
                                    SizedBox(height: 1.2.h),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Minimum 8 characters',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontFamily: AppFonts.regular,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        Row(
                                          children: List.generate(3, (index) {
                                            final bool isActive =
                                                index < portalPasswordStrength;
                                            return Container(
                                              width: 18,
                                              height: 4,
                                              margin: EdgeInsets.only(
                                                left: index > 0 ? 5 : 0,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isActive
                                                    ? AppColors.success
                                                    : AppColors.divider,
                                                borderRadius: BorderRadius.circular(
                                                  10,
                                                ),
                                              ),
                                            );
                                          }),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (currentStep == 2) ...[
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: AppColors.white.withOpacity(0.95),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.white.withOpacity(0.95),
                                offset: const Offset(-4, -4),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                              BoxShadow(
                                color: AppColors.black.withOpacity(0.08),
                                offset: const Offset(0, 8),
                                blurRadius: 20,
                                spreadRadius: 1,
                              ),
                              BoxShadow(
                                color: AppColors.black.withOpacity(0.03),
                                offset: const Offset(0, 2),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.location_on_outlined,
                                      color: AppColors.white,
                                      size: 19.sp,
                                    ),
                                  ),
                                  SizedBox(width: 3.w),
                                  Expanded(
                                    child: Text(
                                      'Address & Location',
                                      style: TextStyle(
                                        fontSize: 15.5.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceSecondary,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Optional',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: AppFonts.semiBold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 1.6.h),
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.borderLight,
                              ),
                              SizedBox(height: 1.8.h),
                              CustomTextField(
                                label: 'Street Address',
                                hintText: 'Shop / Flat No, Building, Street',
                                controller: streetAddressController,
                                prefixIcon: Icons.home_outlined,
                              ),
                              SizedBox(height: 1.8.h),
                              CustomTextField(
                                label: 'Landmark / Area',
                                hintText: 'Near XYZ Circle, Opp. Bank',
                                prefixIcon: Icons.location_on_outlined,
                                controller: landmarkController,
                              ),
                              SizedBox(height: 1.8.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      label: 'Pincode',
                                      hintText: '400001',
                                      inputType: TextInputType.number,
                                      controller: pincodeController,
                                      prefixIcon: Icons.pin_drop_outlined,
                                    ),
                                  ),
                                  SizedBox(width: 3.w),
                                  Expanded(
                                    child: CustomTextField(
                                      label: 'City',
                                      hintText: 'Mumbai',
                                      controller: cityController,
                                      prefixIcon: Icons.location_on_outlined,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 1.8.h),
                              Row(
                                children: [
                                  Expanded(
                                    child: CustomTextField(
                                      label: 'State',
                                      hintText: 'Maharashtra',
                                      controller: stateController,
                                      prefixIcon: Icons.map_outlined,
                                    ),
                                  ),
                                  SizedBox(width: 3.w),
                                  Expanded(
                                    child: CustomTextField(
                                      label: 'Country',
                                      hintText: 'India',
                                      controller: countryController,
                                      prefixIcon: Icons.public_outlined,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 1.8.h),
                              CustomTextField(
                                hintText: 'https://maps.google.com/?q=...',
                                prefixIcon: Icons.language_rounded,
                                inputType: TextInputType.url,
                                controller: mapLinkController,
                                label: 'Google Map Link',
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: AppColors.white.withOpacity(0.95),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.white.withOpacity(0.95),
                                offset: const Offset(-4, -4),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                              BoxShadow(
                                color: AppColors.black.withOpacity(0.08),
                                offset: const Offset(0, 8),
                                blurRadius: 20,
                                spreadRadius: 1,
                              ),
                              BoxShadow(
                                color: AppColors.black.withOpacity(0.03),
                                offset: const Offset(0, 2),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.description_outlined,
                                      color: AppColors.white,
                                      size: 19.sp,
                                    ),
                                  ),
                                  SizedBox(width: 3.w),
                                  Expanded(
                                    child: Text(
                                      'Notes & Special Instructions',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceSecondary,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Optional',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: AppFonts.semiBold,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 1.6.h),
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.borderLight,
                              ),
                              SizedBox(height: 1.8.h),
                              CustomTextField(
                                label:
                                    'Notes & Special Instructions (Optional)',
                                hintText:
                                    'e.g. Visiting hours (10 AM to 6 PM), gate pass required, keys with reception/security...',
                                controller: notesController,
                                prefixIcon: Icons.note_add,
                                minLines: 3,
                                maxLines: 5,
                              ),
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: 3.h),
                      Row(
                        children: [
                          if (currentStep == 2) ...[
                            Expanded(
                              child: CustomButton(
                                text: "Previous",
                                isOutlined: true,
                                height: 6.h,
                                fontSize: 15.sp,
                                onPressed: () {
                                  setState(() {
                                    currentStep = 1;
                                  });
                                },
                              ),
                            ),
                            SizedBox(width: 3.w),
                          ],
                          Expanded(
                            child: CustomButton(
                              text: currentStep == 1 ? 'Next' : 'Update Client',
                              height: 6.h,
                              fontSize: 15.sp,
                              icon: currentStep == 1
                                  ? Icons.arrow_forward_rounded
                                  : Icons.check_circle_outline_rounded,
                              onPressed: () {
                                if (currentStep == 1) {
                                  if (!_formKey.currentState!.validate()) {
                                    return;
                                  }
                                  setState(() {
                                    currentStep = 2;
                                  });
                                } else {
                                  _clientController.updateClient(
                                    uuid: widget.clientUuid ?? '',
                                    name: fullNameController.text,
                                    email: emailController.text,
                                    phone: phoneController.text,
                                    alternatePhone: altPhoneController.text,
                                    businessName: companyNameController.text,
                                    gstNumber: gstController.text,
                                    street: streetAddressController.text,
                                    landmark: landmarkController.text,
                                    city: cityController.text,
                                    state: stateController.text,
                                    postalCode: pincodeController.text,
                                    country: countryController.text,
                                    mapUrl: mapLinkController.text,
                                    notes: notesController.text,
                                    password: portalPasswordController.text,
                                    role: _clientRole,
                                    status: _clientStatus,
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 3.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
