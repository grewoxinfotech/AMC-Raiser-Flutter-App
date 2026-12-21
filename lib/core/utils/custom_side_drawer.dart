import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dialog.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/ui/amc_contracts/view/amc_contracts_list.dart';
import 'package:raiser_amc/ui/authentication/controller/authentication_controller.dart';
import 'package:raiser_amc/ui/clients/view/client_screen.dart';
import 'package:raiser_amc/ui/company_profile/controller/profile_controller.dart';
import 'package:raiser_amc/ui/company_profile/view/personal_information.dart';
import 'package:raiser_amc/ui/complaints/view/complaints_list.dart';
import 'package:raiser_amc/ui/equipment/view/equipment_list.dart';
import 'package:raiser_amc/ui/home_screen/view/client_home_screen.dart';
import 'package:raiser_amc/ui/home_screen/view/company_home_screen.dart';
import 'package:raiser_amc/ui/home_screen/view/technician_home_screen.dart';
import 'package:raiser_amc/ui/invoices/view/invoice_list.dart';
import 'package:raiser_amc/ui/payment/view/payment_list.dart';
import 'package:raiser_amc/ui/quotations/view/quotations_list.dart';
import 'package:raiser_amc/ui/service_visits/view/service_visits_list.dart';
import 'package:raiser_amc/ui/settings/view/setting_screen.dart';
import 'package:raiser_amc/ui/subscriptions/view/subscriptions.dart';
import 'package:raiser_amc/ui/technicians/view/technicians_list.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

const String _kLegalUrl = 'https://raiser.in/';

const List<Map<String, dynamic>> _kAmcDrawerMenu = [
  {'id': 'dashboard', 'label': 'Dashboard', 'icon': Icons.grid_view_rounded},
  {'id': 'clients', 'label': 'Clients', 'icon': Icons.groups_outlined},
  {'id': 'equipment', 'label': 'Equipment', 'icon': Icons.view_in_ar_outlined},
  {
    'id': 'amc_contracts',
    'label': 'AMC Contracts',
    'icon': Icons.verified_user_outlined,
  },
  {
    'id': 'service_visits',
    'label': 'Service Visits',
    'icon': Icons.calendar_today_outlined,
  },
  {
    'id': 'complaints',
    'label': 'Complaints',
    'icon': Icons.access_time_rounded,
  },
  {
    'id': 'technicians',
    'label': 'Technicians',
    'icon': Icons.settings_outlined,
  },
  {
    'id': 'quotations',
    'label': 'Quotations',
    'icon': Icons.description_outlined,
  },
  {'id': 'invoices', 'label': 'Invoices', 'icon': Icons.description_outlined},
  {'id': 'payments', 'label': 'Payments', 'icon': Icons.payments_outlined},
  {
    'id': 'subscriptions',
    'label': 'Subscriptions',
    'icon': Icons.credit_card_rounded,
  },
  {'id': 'settings', 'label': 'Settings', 'icon': Icons.settings},
  {
    'id': 'privacy_policy',
    'label': 'Privacy Policy',
    'icon': Icons.privacy_tip_outlined,
  },
  {
    'id': 'terms_conditions',
    'label': 'Terms & Conditions',
    'icon': Icons.gavel_outlined,
  },
];

const List<Map<String, dynamic>> _kTechnicianDrawerMenu = [
  {'id': 'dashboard', 'label': 'Dashboard', 'icon': Icons.grid_view_rounded},
  {'id': 'equipment', 'label': 'Equipment', 'icon': Icons.view_in_ar_outlined},
  {
    'id': 'amc_contracts',
    'label': 'AMC Contracts',
    'icon': Icons.verified_user_outlined,
  },
  {
    'id': 'service_visits',
    'label': 'Service Visits',
    'icon': Icons.calendar_today_outlined,
  },
  {
    'id': 'complaints',
    'label': 'Complaints',
    'icon': Icons.error_outline_rounded,
  },
  {
    'id': 'profile',
    'label': 'My Profile',
    'icon': Icons.person_outline_rounded,
  },
  {
    'id': 'privacy_policy',
    'label': 'Privacy Policy',
    'icon': Icons.privacy_tip_outlined,
  },
  {
    'id': 'terms_conditions',
    'label': 'Terms & Conditions',
    'icon': Icons.gavel_outlined,
  },
];

