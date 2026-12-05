import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/settings/controller/settings_controller.dart';
import 'package:sizer/sizer.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final bool _wasControllerRegistered =
      Get.isRegistered<SettingsController>();
  late final SettingsController settingsController = _wasControllerRegistered
      ? Get.find<SettingsController>()
      : Get.put(SettingsController());

  // Tax Management List
  final List<Map<String, TextEditingController>> taxRows = [];
  Worker? _taxRatesWorker;

  @override
  void initState() {
    super.initState();
    if (settingsController.taxRates.isNotEmpty) {
      _syncTaxRowsFromApi();
    }
    _taxRatesWorker = ever(settingsController.taxRates, (_) {
      if (!mounted) return;
      setState(() {
        _syncTaxRowsFromApi();
      });
    });
    if (_wasControllerRegistered) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        settingsController.getSettings();
      });
    }
  }

  void _syncTaxRowsFromApi() {
    for (var row in taxRows) {
      row['name']?.dispose();
      row['rate']?.dispose();
    }
    taxRows.clear();

    for (final item in settingsController.taxRates) {
      final String name =
          (item['title'] ?? item['name'] ?? item['label'] ?? '')
              .toString()
              .trim();
      final String rate =
          (item['val'] ?? item['rate'] ?? item['percentage'] ?? '')
              .toString()
              .trim();
      taxRows.add({
        'name': TextEditingController(text: name),
        'rate': TextEditingController(text: rate),
      });
    }
  }

  void _initDefaultTaxes() {
    for (var row in taxRows) {
      row['name']?.dispose();
      row['rate']?.dispose();
    }
    taxRows.clear();

    final defaults = [
      {'name': 'GST 18%', 'rate': '18'},
      {'name': 'GST 12%', 'rate': '12'},
      {'name': 'GST 5%', 'rate': '5'},
      {'name': 'GST 28%', 'rate': '28'},
    ];

    for (var item in defaults) {
      taxRows.add({
        'name': TextEditingController(text: item['name']),
        'rate': TextEditingController(text: item['rate']),
      });
    }
  }

  void _addNewTaxRow() {
    setState(() {
      taxRows.add({
        'name': TextEditingController(),
        'rate': TextEditingController(),
      });
    });
  }

  Future<void> _removeTaxRow(int index) async {
    if (index < 0 || index >= taxRows.length) return;
    setState(() {
      taxRows[index]['name']?.dispose();
      taxRows[index]['rate']?.dispose();
      taxRows.removeAt(index);
    });
    await settingsController.updateSettings(taxRows, skipEmptyTaxRows: true);
  }

  @override
  void dispose() {
    _taxRatesWorker?.dispose();
    for (var row in taxRows) {
      row['name']?.dispose();
      row['rate']?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'settings'),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),

              CustomAppBar(
                title: 'Settings',
                isMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),

              SizedBox(height: 2.h),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: 3.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // =========================================================
                      // 1. REGIONAL & SYSTEM CURRENCY CARD
                      // =========================================================
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.white.withValues(alpha: 0.95),
                              blurRadius: 8,
                              offset: const Offset(-3, -3),
                            ),
                            BoxShadow(
                              color: AppColors.textPrimary.withValues(
                                alpha: 0.06,
                              ),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 11.w,
                                  width: 11.w,
                                  decoration: BoxDecoration(
                                    color: AppColors.secondarySurface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.secondary.withValues(
                                        alpha: 0.15,
                                      ),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.lock_outline_rounded,
                                    color: AppColors.primary,
                                    size: 19.sp,
                                  ),
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Regional & System Currency',
                                        style: TextStyle(
                                          fontSize: 15.5.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: 0.35.h),
                                      Text(
                                        'Base platform currency for subscriptions and billing.',
                                        style: TextStyle(
                                          fontSize: 12.5.sp,
                                          fontFamily: AppFonts.regular,
                                          color: AppColors.textSecondary,
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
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

                            // Primary Currency Preview Box & Searchable Currency Dropdown
                            Obx(() {
                              final currencyList = settingsController.currencies;
                              final selectedCurrency =
                                  settingsController.selectedCurrency.value;
                              final String symbol =
                                  selectedCurrency?['symbol'] ?? '₹';
                              final String primaryLabel =
                                  selectedCurrency != null
                                  ? '${selectedCurrency['name'] ?? ''} (${selectedCurrency['code'] ?? ''})'
                                  : 'Select Currency';

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(3.2.w),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.border,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    height: 11.w,
                                    width: 11.w,
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppColors.borderLight,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.textPrimary
                                              .withValues(alpha: 0.04),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      symbol,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 3.2.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'PRIMARY CURRENCY',
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textSecondary,
                                            letterSpacing: 0.6,
                                          ),
                                        ),
                                        SizedBox(height: 0.35.h),
                                        Text(
                                          primaryLabel,
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 1.8.h),

                            // System Currency Label with Red Asterisk (*)


                            SizedBox(height: 0.8.h),

                            // Searchable Currency Dropdown
                            CustomDropdown<Map<String, String>>(
                              label: 'System Currency',
                              hintText: 'Select Currency',
                              prefixIcon: Icons.monetization_on_outlined,
                              value: selectedCurrency,
                              items: currencyList.toList(),
                              itemLabel: (item) => item['label'] ?? '',
                              isSearch: true,
                              validator: (val) {
                                if (val == null) {
                                  return 'Please select system currency';
                                }
                                return null;
                              },
                              onChanged: (val) {
                                settingsController.setSelectedCurrency(val);
                              },
                            ),

                                ],
                              );
                            }),

                            SizedBox(height: 1.8.h),

                            // Italic Info Note Container
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(3.4.w),
                              decoration: BoxDecoration(
                                color: AppColors.secondarySurface.withValues(
                                  alpha: 0.65,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.secondary.withValues(
                                    alpha: 0.12,
                                  ),
                                ),
                              ),
                              child: Text(
                                '"Regional details define how your invoices and payments are calculated. Ensure your primary currency matches your business\'s legal entity."',
                                style: TextStyle(
                                  fontSize: 12.5.sp,
                                  fontFamily: AppFonts.regular,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.textSecondary,
                                  height: 1.45,
                                ),
                              ),
                            ),

                            SizedBox(height: 2.h),

                            Center(
                              child: CustomButton(
                                text: 'Save Changes',
                                onPressed: () {
                                  FocusScope.of(context).unfocus();
                                  settingsController.updateSettings(
                                    taxRows,
                                    skipEmptyTaxRows: true,
                                  );
                                },
                                fontSize: 15.sp,
                                height: 5.5.h,
                                width: 50.w,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.2.h),


                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.white.withValues(alpha: 0.95),
                              blurRadius: 8,
                              offset: const Offset(-3, -3),
                            ),
                            BoxShadow(
                              color: AppColors.textPrimary.withValues(
                                alpha: 0.06,
                              ),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 11.w,
                                  width: 11.w,
                                  decoration: BoxDecoration(
                                    color: AppColors.secondarySurface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.secondary.withValues(
                                        alpha: 0.15,
                                      ),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.receipt_long_outlined,
                                    color: AppColors.primary,
                                    size: 19.sp,
                                  ),
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Tax Management',
                                        style: TextStyle(
                                          fontSize: 15.5.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: 0.35.h),
                                      Text(
                                        'Standard GST tax rates configured for invoices and AMC billings.',
                                        style: TextStyle(
                                          fontSize: 12.5.sp,
                                          fontFamily: AppFonts.regular,
                                          color: AppColors.textSecondary,
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.5.h),

                            // Action Buttons Row: Restore Standard GST Rates + Add Tax
                            Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () {
                                      setState(() {
                                        _initDefaultTaxes();
                                      });
                                    },
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 2.5.w,
                                        vertical: 1.1.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: AppColors.border,
                                          width: 1.1,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.refresh_rounded,
                                            size: 15.sp,
                                            color: AppColors.textPrimary,
                                          ),
                                          SizedBox(width: 1.2.w),
                                          Flexible(
                                            child: Text(
                                              'Restore Standard GST',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                fontFamily: AppFonts.semiBold,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 2.5.w),
                                InkWell(
                                  onTap: _addNewTaxRow,
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.5.w,
                                      vertical: 1.1.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primary.withValues(
                                            alpha: 0.25,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.add_rounded,
                                          size: 16.sp,
                                          color: AppColors.white,
                                        ),
                                        SizedBox(width: 1.w),
                                        Text(
                                          'Add Tax',
                                          style: TextStyle(
                                            fontSize: 12.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.5.h),

                            Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.borderLight,
                            ),

                            SizedBox(height: 1.6.h),

                            // Dynamic Tax Rows List
                            Obx(() {
                              final bool isLoading =
                                  settingsController.isLoading.value;
                              final _ = settingsController.taxRates.length;
                              if (isLoading && taxRows.isEmpty) {
                                return Padding(
                                  padding: EdgeInsets.symmetric(vertical: 2.h),
                                  child: const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }
                              if (taxRows.isEmpty) {
                                return Padding(
                                  padding: EdgeInsets.symmetric(vertical: 2.h),
                                  child: Center(
                                    child: Text(
                                      'No tax rates found.',
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontFamily: AppFonts.medium,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                );
                              }
                              return ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.zero,
                              itemCount: taxRows.length,
                              separatorBuilder: (context, index) =>
                                  SizedBox(height: 1.4.h),
                              itemBuilder: (context, index) {
                                final row = taxRows[index];

                                return Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(3.2.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.borderLight,
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      // Tax Name Field
                                      Expanded(
                                        flex: 5,
                                        child: CustomTextField(
                                          label: 'Tax Name',
                                          hintText: 'e.g. GST 5%, Cess',
                                          prefixIcon:
                                              Icons.receipt_long_outlined,
                                          controller: row['name']!,
                                        ),
                                      ),

                                      SizedBox(width: 2.5.w),

                                      // Rate (%) Field
                                      Expanded(
                                        flex: 3,
                                        child: CustomTextField(
                                          label: 'Rate (%)',
                                          hintText: 'e.g. 18',
                                          prefixIcon: Icons.percent_rounded,
                                          inputType: TextInputType.number,
                                          controller: row['rate']!,
                                        ),
                                      ),

                                      SizedBox(width: 2.5.w),

                                      // Red Delete Button
                                      InkWell(
                                        onTap: () => _removeTaxRow(index),
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          height: 5.6.h,
                                          width: 5.6.h,
                                          decoration: BoxDecoration(
                                            color: Colors.red.shade600,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.red.withValues(
                                                  alpha: 0.25,
                                                ),
                                                blurRadius: 6,
                                                offset: const Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.delete_outline_rounded,
                                            color: AppColors.white,
                                            size: 18.sp,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            );
                            }),

                            SizedBox(height: 1.8.h),

                            Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.borderLight,
                            ),

                            SizedBox(height: 1.6.h),

                            // Save Tax Rates Button
                            CustomButton(
                              text: 'Save Tax Rates',
                              height: 5.5.h,
                              fontSize: 14.5.sp,
                              icon: Icons.save_outlined,
                              onPressed: () {
                                settingsController.updateSettings(taxRows);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ).paddingSymmetric(horizontal: 4.w, vertical: 1.h),
        ],
      ),
    );
  }
}
