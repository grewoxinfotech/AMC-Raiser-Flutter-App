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

class CreateUpdateComplaint extends StatefulWidget {
  bool isEdit;
   CreateUpdateComplaint({super.key, this.isEdit = false});

  @override
  State<CreateUpdateComplaint> createState() => _CreateUpdateComplaintState();
}

class _CreateUpdateComplaintState extends State<CreateUpdateComplaint> {

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController issueDescriptionController =
  TextEditingController();
  String? selectedClient;
  String? selectedContract;
  String? selectedPriority = 'Medium';

  final List<String> clientList = [
    'Ramesh Patel - 9825012345',
    'Jignesh Shah - 9879054321',
  ];

  final Map<String, List<String>> clientContractsMap = {
    'Ramesh Patel - 9825012345': [
      'AMC-GREW-1009 - OT & Stretcher Bed Elevator (16 Passenger)',
    ],
    'Jignesh Shah - 9879054321': [
      'AMC-GREW-1010 - Daikin VRV IV Central AC Plant',
    ],
  };

  final List<String> priorityList = [
    'Low',
    'Medium',
    'High',
  ];

  List<String> get availableContracts {
    if (selectedClient == null) {
      return clientContractsMap.values.expand((e) => e).toList();
    }
    return clientContractsMap[selectedClient] ?? [];
  }

  @override
  void dispose() {
    issueDescriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'complaints'),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),
              CustomAppBar(
                title: widget.isEdit
                    ? 'Update Complaints'
                    : 'Create Complaints',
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



                      // 1. Client / Customer *
                      CustomDropdown<String>(
                        label: 'Client / Customer',
                        hintText: 'Select Client / Customer',
                        prefixIcon: Icons.person_outline_rounded,
                        value: selectedClient,
                        items: clientList,
                        itemLabel: (item) => item,
                        isSearch: true,
                        searchHintText: 'Search client...',
                        onChanged: (val) {
                          setState(() {
                            selectedClient = val;
                            final contracts = availableContracts;
                            selectedContract = contracts.isNotEmpty
                                ? contracts.first
                                : null;
                          });
                        },
                        validator: (val) => val == null
                            ? 'Please select client / customer'
                            : null,
                      ),
                      SizedBox(height: 2.h),

                      // 2. Link to AMC Contract *
                      CustomDropdown<String>(
                        label: 'Link to AMC Contract *',
                        hintText: 'Select AMC Contract',
                        prefixIcon: Icons.description_outlined,
                        value: selectedContract,
                        items: availableContracts,
                        itemLabel: (item) => item,
                        isSearch: true,
                        searchHintText: 'Search AMC contract...',
                        onChanged: (val) {
                          setState(() {
                            selectedContract = val;
                          });
                        },
                        validator: (val) => val == null
                            ? 'Please select AMC contract'
                            : null,
                      ),
                      SizedBox(height: 2.h),


                      CustomDropdown<String>(
                        label: 'Priority',
                        hintText: 'Medium',
                        prefixIcon: Icons.flag_outlined,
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
                        validator: (val) =>
                        val == null ? 'Please select priority' : null,
                      ),
                      SizedBox(height: 2.h),

                      // 4. Issue Description * (Required Validation સાથે)
                      CustomTextField(
                        label: 'Issue Description',
                        hintText: 'Describe the issue in detail...',
                        controller: issueDescriptionController,
                        prefixIcon: Icons.note_add,
                        maxLines: 4,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Issue description is required';
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: 2.5.h),
                      Divider(color: AppColors.border, thickness: 1),
                      SizedBox(height: 2.h),

                      // 5. Cancel & Register Complaint Buttons
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: CustomButton(
                              text: 'Cancel',
                              height: 5.5.h,
                              fontSize: 14.5.sp,
                              isOutlined: true,
                              onPressed: () {
                                Get.back();
                              },
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            flex: 3,
                            child: CustomButton(
                              text: widget.isEdit
                                  ? 'Update Complaint'
                                  : 'Register Complaint',
                              height: 5.5.h,
                              fontSize: 15.sp,
                              onPressed: () {

                              },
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
