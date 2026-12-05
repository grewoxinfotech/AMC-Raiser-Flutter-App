import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dialog.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/core/utils/map_launcher.dart';
import 'package:raiser_amc/ui/technicians/controller/technicians_controller.dart';
import 'package:raiser_amc/ui/technicians/view/create_update_technicians.dart';
import 'package:raiser_amc/ui/technicians/view/technicians_details.dart';
import 'package:raiser_amc/ui/technicians/widget/technicaians_card_widget.dart';
import 'package:sizer/sizer.dart';

class TechniciansList extends StatefulWidget {
  const TechniciansList({super.key});

  @override
  State<TechniciansList> createState() => _TechniciansListState();
}

class _TechniciansListState extends State<TechniciansList> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey _filterKey = GlobalKey();
  final TextEditingController searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final TechniciansController techController =
      Get.isRegistered<TechniciansController>()
          ? Get.find<TechniciansController>()
          : Get.put(TechniciansController());

  final List<String> _technicianStatusList = [
    'All',
    'Active',
    'Inactive',
    'Blocked',
  ];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      techController.loadMore();
    }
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
      drawer: CustomSideDrawer(activeMenuId: 'technicians'),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: const CustomBottomBar(selected: 4),
      floatingActionButton: CustomButton(
        text: 'Add Technicians',
        icon: Icons.add_rounded,
        iconAtStart: true,
        width: 50.w,
        height: 5.6.h,
        fontSize: 14.5.sp,
        onPressed: () {
          FocusManager.instance.primaryFocus?.unfocus();
          Get.to(() => CreateUpdateTechnicians());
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
                title: 'Technicians',
                isMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ).paddingSymmetric(horizontal: 4.w),

              SizedBox(height: 2.h),

              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: "",
                      hintText: 'Search Technicians....',
                      prefixIcon: Icons.search,
                      controller: searchController,
                      onChanged: techController.onSearchChanged,
                    ),
                  ),

                  SizedBox(width: 3.w),

                  Container(
                    key: _filterKey,
                    height: 5.5.h,
                    width: 5.5.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300, width: 1),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withOpacity(0.10),
                          offset: const Offset(2, 3),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          FocusManager.instance.primaryFocus?.unfocus();
                          _showTechnicianFilterPopup();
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
                  final data = techController.items;
                  final bool isPaging = techController.isPaging.value;
                  final int totalTechs = techController.totalItems.value > 0
                      ? techController.totalItems.value
                      : data.length;
                  final int completedSum = data.fold<int>(
                    0,
                    (sum, t) => sum + (t.serviceStats?.completedServices ?? 0),
                  );
                  final int pendingSum = data.fold<int>(
                    0,
                    (sum, t) => sum + (t.serviceStats?.pendingServices ?? 0),
                  );
                  final int inProgressSum = data.fold<int>(
                    0,
                    (sum, t) => sum + (t.serviceStats?.inProgressServices ?? 0),
                  );

                  return RefreshIndicator(
                    onRefresh: techController.refreshList,
                    child: SingleChildScrollView(
                      key: const PageStorageKey('technicians_list_view'),
                      controller: _scrollController,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 3.h),
                      child: Column(
                        children: [
                          Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildHorizontalStatCard(
                                      count: '$totalTechs',
                                      countColor: AppColors.textPrimary,
                                      label: 'Field\nTechnicians',
                                      icon: Icons.settings_outlined,
                                      iconColor: AppColors.primary,
                                      iconBgColor: AppColors.primarySurface,
                                    ),
                                  ),

                                  SizedBox(width: 3.5.w),

                                  Expanded(
                                    child: _buildHorizontalStatCard(
                                      count: '$completedSum',
                                      countColor: AppColors.success,
                                      label: 'Services Done',
                                      icon: Icons.check_circle_outline_rounded,
                                      iconColor: AppColors.success,
                                      iconBgColor: AppColors.successSurface,
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 2.h),

                              Row(
                                children: [
                                  Expanded(
                                    child: _buildHorizontalStatCard(
                                      count: '$pendingSum',
                                      countColor: AppColors.warning,
                                      label: 'Services\nPending',
                                      icon: Icons.access_time_rounded,
                                      iconColor: AppColors.warning,
                                      iconBgColor: AppColors.warningSurface,
                                    ),
                                  ),

                                  SizedBox(width: 3.5.w),

                                  Expanded(
                                    child: _buildHorizontalStatCard(
                                      count: '$inProgressSum',
                                      countColor: AppColors.secondary,
                                      label: 'Active In-\nProgress',
                                      icon: Icons.bolt_rounded,
                                      iconColor: AppColors.secondary,
                                      iconBgColor: AppColors.secondarySurface,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ).paddingSymmetric(horizontal: 4.w),

                          SizedBox(height: 2.h),

                          if (!techController.isLoading.value && data.isEmpty)
                            Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 4.h),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [

                                    Text(
                                      techController
                                              .errorMessage
                                              .value
                                              .isNotEmpty
                                          ? techController.errorMessage.value
                                          : 'No technicians found',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          else
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.symmetric(
                                horizontal: 4.w,
                                vertical: 1.h,
                              ),
                              itemCount: data.length + (isPaging ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index >= data.length) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 16),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }

                                final technician = data[index];
                                final String location = [
                                  technician.city,
                                  technician.state,
                                ]
                                    .where((e) => e != null && e.isNotEmpty)
                                    .join(', ');
                                final String area = [
                                  technician.street,
                                  technician.landmark?.toString(),
                                ]
                                    .where((e) => e != null && e.isNotEmpty)
                                    .join(', ');
                                final stats = technician.serviceStats;

                                return TechniciansCardWidget(
                                  key: ValueKey(
                                    technician.uuid ?? technician.id ?? index,
                                  ),
                                  id: technician.id ?? (index + 1),
                                  name: technician.name ?? '',
                                  email: technician.email ?? '',
                                  phone: technician.phone ?? '',
                                  alternatePhone:
                                      technician.alternatePhone?.toString() ??
                                      '',
                                  status: technician.status ?? 'Inactive',
                                  location: location,
                                  area: area,
                                  isVerified:
                                      (technician.documentStatus ?? '')
                                          .toLowerCase() ==
                                      'verified',
                                  totalVisits: stats?.totalServices ?? 0,
                                  completedVisits:
                                      stats?.completedServices ?? 0,
                                  pendingVisits: stats?.pendingServices ?? 0,
                                  activeVisits: stats?.inProgressServices ?? 0,
                                  onMapTap: () {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                    MapLauncher.open(
                                      mapUrl: technician.mapUrl?.toString(),
                                      addressParts: [
                                        technician.street,
                                        technician.city,
                                        technician.state,
                                        technician.postalCode,
                                        technician.country,
                                      ],
                                    );
                                  },
                                  onViewTap: () {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                    Get.to(
                                      () => TechniciansDetails(
                                        technicianUuid: technician.uuid,
                                      ),
                                    );
                                  },
                                  onBlockTap: () {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                    final bool isBlocked =
                                        (technician.status ?? '')
                                            .toLowerCase() ==
                                        'blocked';
                                    showCustomDialog(
                                      title: isBlocked
                                          ? "Unblock Technician"
                                          : "Block Technician",
                                      message: isBlocked
                                          ? "Are you sure you want to unblock this technician? They will be able to access their account again."
                                          : "Are you sure you want to block this technician? They will no longer be able to access their account.",
                                      customIcon: isBlocked
                                          ? Icons.check_circle_outline_rounded
                                          : Icons.block_rounded,
                                      isSuccess: isBlocked,
                                      yesButtonText: isBlocked
                                          ? "Yes, Unblock"
                                          : "Yes, Block",
                                      noButtonText: "Cancel",
                                      onYes: () {
                                        techController.updateTechnicianStatus(
                                          uuid: technician.uuid ?? '',
                                          status: isBlocked
                                              ? 'Active'
                                              : 'Blocked',
                                        );
                                      },
                                    );
                                  },
                                  onEditTap: () {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                    Get.to(
                                      () => CreateUpdateTechnicians(
                                        isEdit: true,
                                        technicianUuid: technician.uuid,
                                      ),
                                    );
                                  },
                                  onDeleteTap: () {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                    showCustomDialog(
                                      title: "Delete Technician",
                                      message:
                                          "Are you sure you want to delete this technician?",
                                      customIcon: Icons.delete_outline_rounded,
                                      isSuccess: false,
                                      yesButtonText: "Yes",
                                      noButtonText: "No",
                                      onYes: () {
                                        techController.deleteTechnician(
                                          uuid: technician.uuid ?? '',
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                        ],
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
    );
  }

  void _showTechnicianFilterPopup() async {
    final RenderBox button =
        _filterKey.currentContext!.findRenderObject() as RenderBox;

    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    final Offset position = button.localToGlobal(
      Offset.zero,
      ancestor: overlay,
    );

    final selected = await showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx - 130,
        position.dy + button.size.height + 6,
        overlay.size.width - position.dx - button.size.width,
        0,
      ),
      elevation: 8,
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      items: _technicianStatusList.map((status) {
        final bool isSelected =
            techController.selectedStatus.value == status;

        return PopupMenuItem<String>(
          value: status,
          height: 44,
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withOpacity(0.10)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontFamily: isSelected ? AppFonts.bold : AppFonts.medium,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );

    if (selected != null) {
      techController.onStatusChanged(selected);
    }
  }

  Widget _buildHorizontalStatCard({
    required String count,
    required Color countColor,
    required String label,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 11.8.h,
        padding: EdgeInsets.symmetric(horizontal: 3.5.w, vertical: 1.3.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.white.withOpacity(0.9),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.white.withOpacity(0.9),
              offset: const Offset(-3, -3),
              blurRadius: 8,
              spreadRadius: 1,
            ),
            BoxShadow(
              color: AppColors.black.withOpacity(0.10),
              offset: const Offset(3, 5),
              blurRadius: 12,
              spreadRadius: 0,
            ),
            BoxShadow(
              color: AppColors.black.withOpacity(0.035),
              offset: const Offset(0, 2),
              blurRadius: 10,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: iconColor, size: 18.sp),
                ),
                SizedBox(width: 2.w),
                Flexible(
                  child: Text(
                    count,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 19.sp,
                      fontFamily: AppFonts.bold,
                      color: countColor,
                      height: 1.05,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: AppFonts.semiBold,
                color: AppColors.textSecondary,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