const List<Map<String, dynamic>> _kClientDrawerMenu = [
  {'id': 'dashboard', 'label': 'Dashboard', 'icon': Icons.grid_view_rounded},
  {'id': 'equipment', 'label': 'Equipment', 'icon': Icons.view_in_ar_outlined},
  {
    'id': 'amc_contracts',
    'label': 'AMC Contracts',
    'icon': Icons.verified_user_outlined,
  },
  {
    'id': 'service_visits',
    'label': 'Service Visits',
    'icon': Icons.calendar_today_outlined,
  },
  {
    'id': 'complaints',
    'label': 'Complaints',
    'icon': Icons.error_outline_rounded,
  },
  {
    'id': 'quotations',
    'label': 'Quotations',
    'icon': Icons.request_quote_outlined,
  },
  {'id': 'invoices', 'label': 'Invoices', 'icon': Icons.description_outlined},
  {'id': 'payments', 'label': 'Payments', 'icon': Icons.payments_outlined},
  {
    'id': 'profile',
    'label': 'My Profile',
    'icon': Icons.person_outline_rounded,
  },
  {
    'id': 'privacy_policy',
    'label': 'Privacy Policy',
    'icon': Icons.privacy_tip_outlined,
  },
  {
    'id': 'terms_conditions',
    'label': 'Terms & Conditions',
    'icon': Icons.gavel_outlined,
  },
];

class CustomSideDrawer extends StatefulWidget {
  final String activeMenuId;

  const CustomSideDrawer({super.key, this.activeMenuId = 'dashboard'});

  static void open(BuildContext context) {
    Scaffold.of(context).openDrawer();
  }

  @override
  State<CustomSideDrawer> createState() => _CustomSideDrawerState();
}

class _CustomSideDrawerState extends State<CustomSideDrawer> {
  bool isLogout = false;
  bool _isTechnician = SaveDataLocal.isTechnicianCached;
  bool _isClient = SaveDataLocal.isClientCached;
  String _techName = '';
  String _techEmail = '';
  late final ProfileController profileController =
      Get.isRegistered<ProfileController>()
      ? Get.find<ProfileController>()
      : Get.put(ProfileController());

  @override
  void initState() {
    super.initState();
    _loadRoleAndUser();
  }

