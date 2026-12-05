import 'dart:core';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dialog.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/core/utils/map_launcher.dart';
import 'package:raiser_amc/ui/clients/controller/client_controller.dart';
import 'package:raiser_amc/ui/clients/view/client_deatils.dart';
import 'package:raiser_amc/ui/clients/view/create_clients_screen.dart';
import 'package:raiser_amc/ui/clients/view/upate_clients_screen.dart';
import 'package:raiser_amc/ui/clients/widgets/client_card_widget.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class ClientScreen extends StatefulWidget {
  const ClientScreen({super.key});

  @override
  State<ClientScreen> createState() => _ClientScreenState();
}

class _ClientScreenState extends State<ClientScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final ClientController clientController = Get.isRegistered<ClientController>()
      ? Get.find<ClientController>()
      : Get.put(ClientController());

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      clientController.loadMore();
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
      drawer: CustomSideDrawer(activeMenuId: 'clients'),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: CustomButton(
        text: 'Add Client',
        icon: Icons.add_rounded,
        iconAtStart: true,
        width: 38.w,
        height: 5.6.h,
        fontSize: 14.5.sp,
        onPressed: () {
          FocusManager.instance.primaryFocus?.unfocus();
          Get.to(() => CreateClientsScreen());
        },
      ),
      bottomNavigationBar: const CustomBottomBar(selected: 1),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Stack(
          children: [
            Column(
              children: [
                SizedBox(height: 6.h),
                CustomAppBar(
                  title: 'Clients',
                  isBack: false,
                  isRightMenu: true,
                  isMenu: true,
                  onMenuTap: () {
                    _scaffoldKey.currentState?.openDrawer();
                  },
                ).paddingSymmetric(horizontal: 4.w),
                SizedBox(height: 2.h),
                CustomTextField(
                  label: '',
                  hintText: 'Enter client name...',
                  prefixIcon: Icons.search,
                  controller: searchController,
                  onChanged: clientController.onSearchChanged,
                ).paddingSymmetric(horizontal: 4.w),

                SizedBox(height: 2.h),

                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(1.2.w),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSecondary,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.border.withOpacity(0.6),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.white.withOpacity(0.9),
                        offset: const Offset(-2, -2),
                        blurRadius: 6,
                      ),
                      BoxShadow(
                        color: AppColors.black.withOpacity(0.04),
                        offset: const Offset(0, 3),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const filterOptions = ['All', 'Active', 'Inactive', 'Blocked'];
                      final itemWidth = constraints.maxWidth / filterOptions.length;

                      return Obx(() {
                        final int currentFilter =
                            clientController.selectedFilterIndex.value;
                        return Stack(
                          children: [
                            // Animated selected background
                            AnimatedPositioned(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOutCubic,
                              left: currentFilter * itemWidth,
                              top: 0,
                              bottom: 0,
                              width: itemWidth,
                              child: Container(
                                margin: EdgeInsets.symmetric(horizontal: 0.4.w),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.primary.withOpacity(0.10),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.white.withOpacity(0.95),
                                      offset: const Offset(-2, -2),
                                      blurRadius: 5,
                                    ),
                                    BoxShadow(
                                      color: AppColors.black.withOpacity(0.07),
                                      offset: const Offset(0, 3),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            // Filter options
                            Row(
                              children: List.generate(filterOptions.length, (i) {
                                final bool isSelected = currentFilter == i;

                                return Expanded(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                      clientController.onFilterChanged(i);
                                    },
                                    child: Container(
                                      alignment: Alignment.center,
                                      padding: EdgeInsets.symmetric(
                                        vertical: 1.2.h,
                                      ),
                                      child: AnimatedDefaultTextStyle(
                                        duration: const Duration(
                                          milliseconds: 250,
                                        ),
                                        curve: Curves.easeInOut,
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontFamily: isSelected
                                              ? AppFonts.bold
                                              : AppFonts.medium,
                                          color: isSelected
                                              ? AppColors.primary
                                              : AppColors.textSecondary,
                                        ),
                                        child: Text(
                                          filterOptions[i],
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ],
                        );
                      });
                    },
                  ),
                ).paddingSymmetric(horizontal: 4.w),

                SizedBox(height: 2.h),

                Expanded(
                  child: Obx(() {
                    if (!clientController.isLoading.value &&
                        clientController.items.isEmpty) {
                      return RefreshIndicator(
                        onRefresh: clientController.refreshList,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            SizedBox(height: 15.h),
                            Center(
                              child: Text(
                                clientController.errorMessage.value.isNotEmpty
                                    ? clientController.errorMessage.value
                                    : 'No clients found.',
                                style: TextStyle(
                                  fontSize: 14.5.sp,
                                  fontFamily: AppFonts.medium,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final clients = clientController.items;
                    final bool isPaging = clientController.isPaging.value;

                    return RefreshIndicator(
                      onRefresh: clientController.refreshList,
                      child: ListView.separated(
                        key: const PageStorageKey('clients_list_view'),
                        controller: _scrollController,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(4.w, 0.5.h, 4.w, 4.h),
                        itemCount: clients.length + (isPaging ? 1 : 0),
                        separatorBuilder: (context, index) =>
                            SizedBox(height: 1.8.h),
                        itemBuilder: (context, index) {
                          if (index >= clients.length) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }

                          final client = clients[index];
                          final String status = client.status ?? 'Active';
                          final bool isActive =
                              status.toLowerCase() == 'active';
                          final String cityState = [
                            client.city,
                            client.state,
                          ].where((e) => e != null && e.isNotEmpty).join(', ');
                          final String address = [
                            client.street,
                            client.landmark?.toString(),
                          ].where((e) => e != null && e.isNotEmpty).join(', ');

                          return ClientCardWidget(
                            key: ValueKey(client.uuid ?? client.id ?? index),
                            name: client.name ?? '',
                            companyName:
                                client.company?.name ??
                                client.businessName?.toString() ??
                                '',
                            status: status,
                            isActive: isActive,
                            email: client.email ?? '',
                            phone: client.phone ?? '',
                            altPhone: client.alternatePhone?.toString() ?? '',
                            cityState: cityState ?? 'N/A',
                            address: address ?? 'N/A',
                            equipmentText:
                                '${client.clientStats?.totalEquipment ?? 0} Equipment',
                            amcText:
                                '${client.clientStats?.activeAMCs ?? 0} Active AMC',
                            clientId: '#CL-${client.id ?? ''}',
                            onViewMapTap: () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              MapLauncher.open(
                                mapUrl: client.mapUrl?.toString(),
                                addressParts: [
                                  client.street,
                                  client.landmark?.toString(),
                                  client.city,
                                  client.state,
                                  client.postalCode,
                                  client.country,
                                ],
                              );
                            },
                            onEditTap: () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              Get.to(
                                () => UpdateClientsScreen(
                                  clientUuid: client.uuid,
                                ),
                              );
                            },
                            onCallTap: () {
                              FocusManager.instance.primaryFocus?.unfocus();

                              makePhoneCall(client.phone ?? '');
                            },
                            onDeleteTap: () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              showCustomDialog(
                                title: "Delete Client",
                                message:
                                    "Are you sure you want to delete this client?",
                                customIcon: Icons.delete_outline_rounded,
                                isSuccess: false,
                                yesButtonText: "Yes",
                                noButtonText: "No",
                                onYes: () {
                                  clientController.deleteClient(
                                    uuid: client.uuid ?? '',
                                  );
                                },
                              );
                            },
                            onViewTap: () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              Get.to(() => ClientDetails(clientUuid: client.uuid));
                            },
                          );
                        },
                      ),
                    );
                  }),
                ),
                SizedBox(height: 5.h),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> makePhoneCall(String phone) async {
    final String number = phone.trim();

    if (number.isEmpty) {
      AppSnackbar.show(
        title: 'Error',
        message: 'Phone number not available',
        isSuccess: false,
      );

      return;
    }

    final Uri phoneUri = Uri(scheme: 'tel', path: number);

    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      AppSnackbar.show(
        title: 'Error',
        message: 'Unable to open dialer',
        isSuccess: false,
      );
      Get.snackbar(
        'Error',
        'Unable to open dialer',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
