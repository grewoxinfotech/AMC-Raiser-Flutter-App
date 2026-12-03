import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/amc_contracts/controller/amc_contracts_controller.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/amc_contracts_modal.dart'
    as amc_modal;
import 'package:raiser_amc/ui/service_visits/controller/service_visits_controller.dart';
import 'package:raiser_amc/ui/technicians/controller/technicians_controller.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians__list_modal.dart'
    as tech_modal;
import 'package:sizer/sizer.dart';

class CreateServiceVisits extends StatefulWidget {
  const CreateServiceVisits({super.key});

  @override
  State<CreateServiceVisits> createState() => _CreateServiceVisitsState();
}

class _CreateServiceVisitsState extends State<CreateServiceVisits> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController serviceNotesController = TextEditingController();
  final TextEditingController serviceDateController = TextEditingController();

  DateTime? selectedDate;

  amc_modal.Amcs? selectedContract;
  tech_modal.Users? selectedTechnician;
  String? selectedVisitType = 'Routine';
  String? selectedPriority = 'Medium';

  late final AmcContractsController _amcController;
  late final TechniciansController _techController;
  late final ServiceVisitsController _serviceVisitsController;

  @override
  void initState() {
    super.initState();
    _amcController = Get.isRegistered<AmcContractsController>()
        ? Get.find<AmcContractsController>()
        : Get.put(AmcContractsController());
    _techController = Get.isRegistered<TechniciansController>()
        ? Get.find<TechniciansController>()
        : Get.put(TechniciansController());
    _serviceVisitsController = Get.isRegistered<ServiceVisitsController>()
        ? Get.find<ServiceVisitsController>()
        : Get.put(ServiceVisitsController());

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        if (_amcController.items.isEmpty && !_amcController.isLoading.value)
          _amcController.loadInitial()
        else
          Future.value(),
        if (_techController.items.isEmpty && !_techController.isLoading.value)
          _techController.loadInitial()
        else
          Future.value(),
      ]);
    });
  }

  String _formatContractLabel(amc_modal.Amcs item) {
    final String contractNo = (item.contractNumber ?? '').trim();
    final String clientName = (item.client?.name ?? '').trim();
    final String clientPhone = (item.client?.phone ?? '').trim();
    final String equipName = (item.equipment?.name ?? '').trim();

    final String clientPart =
        clientPhone.isNotEmpty ? '$clientName ($clientPhone)' : clientName;

    return [
      if (contractNo.isNotEmpty) contractNo,
      if (clientPart.isNotEmpty) clientPart,
      if (equipName.isNotEmpty) equipName,
    ].join(' - ');
  }

  String _formatTechnicianLabel(tech_modal.Users item) {
    final String name = (item.name ?? '').trim();
    final String phone = (item.phone ?? '').trim();
    return phone.isNotEmpty ? '$name ($phone)' : name;
  }

  final List<String> visitTypeList = [
    'Routine',
    'Complaint',
    'Breakdown',
    'Installation',
  ];

  final List<String> priorityList = ['Low', 'Medium', 'High', 'Urgent'];

  @override
  void dispose() {
    serviceNotesController.dispose();
    serviceDateController.dispose();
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
                title: 'Create Service Visits',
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
                  child: Form(
                    key: _formKey,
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

                        Obx(() {
                          final contracts = _amcController.items.toList();
                          return CustomDropdown<amc_modal.Amcs>(
                            label: 'AMC Contract',
                            hintText: 'Select AMC Contract',
                            prefixIcon: Icons.description_outlined,
                            value: selectedContract,
                            items: contracts,
                            itemLabel: _formatContractLabel,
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
                          );
                        }),
                        SizedBox(height: 2.h),

                        // Technician (Optional)
                        Obx(() {
                          final technicians = _techController.items.toList();
                          return CustomDropdown<tech_modal.Users>(
                            label: 'Technician (Optional)',
                            hintText: 'Select Technician',
                            prefixIcon: Icons.person_outline_rounded,
                            value: selectedTechnician,
                            items: technicians,
                            itemLabel: _formatTechnicianLabel,
                            isSearch: true,
                            searchHintText: 'Search technician...',
                            validator: (val) => val == null ? 'Please select a technician' : null,
                            onChanged: (val) {
                              setState(() {
                                selectedTechnician = val;
                              });
                            },
                          );
                        }),
                        SizedBox(height: 2.h),

                        CustomTextField(
                          label: 'Service Visit Date',
                          hintText: 'Select service visit date',
                          controller: serviceDateController,
                          prefixIcon: Icons.calendar_month_rounded,
                          isReadOnly: true,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please select a service visit date';
                            }
                            return null;
                          },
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

                                serviceDateController.text =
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
                            SizedBox(width: 3.w),
                            Expanded(
                              child: CustomButton(
                                text: 'Add Service Visit',
                                height: 5.6.h,
                                fontSize: 15.sp,
                                onPressed: () {
                                  if (!_formKey.currentState!.validate()) {
                                    return;
                                  }
                                  _serviceVisitsController.createServiceVisit(
                                    amcId: '${selectedContract?.id ?? ''}',
                                    technicianId:
                                        selectedTechnician?.id != null
                                            ? '${selectedTechnician!.id}'
                                            : null,
                                    scheduledDate: selectedDate!,
                                    visitType: selectedVisitType ?? 'Routine',
                                    priority: selectedPriority ?? 'Medium',
                                    serviceNotes: serviceNotesController.text,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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
