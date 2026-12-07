import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/amc_contracts/controller/amc_contracts_controller.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/amc_contracts_modal.dart';
import 'package:raiser_amc/ui/clients/modal/clients_list_modal.dart'
    as client_modal;
import 'package:raiser_amc/ui/company_profile/controller/profile_controller.dart';
import 'package:raiser_amc/ui/complaints/controller/complaints_controller.dart';
import 'package:sizer/sizer.dart';

class CreateUpdateComplaint extends StatefulWidget {
  final bool isEdit;
  final String? ticketNumber;
  final int? complaintId;

  const CreateUpdateComplaint({
    super.key,
    this.isEdit = false,
    this.ticketNumber,
    this.complaintId,
  });

  @override
  State<CreateUpdateComplaint> createState() => _CreateUpdateComplaintState();
}

class _CreateUpdateComplaintState extends State<CreateUpdateComplaint> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final AmcContractsController amcController =
      Get.isRegistered<AmcContractsController>()
          ? Get.find<AmcContractsController>()
          : Get.put(AmcContractsController());

  final ComplaintsController complaintsController =
      Get.isRegistered<ComplaintsController>()
          ? Get.find<ComplaintsController>()
          : Get.put(ComplaintsController());

  final ProfileController profileController =
      Get.isRegistered<ProfileController>()
          ? Get.find<ProfileController>()
          : Get.put(ProfileController());

  final TextEditingController ticketNumberController =
      TextEditingController();
  final TextEditingController clientNameController =
      TextEditingController();
  final TextEditingController issueDescriptionController =
      TextEditingController();
  bool _isClient = SaveDataLocal.isClientCached;
  client_modal.Users? selectedClient;
  Amcs? selectedContract;
  String? selectedPriority = 'Medium';
  String? selectedStatus = 'Open';

  final List<String> priorityList = [
    'Low',
    'Medium',
    'High',
    'Critical',
  ];

  final List<String> statusList = [
    'Open',
    'Assigned',
    'In Progress',
    'Resolved',
    'Closed',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.isEdit && widget.ticketNumber != null) {
      ticketNumberController.text = widget.ticketNumber!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      amcController.amcsByClientDropdownList.clear();
      final bool isClient = await SaveDataLocal.isClient();
      if (mounted && isClient != _isClient) {
        setState(() => _isClient = isClient);
      }

      if (isClient) {
        if (profileController.technicianProfile.value == null &&
            !profileController.isLoading.value) {
          await profileController.fetchTechnicianProfile(showLoader: false);
        }
        final prof = profileController.technicianProfile.value;
        final String fallbackName =
            (await SaveDataLocal.getUserName() ?? '').trim();
        if (prof?.id != null) {
          selectedClient = client_modal.Users(
            id: prof!.id,
            uuid: prof.uuid,
            name: (prof.name ?? '').trim().isNotEmpty
                ? prof.name!.trim()
                : fallbackName,
            phone: prof.phone,
            email: prof.email,
          );
          clientNameController.text = selectedClient!.name ?? fallbackName;
          if (mounted) setState(() {});
          if (!(widget.isEdit && widget.complaintId != null)) {
            await amcController.fetchAmcsForClientDropdown(
              clientId: prof.id!,
            );
          }
        }
      } else {
        await amcController.fetchClientsForDropdown();
      }

      if (widget.isEdit && widget.complaintId != null) {
        await _loadComplaintForEdit(widget.complaintId!);
      }
    });
  }

  Future<void> _loadComplaintForEdit(int complaintId) async {
    final details = await complaintsController.getComplaintDetails(
      id: complaintId,
    );
    final data = details?.data;
    if (data == null || !mounted) return;

    if ((data.ticketNumber ?? '').trim().isNotEmpty) {
      ticketNumberController.text = data.ticketNumber!;
    }
    issueDescriptionController.text = data.issueDescription ?? '';

    final String apiPriority = (data.priority ?? '').trim();
    if (apiPriority.isNotEmpty) {
      final matchedPriority = priorityList.firstWhereOrNull(
        (p) => p.toLowerCase() == apiPriority.toLowerCase(),
      );
      if (matchedPriority != null) {
        selectedPriority = matchedPriority;
      }
    }

    final String apiStatus = (data.status ?? '').trim();
    if (apiStatus.isNotEmpty) {
      final normalizedApi = apiStatus.toLowerCase().replaceAll(' ', '-');
      final matchedStatus = statusList.firstWhereOrNull(
        (s) => s.toLowerCase().replaceAll(' ', '-') == normalizedApi,
      );
      if (matchedStatus != null) {
        selectedStatus = matchedStatus;
      }
    }

    final int? targetClientId = data.clientId ?? data.client?.id;
    client_modal.Users? matchedClient;
    if (targetClientId != null) {
      matchedClient = amcController.clientDropdownList.firstWhereOrNull(
        (c) => c.id == targetClientId,
      );
      if (matchedClient == null && data.client != null) {
        matchedClient = client_modal.Users(
          id: data.client!.id,
          uuid: data.client!.uuid,
          name: data.client!.name,
          phone: data.client!.phone,
          email: data.client!.email,
        );
        amcController.clientDropdownList.insert(0, matchedClient);
      }
    }

    selectedClient = matchedClient;
    if (matchedClient?.name != null) {
      clientNameController.text = matchedClient!.name!;
    }

    Amcs? matchedContract;
    if (matchedClient?.id != null) {
      await amcController.fetchAmcsForClientDropdown(
        clientId: matchedClient!.id!,
      );
      final int? targetAmcId = data.amcId ?? data.amc?.id;
      if (targetAmcId != null) {
        matchedContract = amcController.amcsByClientDropdownList
            .firstWhereOrNull((a) => a.id == targetAmcId);
        if (matchedContract == null && data.amc != null) {
          matchedContract = Amcs(
            id: data.amc!.id,
            contractNumber: data.amc!.contractNumber,
            clientId: data.amc!.clientId,
            equipment: data.amc!.equipment != null
                ? Equipment(
                    id: data.amc!.equipment!.id,
                    name: data.amc!.equipment!.name,
                  )
                : null,
          );
          amcController.amcsByClientDropdownList.insert(0, matchedContract);
        }
      }
    }

    selectedContract = matchedContract;

    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    ticketNumberController.dispose();
    clientNameController.dispose();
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
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        
                        if (widget.isEdit) ...[
                          CustomTextField(
                            label: 'Ticket Number',
                            hintText: 'e.g. TKT2026000018',
                            controller: ticketNumberController,
                            prefixIcon: Icons.confirmation_number_outlined,
                            isReadOnly: true,
                          ),
                          SizedBox(height: 2.h),
                        ],

                        // 1. Client / Customer *
                        if (_isClient)
                          CustomTextField(
                            label: 'Client / Customer',
                            hintText: 'Client / Customer',
                            controller: clientNameController,
                            prefixIcon: Icons.person_outline_rounded,
                            isReadOnly: true,
                          )
                        else
                          Obx(() {
                            final clients =
                                amcController.clientDropdownList.toList();
                            return CustomDropdown<client_modal.Users>(
                              label: 'Client / Customer',
                              hintText: 'Select Client / Customer',
                              prefixIcon: Icons.person_outline_rounded,
                              value: selectedClient,
                              items: clients,
                              itemLabel: (item) {
                                final name = item.name ?? '-';
                                final phone = (item.phone ?? '').trim();
                                return phone.isNotEmpty
                                    ? '$name - $phone'
                                    : name;
                              },
                              isSearch: true,
                              searchHintText: 'Search client...',
                              onChanged: (val) async {
                                setState(() {
                                  selectedClient = val;
                                  selectedContract = null;
                                });
                                if (val?.id != null) {
                                  await amcController
                                      .fetchAmcsForClientDropdown(
                                        clientId: val!.id!,
                                      );
                                } else {
                                  amcController.amcsByClientDropdownList
                                      .clear();
                                }
                              },
                              validator: (val) => val == null
                                  ? 'Please select client / customer'
                                  : null,
                            );
                          }),
                        SizedBox(height: 2.h),

                        // 2. Link to AMC Contract *
                        Obx(() {
                          final contracts =
                              amcController.amcsByClientDropdownList.toList();
                          final bool isLoading =
                              amcController.isAmcsByClientLoading.value;
                          return CustomDropdown<Amcs>(
                            label: 'Link to AMC Contract',
                            hintText: isLoading
                                ? 'Loading AMC Contracts...'
                                : 'Select AMC Contract',
                            prefixIcon: Icons.description_outlined,
                            value: selectedContract,
                            items: contracts,
                            itemLabel: (item) {
                              final contractNo = item.contractNumber ?? '-';
                              final equipName =
                                  (item.equipment?.name ?? '').trim();
                              return equipName.isNotEmpty
                                  ? '$contractNo - $equipName'
                                  : contractNo;
                            },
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
                          );
                        }),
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

                        if (widget.isEdit) ...[
                          CustomDropdown<String>(
                            label: 'Current Status',
                            hintText: 'Select Status',
                            prefixIcon: Icons.sync_alt_rounded,
                            value: selectedStatus,
                            items: statusList,
                            itemLabel: (item) => item,
                            isSearch: false,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  selectedStatus = val;
                                });
                              }
                            },
                            validator: (val) =>
                                val == null ? 'Please select status' : null,
                          ),
                          SizedBox(height: 2.h),
                        ],

                        // 4. Issue Description *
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

                            if (val.trim().length < 10) {
                              return 'Issue description must be at least 10 characters';
                            }

                            return null;
                          },
                        ),

                        SizedBox(height: 2.5.h),
                        Divider(color: AppColors.border, thickness: 1),
                        SizedBox(height: 2.h),

                        // 5. Cancel & Register/Update Complaint Buttons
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
                                onPressed: () async {
                                  FocusManager.instance.primaryFocus
                                      ?.unfocus();
                                  if (!(_formKey.currentState?.validate() ??
                                      false)) {
                                    return;
                                  }
                                  if (selectedClient?.id == null ||
                                      selectedContract?.id == null) {
                                    return;
                                  }

                                  if (widget.isEdit &&
                                      widget.complaintId != null) {
                                    await complaintsController.updateComplaint(
                                      id: widget.complaintId!,
                                      ticketNumber:
                                          ticketNumberController.text.trim(),
                                      clientId: selectedClient!.id!,
                                      amcId: selectedContract!.id!,
                                      priority: selectedPriority ?? 'Medium',
                                      status: selectedStatus ?? 'Open',
                                      issueDescription:
                                          issueDescriptionController.text
                                              .trim(),
                                    );
                                  } else {
                                    await complaintsController.createComplaint(
                                      clientId: selectedClient!.id!,
                                      amcId: selectedContract!.id!,
                                      priority: selectedPriority ?? 'Medium',
                                      issueDescription:
                                          issueDescriptionController.text
                                              .trim(),
                                    );
                                  }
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
