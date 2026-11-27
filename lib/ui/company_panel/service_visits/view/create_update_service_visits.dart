import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:sizer/sizer.dart';

class CreateUpdateServiceVisits extends StatefulWidget {
  bool isEdit;

  CreateUpdateServiceVisits({super.key, this.isEdit = false});

  @override
  State<CreateUpdateServiceVisits> createState() =>
      _CreateUpdateServiceVisitsState();
}

class _CreateUpdateServiceVisitsState extends State<CreateUpdateServiceVisits> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController serviceNotesController = TextEditingController();
  final TextEditingController serviceDateController = TextEditingController();

  DateTime? selectedDate;

  String? selectedContract;
  String? selectedTechnician;
  DateTime? serviceVisitDate;
  String? selectedVisitType = 'Routine';
  String? selectedPriority = 'Medium';

  final List<String> contractList = [
    'AMC-GREW-1009 - Ramesh Patel (9825012345) - OT & Stretcher Bed Elevator (16 Passenger)',
    'AMC-GREW-1010 - Jignesh Shah (9879054321) - Daikin VRV IV Central AC Plant',
  ];

  final List<String> technicianList = ['Haresh Vaghela', 'Mahesh Makwana'];

  final List<String> visitTypeList = [
    'Routine',
    'Complaint',
    'Breakdown',
    'Installation',
  ];

  final List<String> priorityList = ['Low', 'Medium', 'High', 'Urgent'];

  void dispose() {
    serviceNotesController.dispose();
    serviceNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'service_visits'),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),
              CustomAppBar(
                title: widget.isEdit
                    ? 'Update Service Visits'
                    : 'Create Service Visits',
                isBack: true,
                isRightMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),
              SizedBox(height: 2.h),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: 4.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: EdgeInsets.only(bottom: 1.2.h),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.border,
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(2.2.w),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.assignment_outlined,
                                size: 19.sp,
                                color: AppColors.white,
                              ),
                            ),
                            SizedBox(width: 2.8.w),
                            Expanded(
                              child: Text(
                                'Service Visit Details',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontFamily: AppFonts.bold,
                                  color: AppColors.textPrimary,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 2.h),

                      CustomDropdown<String>(
                        label: 'AMC Contract',
                        hintText: 'Select AMC Contract',
                        prefixIcon: Icons.description_outlined,
                        value: selectedContract,
                        items: contractList,
                        itemLabel: (item) => item,
                        isSearch: true,
                        searchHintText: 'Search AMC contract...',
                        onChanged: (val) {
                          setState(() {
                            selectedContract = val;
                          });
                        },
                        validator: (val) => val == null
                            ? 'Please select an AMC contract'
                            : null,
                      ),
                      SizedBox(height: 2.h),

                      // Technician (Optional)
                      CustomDropdown<String>(
                        label: 'Technician (Optional)',
                        hintText: 'Select Technician',
                        prefixIcon: Icons.person_outline_rounded,
                        value: selectedTechnician,
                        items: technicianList,
                        itemLabel: (item) => item,
                        isSearch: true,
                        searchHintText: 'Search technician...',
                        onChanged: (val) {
                          setState(() {
                            selectedTechnician = val;
                          });
                        },
                      ),
                      SizedBox(height: 2.h),

                      CustomTextField(
                        label: 'Service Visit Date',
                        hintText: 'Select service visit date',
                        controller: serviceNotesController,
                        prefixIcon: Icons.calendar_month_rounded,
                        isReadOnly: true,
                        onTap: () async {
                          final DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: selectedDate ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: ColorScheme.light(
                                    primary: AppColors.primary,
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );

                          if (pickedDate != null) {
                            setState(() {
                              selectedDate = pickedDate;

                              serviceNotesController.text =
                                  '${pickedDate.day.toString().padLeft(2, '0')}/'
                                  '${pickedDate.month.toString().padLeft(2, '0')}/'
                                  '${pickedDate.year}';
                            });
                          }
                        },
                      ),
                      SizedBox(height: 2.h),

                      // Visit Type & Priority Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: CustomDropdown<String>(
                              label: 'Visit Type',
                              hintText: 'Routine',
                              value: selectedVisitType,
                              items: visitTypeList,
                              itemLabel: (item) => item,
                              isSearch: false,
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    selectedVisitType = val;
                                  });
                                }
                              },
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: CustomDropdown<String>(
                              label: 'Priority',
                              hintText: 'Medium',
                              value: selectedPriority,
                              items: priorityList,
                              itemLabel: (item) => item,
                              isSearch: false,
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    selectedPriority = val;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.8.h),

                      // ==================== 2. ADDITIONAL INFORMATION ====================
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(1.8.w),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.note_alt_rounded,
                              size: 19.sp,
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(width: 2.5.w),
                          Text(
                            'Additional Information',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontFamily: AppFonts.bold,
                              color: AppColors.textPrimary,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),

                      // Service Notes
                      CustomTextField(
                        label: 'Service Notes',
                        hintText: 'Add any notes for the technician...',
                        controller: serviceNotesController,
                        maxLines: 4,
                        prefixIcon: Icons.note_add,
                        onTap: () {},
                      ),
                      SizedBox(height: 3.h),

                      // Submit Button
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              text: 'Cancel',
                              height: 5.6.h,
                              fontSize: 15.sp,
                              isOutlined: true,
                              textColor: AppColors.primary,
                              backgroundColor: AppColors.white,
                              onPressed: () {
                                Get.back();
                              },
                            ),
                          ),
                          SizedBox(width: 3.w,),
                          Expanded(
                            child: CustomButton(
                              text: widget.isEdit
                                  ? 'Edit Service Visit'
                                  : 'Add Service Visit',
                              height: 5.6.h,
                              fontSize: 15.sp,
                              onPressed: () {},
                            ),
                          ),
                        ],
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
