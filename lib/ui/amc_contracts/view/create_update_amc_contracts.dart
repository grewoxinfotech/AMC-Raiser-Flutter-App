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
import 'package:raiser_amc/ui/clients/modal/clients_list_modal.dart'
    as client_modal;
import 'package:raiser_amc/ui/equipment/modal/equipment_list_modal.dart'
    as equip_modal;
import 'package:raiser_amc/ui/settings/controller/settings_controller.dart';
import 'package:raiser_amc/ui/technicians/controller/technicians_controller.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians__list_modal.dart'
    as tech_modal;
import 'package:sizer/sizer.dart';

class CreateUpdateAmcContracts extends StatefulWidget {
  final bool isEdit;
  final int? amcId;

  const CreateUpdateAmcContracts({super.key, this.isEdit = false, this.amcId});

  @override
  State<CreateUpdateAmcContracts> createState() =>
      _CreateUpdateAmcContractsState();
}

class _CreateUpdateAmcContractsState extends State<CreateUpdateAmcContracts> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController totalServicesController =
  TextEditingController(text: '18');
  final TextEditingController totalAmountController = TextEditingController();
  final TextEditingController paidAmountController =
  TextEditingController(text: '0');
  final TextEditingController termsController = TextEditingController();

  static const Map<String, dynamic> _noTaxOption = {
    'val': 0,
    'title': 'No Tax (0%)',
  };

  // Selected Dropdown & Date Values
  client_modal.Users? selectedClient;
  equip_modal.Equipments? selectedEquipment;
  String? selectedAmcType = 'Comprehensive (With Spares & Parts)';
  String? selectedFrequency;
  tech_modal.Users? selectedTechnician;

  DateTime? startDate;
  DateTime? endDate;
  int? selectedQuickYear;
  String? selectedPaymentStatus = 'Pending';
  String? selectedContractStatus = 'Active';
  String? _contractNumber;
  String? _hsnCode;
  Map<String, dynamic> selectedTaxRate = _noTaxOption;

  late final AmcContractsController _amcController;
  late final SettingsController _settingsController;
  late final TechniciansController _techController;

  @override
  void initState() {
    super.initState();
    _amcController = Get.isRegistered<AmcContractsController>()
        ? Get.find<AmcContractsController>()
        : Get.put(AmcContractsController());
    _settingsController = Get.isRegistered<SettingsController>()
        ? Get.find<SettingsController>()
        : Get.put(SettingsController());
    _techController = Get.isRegistered<TechniciansController>()
        ? Get.find<TechniciansController>()
        : Get.put(TechniciansController());

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final detailsFuture = (widget.isEdit && widget.amcId != null)
          ? _amcController.getAmcDetails(id: widget.amcId!)
          : Future.value(null);

      await Future.wait([
        _amcController.fetchClientsForDropdown(),
        _amcController.fetchEquipmentsForDropdown(),
        if (_techController.items.isEmpty && !_techController.isLoading.value)
          _techController.loadInitial()
        else
          Future.value(),
        if (_settingsController.taxRates.isEmpty)
          _settingsController.getSettings(group: 'invoice')
        else
          Future.value(),
        detailsFuture,
      ]);

      final details = await detailsFuture;
      if (!mounted) return;

      if (details?.data != null) {
        final data = details!.data!;
        final int? targetClientId = data.clientId ?? data.client?.id;
        client_modal.Users? matchedClient = _amcController.clientDropdownList
            .firstWhereOrNull((c) => c.id == targetClientId);
        if (matchedClient == null && data.client != null) {
          matchedClient = client_modal.Users(
            id: data.client!.id,
            uuid: data.client!.uuid,
            name: data.client!.name,
            businessName: data.client!.businessName,
            email: data.client!.email,
            phone: data.client!.phone,
          );
          _amcController.clientDropdownList.add(matchedClient);
        }

        final int? targetEquipId = data.equipmentId ?? data.equipment?.id;
        equip_modal.Equipments? matchedEquip = _amcController
            .equipmentDropdownList
            .firstWhereOrNull((e) => e.id == targetEquipId);
        if (matchedEquip == null && data.equipment != null) {
          matchedEquip = equip_modal.Equipments(
            id: data.equipment!.id,
            name: data.equipment!.name,
            brand: data.equipment!.brand,
            serialNumber: data.equipment!.serialNumber,
            location: data.equipment!.location,
            hsnCode: data.equipment!.hsnCode,
            clientId: data.equipment!.clientId,
          );
          _amcController.equipmentDropdownList.add(matchedEquip);
        }

        final int? targetTechId =
            data.assignedTechnicianId ?? data.technician?.id;
        tech_modal.Users? matchedTech = _techController.items.firstWhereOrNull(
          (t) => t.id == targetTechId,
        );
        if (matchedTech == null && data.technician != null) {
          matchedTech = tech_modal.Users(
            id: data.technician!.id,
            uuid: data.technician!.uuid,
            name: data.technician!.name,
            email: data.technician!.email,
            phone: data.technician!.phone,
          );
          _techController.items.add(matchedTech);
        }

        final String? matchedAmcType = amcTypeList.firstWhereOrNull(
          (t) =>
              t.split(' ').first.toLowerCase() ==
              (data.amcType ?? '').trim().toLowerCase(),
        );

        final String? matchedFreq = frequencyList.firstWhereOrNull(
          (f) =>
              f.split(' ').first.toLowerCase() ==
              (data.serviceFrequency ?? '').trim().toLowerCase(),
        );

        final num taxNum = num.tryParse((data.taxRate ?? '').trim()) ?? 0;
        final List<Map<String, dynamic>> allRates = [
          _noTaxOption,
          ..._settingsController.taxRates,
        ];
        final Map<String, dynamic> matchedTax = allRates.firstWhere(
          (r) =>
              (r['val'] is num && (r['val'] as num) == taxNum) ||
              num.tryParse('${r['val']}') == taxNum,
          orElse: () => _noTaxOption,
        );

        String formatAmount(String? raw) {
          final v = num.tryParse((raw ?? '').trim());
          if (v == null) return raw ?? '';
          return v == v.toInt() ? v.toInt().toString() : v.toString();
        }

        setState(() {
          _contractNumber = data.contractNumber;
          _hsnCode = data.hsnCode;
          selectedClient = matchedClient;
          selectedEquipment = matchedEquip;
          selectedTechnician = matchedTech;
          if (matchedAmcType != null) selectedAmcType = matchedAmcType;
          if (matchedFreq != null) selectedFrequency = matchedFreq;
          totalServicesController.text = '${data.numberOfServices ?? 0}';
          startDate = data.startDate != null
              ? DateTime.tryParse(data.startDate!)?.toLocal()
              : null;
          endDate = data.endDate != null
              ? DateTime.tryParse(data.endDate!)?.toLocal()
              : null;
          totalAmountController.text = formatAmount(data.totalAmount);
          paidAmountController.text = formatAmount(data.paidAmount);
          if (data.paymentStatus != null &&
              paymentStatusList.contains(data.paymentStatus)) {
            selectedPaymentStatus = data.paymentStatus;
          }
          if (data.status != null && contractStatusList.contains(data.status)) {
            selectedContractStatus = data.status;
          }
          selectedTaxRate = matchedTax;
          termsController.text = data.terms ?? '';
        });
      } else if (_settingsController.taxRates.isNotEmpty) {
        final gst18 = _settingsController.taxRates.firstWhereOrNull(
          (r) => r['val'] == 18,
        );
        if (gst18 != null) {
          setState(() {
            selectedTaxRate = gst18;
          });
        }
      }
    });
  }

  String _formatEquipmentLabel(equip_modal.Equipments item) {
    final StringBuffer sb = StringBuffer();
    if (item.clientId != null &&
        (selectedClient == null || item.clientId != selectedClient!.id)) {
      sb.write('[Other Client] ');
    }
    final brand = (item.brand ?? '').trim();
    if (brand.isNotEmpty) {
      sb.write('[$brand] ');
    }
    sb.write(item.name ?? '');
    final serial = (item.serialNumber ?? '').trim();
    if (serial.isNotEmpty) {
      sb.write(' • SN: $serial');
    }
    final location = (item.location?.toString() ?? '').trim();
    if (location.isNotEmpty) {
      sb.write(' ($location)');
    }
    return sb.toString();
  }

  final List<String> amcTypeList = [
    'Comprehensive (With Spares & Parts)',
    'Non-Comprehensive (Service Only)',
    'Labour-Only (Routine Inspection)',
  ];

  final List<String> frequencyList = [
    'Monthly (12 Services/Year)',
    'Quarterly (4 Services/Year)',
    'Half-Yearly (2 Services/Year)',
    'Yearly (1 Service/Year)',
  ];

  final List<String> paymentStatusList = [
    'Pending',
    'Partially-Paid',
    'Paid',
  ];

  final List<String> contractStatusList = [
    'Active',
    'Expired',
    'Cancelled',
  ];

  final List<int> quickDurationYears = [1, 2, 3, 4, 5];

  @override
  void dispose() {
    totalServicesController.dispose();
    totalAmountController.dispose();
    paidAmountController.dispose();
    termsController.dispose();
    super.dispose();
  }

  // Frequency મુજબ Total Preventive Services ઓટો-સેટ કરવાનું લોજિક
  void _updateServicesCount(String frequency) {
    final int years = selectedQuickYear ?? 1;
    int perYear = 1;
    if (frequency.startsWith('Monthly')) {
      perYear = 12;
    } else if (frequency.startsWith('Quarterly')) {
      perYear = 4;
    } else if (frequency.startsWith('Half-Yearly')) {
      perYear = 2;
    } else if (frequency.startsWith('Yearly')) {
      perYear = 1;
    }
    totalServicesController.text = (perYear * years).toString();
  }

  // Quick Duration (1 Year - 5 Years) પસંદ કરવા પર End Date ગણવાનું લોજિક
  void _applyQuickDuration(int years) {
    final DateTime baseStart = startDate ?? DateTime.now();
    setState(() {
      selectedQuickYear = years;
      startDate = baseStart;
      endDate = DateTime(
        baseStart.year + years,
        baseStart.month,
        baseStart.day,
      );
      if (selectedFrequency != null) {
        _updateServicesCount(selectedFrequency!);
      }
    });
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _pickDate({required bool isStart}) async {
    final DateTime initial = isStart
        ? (startDate ?? DateTime.now())
        : (endDate ?? startDate ?? DateTime.now());

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2040),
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

    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
          if (selectedQuickYear != null) {
            endDate = DateTime(
              picked.year + selectedQuickYear!,
              picked.month,
              picked.day,
            );
          }
        } else {
          endDate = picked;
          selectedQuickYear = null;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'amc_contracts'),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),
              CustomAppBar(
                title: widget.isEdit
                    ? 'Update AMC Contracts'
                    : 'Create AMC Contracts',
                isBack: true,
                isRightMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),
              SizedBox(height: 2.h),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Row(
                          children: [
                            Icon(
                              Icons.description_outlined,
                              size: 20.sp,
                              color: AppColors.textPrimary,
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              'Contract Information',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 2.h),

                        // Client *
                        Obx(() {
                          final clients =
                              _amcController.clientDropdownList.toList();
                          return CustomDropdown<client_modal.Users>(
                            label: 'Client',
                            hintText: 'Select Client',
                            prefixIcon: Icons.person_outline_rounded,
                            value: selectedClient,
                            items: clients,
                            itemLabel: (item) {
                              final name = item.name ?? '';
                              final phone = (item.phone ?? '').trim();
                              return phone.isNotEmpty ? '$name - $phone' : name;
                            },
                            isSearch: true,
                            searchHintText: 'Search client...',
                            onChanged: (val) {
                              setState(() {
                                selectedClient = val;
                              });
                            },
                            validator: (val) =>
                                val == null ? 'Please select a client' : null,
                          );
                        }),
                        SizedBox(height: 2.h),

                        // Equipment *
                        Obx(() {
                          final equipments =
                              _amcController.equipmentDropdownList.toList();
                          return CustomDropdown<equip_modal.Equipments>(
                            label: 'Equipment',
                            hintText: 'Select Equipment',
                            prefixIcon: Icons.inventory_2_outlined,
                            value: selectedEquipment,
                            items: equipments,
                            itemLabel: _formatEquipmentLabel,
                            isSearch: true,
                            searchHintText: 'Search equipment...',
                            onChanged: (val) {
                              setState(() {
                                selectedEquipment = val;
                              });
                            },
                            validator: (val) =>
                                val == null ? 'Please select equipment' : null,
                          );
                        }),
                        SizedBox(height: 2.h),

                        // AMC Type *
                        CustomDropdown<String>(
                          label: 'AMC Type',
                          hintText: 'Select AMC Type',
                          prefixIcon: Icons.verified_user_outlined,
                          value: selectedAmcType,
                          items: amcTypeList,
                          itemLabel: (item) => item,
                          isSearch: false,
                          onChanged: (val) {
                            setState(() {
                              selectedAmcType = val;
                            });
                          },
                          validator: (val) =>
                          val == null ? 'Please select AMC type' : null,
                        ),
                        SizedBox(height: 2.h),

                        // Service Frequency *
                        CustomDropdown<String>(
                          label: 'Service Frequency',
                          hintText: 'Select Frequency',
                          prefixIcon: Icons.repeat_rounded,
                          value: selectedFrequency,
                          items: frequencyList,
                          itemLabel: (item) => item,
                          isSearch: false,
                          onChanged: (val) {
                            setState(() {
                              selectedFrequency = val;
                              if (val != null) {
                                _updateServicesCount(val);
                              }
                            });
                          },
                          validator: (val) => val == null
                              ? 'Please select service frequency'
                              : null,
                        ),
                        SizedBox(height: 2.h),

                        // Total Preventive Services
                        CustomTextField(
                          label: 'Total Preventive Services',
                          hintText: '18',
                          prefixIcon: Icons.numbers,
                          controller: totalServicesController,
                          inputType: TextInputType.number,
                        ),
                        SizedBox(height: 2.h),


                        Obx(() {
                          final technicians = _techController.items.toList();
                          return CustomDropdown<tech_modal.Users>(
                            label: 'Assigned Technician',
                            hintText: 'Select Technician (Optional)',
                            prefixIcon: Icons.build_outlined,
                            value: selectedTechnician,
                            items: technicians,
                            itemLabel: (item) {
                              final phone = (item.phone ?? '').trim();
                              return phone.isNotEmpty
                                  ? '${item.name ?? ''} ($phone)'
                                  : (item.name ?? '');
                            },
                            isSearch: true,
                            searchHintText: 'Search technician...',
                            onChanged: (val) {
                              setState(() {
                                selectedTechnician = val;
                              });
                            },
                          );
                        }),
                        SizedBox(height: 2.8.h),


                        Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 19.sp,
                              color: AppColors.textPrimary,
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              'Duration & Amount',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 1.5.h),


                        Text(
                          'Quick Duration:',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontFamily: AppFonts.medium,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Wrap(
                          spacing: 2.w,
                          runSpacing: 1.h,
                          children: quickDurationYears.map((year) {
                            final bool isSelected = selectedQuickYear == year;
                            return GestureDetector(
                              onTap: () => _applyQuickDuration(year),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.2.w,
                                  vertical: 0.85.h,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.border,
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  year == 1 ? '1 Year' : '$year Years',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontFamily: isSelected
                                        ? AppFonts.semiBold
                                        : AppFonts.medium,
                                    color: isSelected
                                        ? AppColors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 2.h),


                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildDatePickerField(
                                label: 'Start Date',
                                selectedDate: startDate,
                                onTap: () => _pickDate(isStart: true),
                                validator: (val) =>
                                val == null ? 'Select start date' : null,
                              ),
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: _buildDatePickerField(
                                label: 'End Date',
                                selectedDate: endDate,
                                onTap: () => _pickDate(isStart: false),
                                validator: (val) {
                                  if (val == null) return 'Invalid date';
                                  if (startDate != null &&
                                      val.isBefore(startDate!)) {
                                    return 'Invalid date';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 2.h),


                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'Total Amount (₹)',
                                hintText: '50,000',
                                prefixIcon: Icons.currency_rupee_rounded,
                                controller: totalAmountController,
                                inputType: TextInputType.number,
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Enter amount';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: CustomTextField(
                                label: 'Paid Amount (₹)',
                                hintText: '0',
                                prefixIcon: Icons.account_balance_wallet_outlined,
                                controller: paidAmountController,
                                inputType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 2.h),


                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: CustomDropdown<String>(
                                label: 'Payment Status',
                                hintText: 'Pending',
                                prefixIcon: Icons.payments_outlined,
                                value: selectedPaymentStatus,
                                items: paymentStatusList,
                                itemLabel: (item) => item,
                                isSearch: false,
                                onChanged: (val) {
                                  setState(() {
                                    selectedPaymentStatus = val;
                                  });
                                },
                              ),
                            ),
                            if (widget.isEdit) ...[
                              SizedBox(width: 3.w),
                              Expanded(
                                child: CustomDropdown<String>(
                                  label: 'Contract Status',
                                  hintText: 'Active',
                                  prefixIcon: Icons.verified_outlined,
                                  value: selectedContractStatus,
                                  items: contractStatusList,
                                  itemLabel: (item) => item,
                                  isSearch: false,
                                  onChanged: (val) {
                                    setState(() {
                                      selectedContractStatus = val;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ],
                        ),
                        SizedBox(height: 2.h),

                        Obx(() {
                          final List<Map<String, dynamic>> rates = [
                            _noTaxOption,
                            ..._settingsController.taxRates,
                          ];
                          final currentVal = rates.firstWhere(
                            (r) => r['val'] == selectedTaxRate['val'],
                            orElse: () => _noTaxOption,
                          );
                          return CustomDropdown<Map<String, dynamic>>(
                            label: 'Tax Rate',
                            hintText: 'No Tax (0%)',
                            value: currentVal,
                            items: rates,
                            itemLabel: (item) =>
                                item['title']?.toString() ??
                                'GST ${item['val'] ?? ''}%',
                            isSearch: false,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  selectedTaxRate = val;
                                });
                              }
                            },
                          );
                        }),
                        SizedBox(height: 2.h),


                        CustomTextField(
                          label: 'Terms & Special Conditions',
                          hintText:
                          'e.g. Includes 2 wet services, parts charged separately, response time within 4 hours.',
                          controller: termsController,
                          prefixIcon: Icons.note_add,
                          maxLines: 3,
                        ),
                        SizedBox(height: 3.h),


                        Row(
                          children: [
                            Expanded(
                              child: CustomButton(
                                text: 'Cancel',
                                height: 5.6.h,
                                fontSize: 15.sp,
                                backgroundColor: AppColors.white,
                                isOutlined: true,
                                textColor: AppColors.primary,
                                width: 40.w,
                                onPressed: () {
                                  Get.back();
                                },
                              ),
                            ),
                            SizedBox(width: 3.w,),
                            Expanded(
                              child: CustomButton(
                                text: widget.isEdit
                                    ? 'Update AMC'
                                    : 'Create AMC',
                                height: 5.6.h,
                                fontSize: 15.sp,
                                width: 50.w,
                                onPressed: () {
                                  if (_formKey.currentState!.validate()) {
                                    if (widget.isEdit) {
                                      if (widget.amcId != null) {
                                        final String equipHsn =
                                            (selectedEquipment?.hsnCode ?? '')
                                                .trim();
                                        final String resolvedHsn =
                                            (_hsnCode ?? '').trim().isNotEmpty
                                                ? _hsnCode!.trim()
                                                : (equipHsn.isNotEmpty
                                                    ? equipHsn
                                                    : '9987');
                                        final num taxVal =
                                            (selectedTaxRate['val'] is num)
                                                ? selectedTaxRate['val'] as num
                                                : (num.tryParse(
                                                        '${selectedTaxRate['val'] ?? 0}',
                                                      ) ??
                                                      0);

                                        _amcController.updateAmc(
                                          id: widget.amcId!,
                                          contractNumber: _contractNumber,
                                          clientId:
                                              '${selectedClient?.id ?? ''}',
                                          equipmentId:
                                              '${selectedEquipment?.id ?? ''}',
                                          amcType: (selectedAmcType ??
                                                  'Comprehensive')
                                              .split(' ')
                                              .first,
                                          numberOfServices: int.tryParse(
                                                totalServicesController.text
                                                    .trim(),
                                              ) ??
                                              0,
                                          assignedTechnicianId:
                                              selectedTechnician?.id != null
                                                  ? '${selectedTechnician!.id}'
                                                  : null,
                                          startDate: startDate!,
                                          endDate: endDate!,
                                          serviceFrequency:
                                              (selectedFrequency ?? 'Quarterly')
                                                  .split(' ')
                                                  .first,
                                          totalAmount: num.tryParse(
                                                totalAmountController.text
                                                    .replaceAll(',', '')
                                                    .trim(),
                                              ) ??
                                              0,
                                          hsnCode: resolvedHsn,
                                          taxRate: taxVal,
                                          paidAmount: num.tryParse(
                                                paidAmountController.text
                                                    .replaceAll(',', '')
                                                    .trim(),
                                              ) ??
                                              0,
                                          paymentStatus:
                                              selectedPaymentStatus ??
                                              'Pending',
                                          status:
                                              selectedContractStatus ??
                                              'Active',
                                          terms: termsController.text,
                                        );
                                      }
                                    } else {
                                      final String equipHsn =
                                          (selectedEquipment?.hsnCode ?? '')
                                              .trim();
                                      final num taxVal =
                                          (selectedTaxRate['val'] is num)
                                              ? selectedTaxRate['val'] as num
                                              : (num.tryParse(
                                                      '${selectedTaxRate['val'] ?? 0}',
                                                    ) ??
                                                    0);

                                      _amcController.createAmc(
                                        clientId: '${selectedClient?.id ?? ''}',
                                        equipmentId:
                                            '${selectedEquipment?.id ?? ''}',
                                        amcType: (selectedAmcType ??
                                                'Comprehensive')
                                            .split(' ')
                                            .first,
                                        numberOfServices: int.tryParse(
                                              totalServicesController.text
                                                  .trim(),
                                            ) ??
                                            0,
                                        assignedTechnicianId:
                                            selectedTechnician?.id != null
                                                ? '${selectedTechnician!.id}'
                                                : null,
                                        startDate: startDate!,
                                        endDate: endDate!,
                                        serviceFrequency:
                                            (selectedFrequency ?? 'Quarterly')
                                                .split(' ')
                                                .first,
                                        totalAmount: num.tryParse(
                                              totalAmountController.text
                                                  .replaceAll(',', '')
                                                  .trim(),
                                            ) ??
                                            0,
                                        hsnCode: equipHsn.isNotEmpty
                                            ? equipHsn
                                            : '9987',
                                        taxRate: taxVal,
                                        paidAmount: num.tryParse(
                                              paidAmountController.text
                                                  .replaceAll(',', '')
                                                  .trim(),
                                            ) ??
                                            0,
                                        paymentStatus:
                                            selectedPaymentStatus ?? 'Pending',
                                        terms: termsController.text,
                                      );
                                    }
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

  // Date Picker Field Helper Widget (Validation & Error Border સાથે)
  Widget _buildDatePickerField({
    required String label,
    required DateTime? selectedDate,
    required VoidCallback onTap,
    required String? Function(DateTime?) validator,
  }) {
    return FormField<DateTime>(
      initialValue: selectedDate,
      validator: (_) => validator(selectedDate),
      builder: (FormFieldState<DateTime> fieldState) {
        final bool hasError = fieldState.hasError;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14.5.sp,
                fontFamily: AppFonts.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 1.2.h),
            GestureDetector(
              onTap: () async {
                await Future.sync(onTap);
                fieldState.didChange(selectedDate);
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 3.w,
                  vertical: 1.45.h,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: hasError ? AppColors.error : AppColors.border,
                    width: hasError ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 17.5.sp,
                      color: hasError ? AppColors.error : AppColors.primary,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        selectedDate != null
                            ? _formatDate(selectedDate)
                            : 'Select date',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontFamily: selectedDate != null
                              ? AppFonts.medium
                              : AppFonts.regular,
                          color: selectedDate != null
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (hasError) ...[
              SizedBox(height: 0.6.h),
              Padding(
                padding: EdgeInsets.only(left: 2.w),
                child: Text(
                  fieldState.errorText ?? '',
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    color: AppColors.error,
                    fontFamily: AppFonts.medium,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}