  Future<void> _loadRoleAndUser() async {
    final bool isTech = await SaveDataLocal.isTechnician();
    final bool isClient = await SaveDataLocal.isClient();
    final String name = (await SaveDataLocal.getUserName() ?? '').trim();
    final String email = (await SaveDataLocal.getEmail() ?? '').trim();
    if (mounted) {
      setState(() {
        _isTechnician = isTech;
        _isClient = isClient;
        _techName = name;
        _techEmail = email;
      });
    }
    if ((isTech || isClient) &&
        profileController.technicianProfile.value == null &&
        !profileController.isLoading.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        profileController.fetchTechnicianProfile(showLoader: false);
      });
    } else if (!isTech &&
        !isClient &&
        profileController.company.value == null &&
        !profileController.isLoading.value) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        profileController.fetchProfile(showLoader: false);
      });
    }
  }

  void _closeAndGo(VoidCallback action) {
    Get.back();
    Future.microtask(action);
  }

  void _onMenuTap(String id) {
    if (id == widget.activeMenuId) {
      Get.back();
      return;
    }

    switch (id) {
      case 'dashboard':
        _closeAndGo(
          () => Get.offAll(
            () => _isTechnician
                ? const TechnicianHomeScreen()
                : (_isClient
                      ? const ClientHomeScreen()
                      : CompanyHomeScreen()),
          ),
        );
        break;
      case 'subscriptions':
        _closeAndGo(() => Get.to(() => const Subscriptions()));
        Get.back();
        break;
      case 'clients':
        _closeAndGo(() => Get.to(() => ClientScreen()));
        Get.back();
        break;
      case 'technicians':
        _closeAndGo(() => Get.to(() => const TechniciansList()));
        Get.back();
        break;
      case 'equipment':
        _closeAndGo(() => Get.to(() => const EquipmentList()));
        Get.back();
        break;
      case 'amc_contracts':
        _closeAndGo(() => Get.to(() => AmcContractsList()));
        Get.back();
        break;
      case 'service_visits':
        _closeAndGo(() => Get.to(() => const ServiceVisitsList()));
        Get.back();
        break;
      case 'complaints':
        _closeAndGo(() => Get.to(() => const ComplaintsList()));
        Get.back();
        break;
      case 'invoices':
        _closeAndGo(() => Get.to(() => const InvoiceList()));
        Get.back();
        break;
      case 'quotations':
        _closeAndGo(() => Get.to(() => const QuotationsList()));
        Get.back();
        break;
      case 'payments':
        _closeAndGo(() => Get.to(() => const PaymentList()));
        Get.back();
        break;
      case 'settings':
        _closeAndGo(() => Get.to(() => const SettingScreen()));
        Get.back();
        break;
      case 'profile':
        _closeAndGo(() => Get.to(() => const PersonalInformation()));
        break;
      case 'privacy_policy':
        _closeAndGo(() => _openExternalUrl(_kLegalUrl, 'Privacy Policy'));
        break;
      case 'terms_conditions':
        _closeAndGo(
          () => _openExternalUrl(_kLegalUrl, 'Terms & Conditions'),
        );
        break;
    }
  }

  Future<void> _openExternalUrl(String url, String label) async {
    final Uri uri = Uri.parse(url);
    try {
      bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
      if (!launched) {
        AppSnackbar.show(
          title: 'Error',
          message: 'Could not open $label.',
          isSuccess: false,
        );
      }
    } catch (_) {
      try {
        final bool fallbackLaunched = await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
        );
        if (!fallbackLaunched) {
          AppSnackbar.show(
            title: 'Error',
            message: 'Could not open $label.',
            isSuccess: false,
          );
        }
      } catch (_) {
        AppSnackbar.show(
          title: 'Error',
          message: 'Could not open $label.',
          isSuccess: false,
        );
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 80.w,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(6.w),
          bottomRight: Radius.circular(6.w),
        ),
      ),
      backgroundColor: AppColors.white,
      child: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(4.5.w, 1.5.h, 4.5.w, 1.5.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF1D74F5), Color(0xFF3B82F6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(13),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.28),
                              offset: const Offset(0, 4),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.apartment_rounded,
                          color: AppColors.white,
                          size: 20.sp,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Raiser AMC',
                              style: TextStyle(
                                fontSize: 16.5.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 2.h),

                  Obx(() {
                    final t = profileController.technicianProfile.value;
                    final c = profileController.company.value;
                    final u = profileController.primaryUser.value;
                    final bool isSubUser = _isTechnician || _isClient;
                    final String companyName = isSubUser
                        ? ((t?.name ?? '').trim().isNotEmpty
                              ? t!.name!.trim()
                              : (_techName.isNotEmpty
                                    ? _techName
                                    : (_isClient ? 'Client' : 'Technician')))
                        : ((c?.name ?? '').trim().isNotEmpty
                              ? c!.name!.trim()
                              : 'Raiser AMC');
                    final String avatarInitial = companyName[0].toUpperCase();
                    final String rawRole = (u?.role ?? '').trim();
                    final String roleLabel = isSubUser
                        ? ((t?.role ?? '').trim().isNotEmpty
                              ? t!.role!.trim()
                              : (_isClient ? 'Client' : 'Technician'))
                        : (rawRole.toLowerCase() == 'companyadmin'
                              ? 'Admin'
                              : (rawRole.isNotEmpty ? rawRole : 'Admin'));
                    final String emailText = isSubUser
                        ? ((t?.email ?? '').trim().isNotEmpty
                              ? t!.email!.trim()
                              : _techEmail)
                        : (c?.email ?? u?.email ?? '').trim();
                    final sub = c?.activeSubscription;
                    final String planName =
                        (sub?.plan?.displayName ?? sub?.plan?.name ?? '')
                            .trim()
                            .isNotEmpty
                        ? (sub?.plan?.displayName ?? sub?.plan?.name ?? '')
                              .trim()
                        : 'No Active Plan';
                    final String planStatus = (sub?.status ?? 'Inactive')
                        .trim()
                        .toUpperCase();
                    final bool isPlanActive = planStatus == 'ACTIVE';

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: EdgeInsets.all(3.2.w),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF1D74F5),
                                      Color(0xFF2563EB),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  avatarInitial,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.white,
                                  ),
                                ),
                              ),
                              SizedBox(width: 3.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            companyName,
                                            style: TextStyle(
                                              fontSize: 15.sp,
                                              fontFamily: AppFonts.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        SizedBox(width: 1.5.w),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primarySurface,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            roleLabel,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontFamily: AppFonts.bold,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 3),
                                    Text(
                                      emailText.isNotEmpty ? emailText : '—',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: AppFonts.regular,
                                        color: AppColors.textPrimary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        if (!_isTechnician && !_isClient) ...[
                          SizedBox(height: 1.4.h),

                          // Plan ACTIVE Banner
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 3.5.w,
                            vertical: 1.h,
                          ),
                          decoration: BoxDecoration(
                            color: isPlanActive
                                ? AppColors.successSurface
                                : AppColors.dangerSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  (isPlanActive
                                          ? AppColors.success
                                          : AppColors.danger)
                                      .withOpacity(0.20),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: isPlanActive
                                      ? AppColors.success
                                      : AppColors.danger,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Expanded(
                                child: Text(
                                  planName,
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    fontFamily: AppFonts.semiBold,
                                    color: isPlanActive
                                        ? AppColors.success
                                        : AppColors.danger,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      (isPlanActive
                                              ? AppColors.success
                                              : AppColors.danger)
                                          .withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  planStatus,
                                  style: TextStyle(
                                    fontSize: 10.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: isPlanActive
                                        ? AppColors.success
                                        : AppColors.danger,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        ],
                      ],
                    );
                  }),
                ],
              ),
            ),
          ),

          Divider(height: 1, color: AppColors.divider),

          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 3.5.w),
              itemCount: _isTechnician
                  ? _kTechnicianDrawerMenu.length
                  : (_isClient
                        ? _kClientDrawerMenu.length
                        : _kAmcDrawerMenu.length),
              itemBuilder: (context, i) {
                final item = (_isTechnician
                    ? _kTechnicianDrawerMenu
                    : (_isClient
                          ? _kClientDrawerMenu
                          : _kAmcDrawerMenu))[i];
                final String id = item['id'] as String;
                final bool isSelected = widget.activeMenuId == id;

                return Padding(
                  padding: EdgeInsets.only(bottom: 0.5.h),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => _onMenuTap(id),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 3.5.w,
                          vertical: 1.4.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.08),
                                    offset: const Offset(0, 4),
                                    blurRadius: 10,
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item['icon'] as IconData,
                              color: isSelected
                                  ? AppColors.white
                                  : AppColors.iconMuted,
                              size: 2.5.h,
                            ),
                            SizedBox(width: 3.5.w),
                            Expanded(
                              child: Text(
                                item['label'] as String,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontFamily: isSelected
                                      ? AppFonts.bold
                                      : AppFonts.medium,
                                  color: isSelected
                                      ? AppColors.white
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            if (isSelected)
                              Container(
                                width: 4.5,
                                height: 18,
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Divider(height: 1, color: AppColors.divider),

          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(5.w, 1.h, 5.w, 1.5.h),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    showCustomDialog(
                      title: 'Logout',
                      message: 'Are you sure you want to logout?',
                      yesButtonText: 'Logout',
                      noButtonText: 'Cancel',
                      isSuccess: false,
                      customIcon: Icons.logout_rounded,
                      onYes: () {
                        Scaffold.maybeOf(context)?.closeDrawer();
                        final authController =
                            Get.isRegistered<AuthenticationController>()
                            ? Get.find<AuthenticationController>()
                            : Get.put(AuthenticationController());
                        authController.logout();
                      },
                    );
                  },

                  borderRadius: BorderRadius.circular(2.w),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: 1.h,
                      horizontal: 2.w,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.logout_rounded,
                          color: AppColors.danger,
                          size: 2.4.h,
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          'Logout',
                          style: TextStyle(
                            fontSize: 14.5.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
