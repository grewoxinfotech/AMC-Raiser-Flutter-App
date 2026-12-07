import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/ui/amc_contracts/view/amc_contracts_list.dart';
import 'package:raiser_amc/ui/clients/view/client_screen.dart';
import 'package:raiser_amc/ui/equipment/view/equipment_list.dart';
import 'package:raiser_amc/ui/home_screen/view/client_home_screen.dart';
import 'package:raiser_amc/ui/home_screen/view/company_home_screen.dart';
import 'package:raiser_amc/ui/home_screen/view/technician_home_screen.dart';
import 'package:raiser_amc/ui/invoices/view/invoice_list.dart';
import 'package:raiser_amc/ui/service_visits/view/service_visits_list.dart';
import 'package:raiser_amc/ui/technicians/view/technicians_list.dart';
import 'package:sizer/sizer.dart';

import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';


class CustomBottomBar extends StatefulWidget {
  final int selected;

  const CustomBottomBar({super.key, this.selected = 0});

  @override
  State<CustomBottomBar> createState() => _CustomBottomBarState();
}

class _CustomBottomBarState extends State<CustomBottomBar> {
  late int selected;
  bool _isTechnician = SaveDataLocal.isTechnicianCached;
  bool _isClient = SaveDataLocal.isClientCached;

  List<Map<String, dynamic>> get items => [
    {'title': 'Home', 'icon': Icons.home_rounded},
    _isClient
        ? {'title': 'Invoices', 'icon': Icons.description_outlined}
        : {'title': 'Clients', 'icon': Icons.groups_rounded},
    {'title': 'Equipment', 'icon': Icons.precision_manufacturing_rounded},
    {'title': 'AMC', 'icon': Icons.verified_user_rounded},
    (_isTechnician || _isClient)
        ? {'title': 'Service', 'icon': Icons.calendar_today_rounded}
        : {'title': 'Technicians', 'icon': Icons.engineering_rounded},
  ];

  @override
  void initState() {
    super.initState();
    selected = widget.selected;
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

  @override
  void didUpdateWidget(covariant CustomBottomBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selected != widget.selected) {
      selected = widget.selected;
    }
  }


  int get _resolvedActiveIndex {
    if ((_isTechnician || _isClient) && selected == -2) return 4;
    if (_isClient && selected == -4) return 1;
    return selected;
  }

  void onItemTap(int index) {
    final int activeIndex = _resolvedActiveIndex;
    if (activeIndex == index) return;

    switch (index) {
      case 0:
        if (_isTechnician) {
          Get.offAll<Widget>(() => const TechnicianHomeScreen());
        } else if (_isClient) {
          Get.offAll<Widget>(() => const ClientHomeScreen());
        } else {
          Get.offAll<Widget>(() => CompanyHomeScreen());
        }
        break;

      case 1:
        if (_isClient) {
          Get.offAll<Widget>(() => const InvoiceList());
        } else {
          Get.offAll<Widget>(() => const ClientScreen());
        }
        break;

      case 2:
        Get.offAll<Widget>(() => EquipmentList());
        break;

      case 3:
        Get.offAll<Widget>(() => AmcContractsList());
        break;

      case 4:
        if (_isTechnician || _isClient) {
          Get.offAll<Widget>(() => const ServiceVisitsList());
        } else {
          Get.offAll<Widget>(() => const TechniciansList());
        }
        break;
    }
  }


  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.16),
            blurRadius: 22,
            spreadRadius: 1,
            offset: const Offset(0, 9),
          ),
          BoxShadow(
            color: AppColors.white.withOpacity(0.9),
            blurRadius: 5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            height: 74,
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.white, width: 1.5),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.white, AppColors.surfaceSecondary],
              ),
            ),
            child: Row(
              children: List.generate(items.length, (index) {
                final item = items[index];
                final int activeIndex = _resolvedActiveIndex;
                final bool isActive = activeIndex == index;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => onItemTap(index),
                    behavior: HitTestBehavior.opaque,
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        width: double.infinity,
                        height: 58,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(13),
                          border: isActive
                              ? Border.all(
                                  color: AppColors.primaryDark,
                                  width: 0.8,
                                )
                              : null,
                          boxShadow: isActive
                              ? [
                                  BoxShadow(
                                    color: AppColors.primaryDark.withOpacity(
                                      0.35,
                                    ),
                                    blurRadius: 9,
                                    offset: const Offset(0, 5),
                                  ),
                                  BoxShadow(
                                    color: AppColors.white.withOpacity(0.18),
                                    blurRadius: 2,
                                    offset: const Offset(0, -1),
                                  ),
                                ]
                              : [],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              item['icon'] as IconData,
                              size: 18.sp,
                              color: isActive
                                  ? AppColors.white
                                  : AppColors.iconSecondary,
                            ),

                            const SizedBox(height: 2),

                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                item['title'],
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontFamily: AppFonts.bold,
                                  color: isActive
                                      ? AppColors.white
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
