import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/currency_formatter.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dialog.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/core/utils/map_launcher.dart';
import 'package:raiser_amc/ui/equipment/controller/equipment_controller.dart';
import 'package:raiser_amc/ui/equipment/view/create_update_equipmnet.dart';
import 'package:raiser_amc/ui/equipment/view/create_update_service.dart';
import 'package:raiser_amc/ui/equipment/view/create_update_spare_part.dart';
import 'package:raiser_amc/ui/equipment/view/euipment_details.dart';
import 'package:raiser_amc/ui/equipment/widgets/equipment_card_widget.dart';
import 'package:raiser_amc/ui/equipment/widgets/equipment_type_bottom_sheet.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class EquipmentList extends StatefulWidget {
  const EquipmentList({super.key});

  @override
  State<EquipmentList> createState() => _EquipmentListState();
}

class _EquipmentListState extends State<EquipmentList> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final EquipmentController equipmentController =
  Get.isRegistered<EquipmentController>()
      ? Get.find<EquipmentController>()
      : Get.put(EquipmentController());

  bool _isTechnician = SaveDataLocal.isTechnicianCached;
  bool _isClient = SaveDataLocal.isClientCached;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    SaveDataLocal.isTechnician().then((val) {
      if (mounted && val != _isTechnician) {
        setState(() => _isTechnician = val);
      }
    });
    SaveDataLocal.isClient().then((val) {
      if (mounted && val != _isClient) {
        setState(() => _isClient = val);
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      equipmentController.loadMore();
    }
  }

  String _formatDate(String? raw) {
    if (raw == null || raw
        .trim()
        .isEmpty) return '-';
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw;
    final local = parsed.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = (local.year % 100).toString().padLeft(2, '0');
    return '$day/$month/$year';
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'equipment'),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: const CustomBottomBar(
        selected: 2,
      ),
      floatingActionButton: (_isTechnician || _isClient)
          ? null
          : CustomButton(
        text: 'Add Equipment',
        icon: Icons.add_rounded,
        iconAtStart: true,
        width: 45.w,
        height: 5.6.h,
        fontSize: 14.5.sp,
        onPressed: () {
          EquipmentTypeBottomSheet.show(
            context: context,
            onEquipmentTap: () {
              Get.to(() => CreateUpdateEquipmnet());
            },
            onSparePartTap: () {
              Get.to(() => CreateUpdateSparePart());
            },
            onServiceTap: () {
              Get.to(() => CreateUpdateService(isEdit: false));
            },
          );
        },
      ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Stack(
          children: [
            Column(
              children: [
                SizedBox(height: 6.h),
                CustomAppBar(
                  title: 'Equipment',
                  isMenu: true,
                  onMenuTap: () {
                    _scaffoldKey.currentState?.openDrawer();
                  },
                ).paddingSymmetric(horizontal: 4.w),
                SizedBox(height: 2.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Search TextField
                    Expanded(
                      child: CustomTextField(
                        label: "",
                        hintText: "Search Equipment....",
                        prefixIcon: Icons.search,
                        controller: searchController,
                        onChanged: equipmentController.onSearchChanged,
                      ),
                    ),

                    SizedBox(width: 3.w),

                    // Filter Button
                    Container(
                      height: 5.5.h,
                      width: 5.5.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Colors.grey.shade300, width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.black.withOpacity(0.10),
                            offset: const Offset(2, 3),
                            blurRadius: 8,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () {
                            FocusManager.instance.primaryFocus?.unfocus();
                            _showFilterDialog();
                          },
                          child: Center(
                            child: Icon(
                              Icons.filter_list_rounded,
                              color: AppColors.white,
                              size: 23.sp,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ).paddingSymmetric(horizontal: 4.w),

                SizedBox(height: 2.h),

                Expanded(
                  child: Obx(() {
                    if (!equipmentController.isLoading.value &&
                        equipmentController.items.isEmpty) {
                      return RefreshIndicator(
                        onRefresh: equipmentController.refreshList,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(height: 15.h),
                            Center(
                              child: Text(
                                equipmentController.errorMessage.value
                                    .isNotEmpty
                                    ? equipmentController.errorMessage.value
                                    : 'No Equipment Found',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontFamily: AppFonts.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final equipment = equipmentController.items;
                    final bool isPaging = equipmentController.isPaging.value;

                    return RefreshIndicator(
                      onRefresh: equipmentController.refreshList,
                      child: ListView.builder(
                        key: const PageStorageKey('equipment_list_view'),
                        controller: _scrollController,
                        keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 1.h,
                        ),
                        itemCount: equipment.length + (isPaging ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= equipment.length) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }

                          final item = equipment[index];
                          final Map<String, dynamic>? clientMap =
                          item.client is Map
                              ? Map<String, dynamic>.from(item.client)
                              : null;
                          final String clientName =
                              clientMap?['name']?.toString() ?? '';
                          final String clientPhone =
                              clientMap?['phone']?.toString() ?? '';
                          final bool isAssigned =
                              item.clientId != null || clientName.isNotEmpty;

                          return EquipmentCardWidget(
                            key: ValueKey(item.id ?? index),
                            id: item.id ?? 0,
                            brand: item.brand ?? '',
                            category: item.category ?? '',
                            typeBadge: item.itemType ?? '',
                            title: item.name ?? '',
                            location: item.location?.toString() ?? '',
                            mapUrl: item.mapUrl?.toString() ?? '',
                            isAssigned: isAssigned,
                            clientName: clientName,
                            clientPhone: clientPhone,
                            modelNo: item.modelNumber ?? '',
                            serialNo: item.serialNumber ?? '',
                            installDate: _formatDate(
                              (item.installationDate != null &&
                                  item.installationDate!.trim().isNotEmpty)
                                  ? item.installationDate
                                  : item.createdAt,
                            ),
                            price: item.price != null && item.price!.isNotEmpty
                                ? CurrencyFormatter.format(item.price)
                                : '-',
                            onMapTap: () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              final String eqUrl =
                              (item.mapUrl?.toString() ?? '').trim();
                              final String clientUrl =
                              (item.client?.mapUrl?.toString() ?? '').trim();
                              MapLauncher.open(
                                mapUrl:
                                (eqUrl.isNotEmpty &&
                                    eqUrl.toLowerCase() != 'null')
                                    ? eqUrl
                                    : clientUrl,
                                addressParts: [
                                  item.location?.toString(),
                                  item.client?.street,
                                  item.client?.city,
                                  item.client?.state,
                                  item.client?.postalCode,
                                  item.client?.country,
                                ],
                              );
                            },
                            onCallTap: () async {
                              FocusManager.instance.primaryFocus?.unfocus();

                              final String phone = (clientPhone ?? '').trim();

                              if (phone.isEmpty ||
                                  phone.toLowerCase() == 'null') {
                                AppSnackbar.show(
                                    title: 'Phone Number Not Available',
                                    message: 'Client phone number is not available.',
                                    isSuccess: false
                                );
                                return;
                              }

                              final Uri phoneUri = Uri(
                                scheme: 'tel',
                                path: phone,
                              );

                              try {
                                if (await canLaunchUrl(phoneUri)) {
                                  await launchUrl(phoneUri);
                                } else {

                                  AppSnackbar.show(
                                      title: 'Error',
                                      message: 'Unable to open dialer.',
                                      isSuccess: false
                                  );
                                }
                              } catch (e) {
                                AppSnackbar.show(
                                    title: 'Error',
                                    message: 'Something went wrong while opening dialer.',
                                    isSuccess: false
                                );

                              }
                            },
                            onAssignTap: () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              Get.snackbar(
                                'Assign',
                                'Assign functionality will be connected later.',
                              );
                            },
                            onViewTap: () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              Get.to(() =>
                                  EuipmentDetails(equipmentId: item.id));
                            },
                            onEditTap: _isClient
                                ? null
                                : () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              final String type =
                              (item.itemType ?? '').trim().toLowerCase();
                              if (type.contains('spare')) {
                                Get.to(
                                      () =>
                                      CreateUpdateSparePart(
                                        isEdit: true,
                                        equipmentId: item.id,
                                      ),
                                );
                              } else if (type.contains('service')) {
                                Get.to(
                                      () =>
                                      CreateUpdateService(
                                        isEdit: true,
                                        equipmentId: item.id,
                                      ),
                                );
                              } else {
                                Get.to(
                                      () =>
                                      CreateUpdateEquipmnet(
                                        isEdit: true,
                                        equipmentId: item.id,
                                      ),
                                );
                              }
                            },
                            onDeleteTap: _isClient
                                ? null
                                : () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              showCustomDialog(
                                title: "Delete Equipment",
                                message:
                                "Are you sure you want to delete this equipment?",
                                customIcon: Icons.delete_outline_rounded,
                                isSuccess: false,
                                yesButtonText: "Yes",
                                noButtonText: "No",
                                onYes: () {
                                  equipmentController.deleteEquipment(
                                    id: item.id ?? 0,
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                    );
                  }),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterDialog() {
    String selectedType = equipmentController.selectedType.value;
    String selectedCategory = equipmentController.selectedCategory.value;

    final List<String> typeList = [
      'All Types',
      'Asset / Machine',
      'Spare Part',
      'Service / Labor',
    ];

    final List<String> categoryList = [
      'All Categories',
      'HVAC',
      'Electrical',
      'Electronics',
      'UPS/Power Backup',
      'DG/Generator',
      'CCTV & Surveillance',
      'Fire Safety',
      'Access Control & Biometrics',
      'IT & Networking',
      'Water Purifier/RO',
      'Lift & Elevator',
      'Industrial Machinery',
      'Kitchen Equipment'
          'Appliances',
      'Other',
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              insetPadding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Padding(
                padding: EdgeInsets.all(4.5.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filter Products',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Icon(
                            Icons.close_rounded,
                            size: 20.sp,
                            color: AppColors.iconSecondary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),

                    // Type (isSearch: false) & Category (isSearch: true)
                    Column(
                      children: [
                        CustomDropdown<String>(
                          label: 'Type',
                          hintText: 'All Types',
                          value: selectedType,
                          items: typeList,
                          itemLabel: (item) => item,
                          isSearch: false,
                          onChanged: (val) {
                            setDialogState(() {
                              selectedType = val!;
                            });
                          },
                        ),
                        SizedBox(height: 2.h),
                        CustomDropdown<String>(
                          label: 'Category',
                          hintText: 'All Categories',
                          value: selectedCategory,
                          items: categoryList,
                          itemLabel: (item) => item,
                          isSearch: true,
                          onSearchChanged: (query) {
                            // તમારું કસ્ટમ સર્ચ લોજિક
                          },
                          onChanged: (val) {
                            setDialogState(() {
                              selectedCategory = val!;
                            });
                          },
                        ),
                      ],
                    ),

                    SizedBox(height: 2.5.h),

                    // Apply & Reset Buttons
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: 'Reset',
                            height: 5.2.h,
                            fontSize: 14.sp,
                            isOutlined: true,
                            onPressed: () {
                              setDialogState(() {
                                selectedType = 'All Types';
                                selectedCategory = 'All Categories';
                              });
                              equipmentController.resetFilters();
                              Navigator.pop(context);
                            },
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: CustomButton(
                            text: 'Apply Filter',
                            height: 5.2.h,
                            fontSize: 14.sp,
                            onPressed: () {
                              equipmentController.applyFilters(
                                type: selectedType,
                                category: selectedCategory,
                              );
                              Navigator.pop(context);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
