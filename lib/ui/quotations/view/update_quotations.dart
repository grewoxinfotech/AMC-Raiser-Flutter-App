import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/amc_contracts/controller/amc_contracts_controller.dart';
import 'package:raiser_amc/ui/clients/modal/clients_list_modal.dart'
as client_modal;
import 'package:raiser_amc/ui/equipment/controller/equipment_controller.dart';
import 'package:raiser_amc/ui/equipment/modal/equipment_list_modal.dart';
import 'package:raiser_amc/ui/quotations/controller/quotations_controller.dart';
import 'package:raiser_amc/ui/quotations/modal/quotation_details_modal.dart'
    as details_modal;
import 'package:raiser_amc/ui/settings/controller/settings_controller.dart';
import 'package:sizer/sizer.dart';

class UpdateQuotations extends StatefulWidget {
  final int? quotationId;
  const UpdateQuotations({super.key, this.quotationId});

  @override
  State<UpdateQuotations> createState() => _UpdateQuotationsState();
}

class _UpdateQuotationsState extends State<UpdateQuotations> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final QuotationsController quotationsController =
      Get.isRegistered<QuotationsController>()
          ? Get.find<QuotationsController>()
          : Get.put(QuotationsController());

  final AmcContractsController amcController =
  Get.isRegistered<AmcContractsController>()
      ? Get.find<AmcContractsController>()
      : Get.put(AmcContractsController());

  final EquipmentController equipmentController =
  Get.isRegistered<EquipmentController>()
      ? Get.find<EquipmentController>()
      : Get.put(EquipmentController());

  final SettingsController settingsController =
  Get.isRegistered<SettingsController>()
      ? Get.find<SettingsController>()
      : Get.put(SettingsController());

  final TextEditingController quotationNumberController =
  TextEditingController();
  final TextEditingController issueDateController = TextEditingController();
  final TextEditingController validUntilController = TextEditingController();

  // New / Walk-in Inquiry controllers
  final TextEditingController walkInNameController = TextEditingController();
  final TextEditingController walkInPhoneController = TextEditingController();
  final TextEditingController walkInEmailController = TextEditingController();
  final TextEditingController walkInStateController = TextEditingController();
  final TextEditingController walkInAddressController = TextEditingController();
  final TextEditingController walkInGstinController = TextEditingController();

  final TextEditingController customerNotesController = TextEditingController();
  final TextEditingController termsController = TextEditingController(
    text:
    '1. This quotation is valid for 15 days from the date of issue.\n2. GST / Taxes will be charged as applicable.\n3. Delivery & installation timelines will be confirmed upon order approval.',
  );
  final TextEditingController discountController = TextEditingController(
    text: '0',
  );

  String selectedQuotationType = 'Combined / Mixed';
  bool isRegisteredClient = true;
  String? selectedStatus = 'Draft';
  client_modal.Users? selectedClient;

  final List<String> statusList = const [
    'Draft',
    'Sent',
    'Approved',
    'Rejected',
    'Expired',
  ];

  late List<QuotedItemModel> quotedItems;

  List<Map<String, dynamic>> get _gstOptions {
    final List<Map<String, dynamic>> apiRates = settingsController.taxRates;
    final List<Map<String, dynamic>> options = [
      {'val': 0, 'title': 'No Tax (0%)'},
    ];
    if (apiRates.isNotEmpty) {
      for (final r in apiRates) {
        final num? val = num.tryParse(r['val']?.toString() ?? '');
        if (val != null && val != 0) {
          options.add({
            'val': val,
            'title': r['title']?.toString() ?? 'GST ${val.round()}%',
          });
        }
      }
    } else {
      options.addAll([
        {'val': 5, 'title': 'GST 5%'},
        {'val': 12, 'title': 'GST 12%'},
        {'val': 18, 'title': 'GST 18%'},
        {'val': 28, 'title': 'GST 28%'},
      ]);
    }
    return options;
  }

  @override
  void initState() {
    super.initState();

    final DateTime now = DateTime.now();
    issueDateController.text = DateFormat('dd-MM-yyyy').format(now);
    validUntilController.text = DateFormat(
      'dd-MM-yyyy',
    ).format(now.add(const Duration(days: 15)));
    quotationNumberController.text = 'QTN-${now.year}-0001';

    quotedItems = [
      QuotedItemModel(taxRate: 18),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final detailsFuture = widget.quotationId != null
          ? quotationsController.fetchQuotationDetails(widget.quotationId!)
          : Future<details_modal.Data?>.value(null);

      await Future.wait([
        amcController.fetchClientsForDropdown(),
        equipmentController.fetchEquipmentsForDropdown(),
        settingsController.getSettings(group: 'invoice'),
        detailsFuture,
      ]);

      final details_modal.Data? details = await detailsFuture;
      if (details != null && mounted) {
        _populateQuotationDetails(details);
      }
    });
  }

  String _formatApiDateToUi(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return DateFormat('dd-MM-yyyy').format(DateTime.now());
    }
    try {
      final dt = DateTime.parse(raw.trim()).toLocal();
      return DateFormat('dd-MM-yyyy').format(dt);
    } catch (_) {
      return DateFormat('dd-MM-yyyy').format(DateTime.now());
    }
  }

  String _cleanNumString(dynamic raw, {String fallback = '0'}) {
    final num? val = num.tryParse(raw?.toString() ?? '');
    if (val == null) return fallback;
    if (val == val.roundToDouble()) return val.round().toString();
    return val.toString();
  }

  void _populateQuotationDetails(details_modal.Data data) {
    if (data.quotationType != null &&
        [
          'AMC Quotation',
          'Equipment / Parts Quote',
          'Combined / Mixed',
        ].contains(data.quotationType)) {
      selectedQuotationType = data.quotationType!;
    }

    quotationNumberController.text = data.quotationNumber ?? '';
    if (data.status != null && statusList.contains(data.status)) {
      selectedStatus = data.status;
    }
    issueDateController.text = _formatApiDateToUi(data.issueDate);
    validUntilController.text = _formatApiDateToUi(data.validUntil);

    final int? parsedClientId = int.tryParse(data.clientId?.toString() ?? '');
    if (parsedClientId != null) {
      isRegisteredClient = true;
      client_modal.Users? matchedClient =
          amcController.clientDropdownList.firstWhereOrNull(
        (c) => c.id == parsedClientId,
      );
      if (matchedClient == null && data.client is Map) {
        matchedClient = client_modal.Users.fromJson(
          Map<String, dynamic>.from(data.client as Map),
        );
        amcController.clientDropdownList.add(matchedClient);
      }
      selectedClient = matchedClient;
    } else {
      isRegisteredClient = false;
      selectedClient = null;
      walkInNameController.text = data.customerName ?? '';
      walkInPhoneController.text = data.customerPhone ?? '';
      walkInEmailController.text = data.customerEmail ?? '';
      walkInAddressController.text = data.customerAddress ?? '';
      walkInStateController.text = data.customerState ?? '';
      walkInGstinController.text = data.customerGstNumber ?? '';
    }

    for (final item in quotedItems) {
      item.dispose();
    }
    if ((data.items ?? []).isNotEmpty) {
      quotedItems = data.items!.map((it) {
        final int? eqId = int.tryParse((it.equipmentId ?? '').trim());
        final Equipments? matchedPreset = eqId != null
            ? equipmentController.equipmentDropdownList.firstWhereOrNull(
                (e) => e.id == eqId,
              )
            : null;
        return QuotedItemModel(
          selectedPreset: matchedPreset,
          taxRate: (it.taxRate ?? 0).toDouble(),
          description: it.description ?? '',
          hsnCode: (it.hsnCode ?? '').trim().isNotEmpty
              ? it.hsnCode!.trim()
              : '9987',
          qty: _cleanNumString(it.quantity, fallback: '1'),
          price: _cleanNumString(it.unitPrice, fallback: '0'),
        );
      }).toList();
    } else {
      quotedItems = [QuotedItemModel(taxRate: 18)];
    }

    discountController.text = _cleanNumString(data.discount);
    customerNotesController.text = data.notes ?? '';
    if ((data.terms ?? '').trim().isNotEmpty) {
      termsController.text = data.terms!;
    }

    setState(() {});
  }

  @override
  void dispose() {
    quotationNumberController.dispose();
    issueDateController.dispose();
    validUntilController.dispose();
    walkInNameController.dispose();
    walkInPhoneController.dispose();
    walkInEmailController.dispose();
    walkInStateController.dispose();
    walkInAddressController.dispose();
    walkInGstinController.dispose();
    customerNotesController.dispose();
    termsController.dispose();
    discountController.dispose();
    for (final item in quotedItems) {
      item.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate({
    required TextEditingController controller,
    DateTime? minDate,
  }) async {
    DateTime initialDate = DateTime.now();
    try {
      if (controller.text.trim().isNotEmpty) {
        initialDate = DateFormat('dd-MM-yyyy').parse(controller.text.trim());
      }
    } catch (_) {}

    final DateTime firstDate = minDate ?? DateTime(2020);
    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2035),
    );

    if (picked != null && mounted) {
      setState(() {
        controller.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  double get totalQty {
    double sum = 0;
    for (final item in quotedItems) {
      sum += double.tryParse(item.qtyController.text.trim()) ?? 0;
    }
    return sum;
  }

  double get subTotalAmount {
    double sum = 0;
    for (final item in quotedItems) {
      sum += item.total;
    }
    return sum;
  }

  double get discountAmount {
    final double disc = double.tryParse(discountController.text.trim()) ?? 0;
    return disc > subTotalAmount ? subTotalAmount : (disc < 0 ? 0 : disc);
  }

  double get taxAmount {
    final double sub = subTotalAmount;
    if (sub <= 0) return 0;
    final double taxableAmount = sub - discountAmount;
    double itemTaxSum = 0;
    for (final item in quotedItems) {
      itemTaxSum += (item.total * item.taxRate) / 100;
    }
    return itemTaxSum * (taxableAmount / sub);
  }

  double get grandTotalAmount {
    return (subTotalAmount - discountAmount) + taxAmount;
  }

  String _formatCurrency(double amount) {
    final int intVal = amount.round();
    final String str = intVal.toString();
    if (str.length <= 3) return '₹$str';
    final String lastThree = str.substring(str.length - 3);
    final String rest = str.substring(0, str.length - 3);
    final RegExp reg = RegExp(r'\B(?=(\d{2})+(?!\d))');
    return '₹${rest.replaceAll(reg, ',')},$lastThree';
  }

  String _formatCleanQty(double qty) {
    return qty == qty.roundToDouble() ? qty.round().toString() : qty.toString();
  }

  void _addQuotedItem() {
    setState(() {
      quotedItems.add(QuotedItemModel(taxRate: 18));
    });
  }

  void _removeQuotedItem(int index) {
    if (quotedItems.length <= 1) return;
    setState(() {
      quotedItems[index].dispose();
      quotedItems.removeAt(index);
    });
  }

  void _applyEquipmentPreset(QuotedItemModel item, Equipments? eq) {
    setState(() {
      item.selectedPreset = eq;
      if (eq != null) {
        final String name = (eq.name ?? '').trim();
        final String brand = (eq.brand ?? '').trim();
        final String model = (eq.modelNumber ?? '').trim();
        final String serial = (eq.serialNumber ?? '').trim();
        final List<String> parts = [
          if (name.isNotEmpty) name,
          if (brand.isNotEmpty || model.isNotEmpty)
            [brand, model].where((e) => e.isNotEmpty).join(' '),
        ];
        String desc = parts.join(' - ');
        if (serial.isNotEmpty) {
          desc = '$desc [S/N: $serial]';
        }
        item.descController.text = desc;
        item.hsnController.text = (eq.hsnCode ?? '').trim().isNotEmpty
            ? eq.hsnCode!.trim()
            : '9987';
        final num? eqPrice = num.tryParse(eq.price?.toString() ?? '');
        item.priceController.text = eqPrice != null
            ? (eqPrice == eqPrice.roundToDouble()
            ? eqPrice.round().toString()
            : eqPrice.toString())
            : '0';
        final num? eqTax = num.tryParse(eq.taxRate?.toString() ?? '');
        if (eqTax != null) {
          item.taxRate = eqTax.toDouble();
        }
      }
    });
  }

  num _cleanNum(double value) {
    return value == value.roundToDouble()
        ? value.round()
        : double.parse(value.toStringAsFixed(2));
  }

  String _formatApiDate(String text) {
    try {
      if (text.trim().isNotEmpty) {
        final dt = DateFormat('dd-MM-yyyy').parse(text.trim());
        return DateFormat('yyyy-MM-dd').format(dt);
      }
    } catch (_) {}
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  Future<void> _submitUpdateQuotation() async {
    if (quotationsController.isUpdating.value) return;

    if (widget.quotationId == null) {
      AppSnackbar.show(
        title: 'Error',
        message: 'Quotation ID is missing.',
        isSuccess: false,
      );
      return;
    }

    final String quotationNumber = quotationNumberController.text.trim();
    if (quotationNumber.isEmpty) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'Please enter quotation number.',
        isSuccess: false,
      );
      return;
    }

    int? clientId;
    String customerName = '';
    String customerPhone = '';
    String customerEmail = '';
    String customerAddress = '';
    String customerState = '';
    String customerGstNumber = '';

    if (isRegisteredClient) {
      if (selectedClient == null || selectedClient!.id == null) {
        AppSnackbar.show(
          title: 'Validation Error',
          message: 'Please select a registered client.',
          isSuccess: false,
        );
        return;
      }
      clientId = selectedClient!.id;
      customerName = selectedClient!.name ?? '';
      customerPhone = selectedClient!.phone ?? '';
      customerEmail = selectedClient!.email ?? '';
      customerAddress = [
        selectedClient!.street,
        selectedClient!.city,
        selectedClient!.state,
        selectedClient!.postalCode,
      ]
          .where((e) => e != null && e.trim().isNotEmpty)
          .join(', ');
      customerState = selectedClient!.state ?? '';
      customerGstNumber = selectedClient!.gstNumber?.toString() ?? '';
    } else {
      if (walkInNameController.text.trim().isEmpty) {
        AppSnackbar.show(
          title: 'Validation Error',
          message: 'Please enter customer / company name.',
          isSuccess: false,
        );
        return;
      }
      clientId = null;
      customerName = walkInNameController.text.trim();
      customerPhone = walkInPhoneController.text.trim();
      customerEmail = walkInEmailController.text.trim();
      customerAddress = walkInAddressController.text.trim();
      customerState = walkInStateController.text.trim();
      customerGstNumber = walkInGstinController.text.trim();
    }

    for (int i = 0; i < quotedItems.length; i++) {
      final item = quotedItems[i];
      if (item.descController.text.trim().isEmpty) {
        AppSnackbar.show(
          title: 'Validation Error',
          message: 'Please enter description for item ${i + 1}.',
          isSuccess: false,
        );
        return;
      }
      final double q = double.tryParse(item.qtyController.text.trim()) ?? 0;
      if (q <= 0) {
        AppSnackbar.show(
          title: 'Validation Error',
          message: 'Quantity must be greater than 0 for item ${i + 1}.',
          isSuccess: false,
        );
        return;
      }
    }

    final List<Map<String, dynamic>> itemsPayload = quotedItems.map((item) {
      final double qty = double.tryParse(item.qtyController.text.trim()) ?? 1;
      final double price =
          double.tryParse(item.priceController.text.trim()) ?? 0;
      return <String, dynamic>{
        'equipmentId': item.selectedPreset?.id != null
            ? item.selectedPreset!.id.toString()
            : '',
        'description': item.descController.text.trim(),
        'hsnCode': item.hsnController.text.trim().isEmpty
            ? '9987'
            : item.hsnController.text.trim(),
        'taxRate': _cleanNum(item.taxRate),
        'quantity': _cleanNum(qty),
        'unitPrice': _cleanNum(price),
      };
    }).toList();

    final double taxableAmount = subTotalAmount - discountAmount;
    final double effectiveTaxRate = taxableAmount > 0 && taxAmount > 0
        ? (taxAmount * 100) / taxableAmount
        : 0;

    await quotationsController.updateQuotation(
      quotationId: widget.quotationId!,
      quotationType: selectedQuotationType,
      quotationNumber: quotationNumber,
      clientId: clientId,
      customerName: customerName,
      customerPhone: customerPhone,
      customerEmail: customerEmail,
      customerAddress: customerAddress,
      customerState: customerState,
      customerGstNumber: customerGstNumber,
      items: itemsPayload,
      subtotal: _cleanNum(subTotalAmount),
      discount: _cleanNum(discountAmount),
      taxRate: _cleanNum(effectiveTaxRate),
      taxAmount: _cleanNum(taxAmount),
      amount: _cleanNum(grandTotalAmount),
      issueDate: _formatApiDate(issueDateController.text),
      validUntil: _formatApiDate(validUntilController.text),
      status: selectedStatus ?? 'Draft',
      notes: customerNotesController.text,
      terms: termsController.text,
    );
  }

  Widget _buildCardContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border.withOpacity(0.85),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildQuotationTypeCard({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final bool isSelected = selectedQuotationType == title;
    return InkWell(
      onTap: () {
        setState(() {
          selectedQuotationType = title;
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 3.5.w, vertical: 1.5.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primarySurface.withOpacity(0.65)
              : AppColors.surfaceSecondary,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 4.5.h,
              width: 4.5.h,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
              ),
              child: Icon(
                icon,
                size: 18.sp,
                color: isSelected ? AppColors.white : AppColors.textSecondary,
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontFamily: AppFonts.bold,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 0.2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontFamily: AppFonts.regular,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClientModeToggle() {
    return Container(
      padding: EdgeInsets.all(1.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                setState(() {
                  isRegisteredClient = true;
                });
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 1.1.h, horizontal: 2.w),
                decoration: BoxDecoration(
                  color: isRegisteredClient
                      ? AppColors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isRegisteredClient
                      ? [
                    BoxShadow(
                      color: AppColors.black.withOpacity(0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 16.sp,
                      color: isRegisteredClient
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    SizedBox(width: 1.5.w),
                    Flexible(
                      child: Text(
                        'Registered Client',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontFamily: isRegisteredClient
                              ? AppFonts.bold
                              : AppFonts.medium,
                          color: isRegisteredClient
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () {
                setState(() {
                  isRegisteredClient = false;
                });
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 1.1.h, horizontal: 2.w),
                decoration: BoxDecoration(
                  color: !isRegisteredClient
                      ? AppColors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: !isRegisteredClient
                      ? [
                    BoxShadow(
                      color: AppColors.black.withOpacity(0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.person_add_outlined,
                      size: 16.sp,
                      color: !isRegisteredClient
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    SizedBox(width: 1.5.w),
                    Flexible(
                      child: Text(
                        'New / Walk-in Inquiry',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontFamily: !isRegisteredClient
                              ? AppFonts.bold
                              : AppFonts.medium,
                          color: !isRegisteredClient
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuotedItemCard({
    required int index,
    required QuotedItemModel item,
  }) {
    final bool canDelete = quotedItems.length > 1;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(2.5.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Item Header
          Row(
            children: [
              Expanded(
                child: Text(
                  'Item #${index + 1}',
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontFamily: AppFonts.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),

              // Add Item Button - Every Card
              InkWell(
                onTap: _addQuotedItem,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 9.w,
                  width: 9.w,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.add_rounded,
                      color: AppColors.white,
                      size: 20.sp,
                    ),
                  ),
                ),
              ),

              // Delete Button - When More Than One Item
              if (canDelete) ...[
                SizedBox(width: 2.w),
                InkWell(
                  onTap: () => _removeQuotedItem(index),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 9.w,
                    width: 9.w,
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.danger,
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.white,
                        size: 18.sp,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),

          SizedBox(height: 1.2.h),

          // Description
          CustomTextField(
            label: 'Description',
            hintText: 'Product or service description...',
            prefixIcon: Icons.description_outlined,
            controller: item.descController,
          ),

          SizedBox(height: 1.5.h),

          // Catalog Preset
          Obx(() {
            final eqList =
            equipmentController.equipmentDropdownList.toList();

            return CustomDropdown<Equipments>(
              label: 'Catalog Preset (Optional)',
              hintText: 'Pick preset',
              value: item.selectedPreset,
              items: eqList,
              itemLabel: (eq) {
                final String name = (eq.name ?? '-').trim();

                final num? p = num.tryParse(
                  eq.price?.toString() ?? '',
                );

                final String priceStr = p != null
                    ? _formatCurrency(p.toDouble())
                    : '₹0';

                return '$name ($priceStr)';
              },
              isSearch: true,
              searchHintText: 'Search catalog preset...',
              onChanged: (eq) => _applyEquipmentPreset(item, eq),
            );
          }),

          SizedBox(height: 1.5.h),

          // HSN/SAC & Qty
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'HSN/SAC',
                  hintText: '9987',
                  prefixIcon: Icons.tag_outlined,
                  controller: item.hsnController,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: CustomTextField(
                  label: 'Qty',
                  hintText: '1',
                  prefixIcon: Icons.numbers,
                  controller: item.qtyController,
                  inputType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),

          SizedBox(height: 1.5.h),

          // Price & GST
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'Price (₹)',
                  hintText: '0',
                  prefixIcon: Icons.currency_rupee,
                  controller: item.priceController,
                  inputType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Obx(() {
                  final options = _gstOptions;

                  final current = options.firstWhereOrNull(
                        (o) =>
                    num.tryParse(
                      o['val']?.toString() ?? '',
                    )?.toDouble() ==
                        item.taxRate,
                  );

                  return CustomDropdown<Map<String, dynamic>>(
                    label: 'GST (%)',
                    hintText: 'Select GST',
                    value: current ?? options.first,
                    items: options,
                    itemLabel: (o) =>
                    o['title']?.toString() ?? 'No Tax (0%)',
                    isSearch: false,
                    onChanged: (val) {
                      setState(() {
                        item.taxRate = num.tryParse(
                          val?['val']?.toString() ?? '0',
                        )?.toDouble() ??
                            0;
                      });
                    },
                  );
                }),
              ),
            ],
          ),

          SizedBox(height: 1.4.h),

          // Row Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Row Total',
                style: TextStyle(
                  fontSize: 13.sp,
                  fontFamily: AppFonts.medium,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                _formatCurrency(item.total),
                style: TextStyle(
                  fontSize: 15.5.sp,
                  fontFamily: AppFonts.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: CustomSideDrawer(activeMenuId: 'quotations'),
      body: Column(
        children: [
          SizedBox(height: 6.h),

          CustomAppBar(
            title: 'Update Quotation',
            isBack: true,
            isRightMenu: true,
            onMenuTap: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ).paddingSymmetric(horizontal: 4.w),

          SizedBox(height: 1.5.h),

          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. SELECT QUOTATION TYPE
                  _buildCardContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SELECT QUOTATION TYPE',
                          style: TextStyle(
                            fontSize: 14.5.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 1.5.h),
                        _buildQuotationTypeCard(
                          title: 'AMC Quotation',
                          subtitle: 'Maintenance contract & service quote',
                          icon: Icons.verified_user_outlined,
                        ),
                        SizedBox(height: 1.2.h),
                        _buildQuotationTypeCard(
                          title: 'Equipment / Parts Quote',
                          subtitle:
                          'Products, equipment, spare parts & hardware',
                          icon: Icons.inventory_2_outlined,
                        ),
                        SizedBox(height: 1.2.h),
                        _buildQuotationTypeCard(
                          title: 'Combined / Mixed',
                          subtitle: 'AMC contract + products, parts & labour',
                          icon: Icons.layers_outlined,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 2.h),

                  // 2. Quotation & Customer Details
                  _buildCardContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.description_outlined,
                              size: 18.sp,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 2.w),
                            Expanded(
                              child: Text(
                                'Quotation & Customer Details',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontFamily: AppFonts.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 1.5.h),

                        _buildClientModeToggle(),

                        SizedBox(height: 1.8.h),

                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'Quotation Number',
                                hintText: 'QTN-2026-0001',
                                prefixIcon: Icons.confirmation_number_outlined,
                                controller: quotationNumberController,
                              ),
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: CustomDropdown<String>(
                                label: 'Status',
                                hintText: 'Select status',
                                value: selectedStatus,
                                items: statusList,
                                itemLabel: (s) => s,
                                isSearch: false,
                                onChanged: (val) {
                                  setState(() {
                                    selectedStatus = val;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 1.6.h),

                        Row(
                          children: [
                            Expanded(
                              child: CustomTextField(
                                label: 'Issue Date',
                                hintText: 'dd-MM-yyyy',
                                prefixIcon: Icons.calendar_today_outlined,
                                controller: issueDateController,
                                isReadOnly: true,
                                onTap: () => _pickDate(
                                  controller: issueDateController,
                                ),
                              ),
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              child: CustomTextField(
                                label: 'Valid Until',
                                hintText: 'dd-MM-yyyy',
                                prefixIcon: Icons.calendar_today_outlined,
                                controller: validUntilController,
                                isReadOnly: true,
                                onTap: () => _pickDate(
                                  controller: validUntilController,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 1.8.h),

                        if (isRegisteredClient) ...[
                          Obx(() {
                            final clients =
                            amcController.clientDropdownList.toList();
                            return CustomDropdown<client_modal.Users>(
                              label: 'Select Registered Client',
                              hintText: 'Choose Client',
                              value: selectedClient,
                              items: clients,
                              itemLabel: (c) {
                                final String phone = (c.phone ?? '').trim();
                                return phone.isNotEmpty
                                    ? '${c.name ?? '-'} ($phone)'
                                    : (c.name ?? '-');
                              },
                              isSearch: true,
                              searchHintText: 'Search client...',
                              onChanged: (val) {
                                setState(() {
                                  selectedClient = val;
                                });
                              },
                            );
                          }),

                          if (selectedClient != null) ...[
                            SizedBox(height: 1.4.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(3.2.w),
                              decoration: BoxDecoration(
                                color: AppColors.primarySurface.withOpacity(
                                  0.45,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.primary.withOpacity(0.22),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedClient!.name ?? '-',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 0.4.h),
                                  Text(
                                    [
                                      if ((selectedClient!.phone ?? '')
                                          .isNotEmpty)
                                        selectedClient!.phone!,
                                      if ((selectedClient!.email ?? '')
                                          .isNotEmpty)
                                        selectedClient!.email!,
                                    ].join('  •  '),
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  if ((selectedClient!.street ?? '').isNotEmpty ||
                                      (selectedClient!.city ?? '').isNotEmpty)
                                    Padding(
                                      padding: EdgeInsets.only(top: 0.3.h),
                                      child: Text(
                                        [
                                          selectedClient!.street,
                                          selectedClient!.city,
                                          selectedClient!.state,
                                        ]
                                            .where(
                                              (e) =>
                                          e != null &&
                                              e.trim().isNotEmpty,
                                        )
                                            .join(', '),
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontFamily: AppFonts.regular,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ] else ...[
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(1.w),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.white,
                              ),
                            ),
                            child: Column(
                              children: [
                                CustomTextField(
                                  label: 'Customer / Company Name',
                                  hintText: 'Enter prospect name',
                                  prefixIcon: Icons.business_outlined,
                                  controller: walkInNameController,
                                ),
                                SizedBox(height: 1.5.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'Phone Number',
                                        hintText: '+91',
                                        prefixIcon: Icons.phone_outlined,
                                        controller: walkInPhoneController,
                                        inputType: TextInputType.phone,
                                      ),
                                    ),
                                    SizedBox(width: 3.w),
                                    Expanded(
                                      child: CustomTextField(
                                        label: 'State (for GST)',
                                        hintText: 'e.g. Gujarat',
                                        prefixIcon: Icons.map_outlined,
                                        controller: walkInStateController,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 1.5.h),
                                CustomTextField(
                                  label: 'Email Address',
                                  hintText: 'customer@email.com',
                                  prefixIcon: Icons.email_outlined,
                                  controller: walkInEmailController,
                                  inputType: TextInputType.emailAddress,
                                ),
                                SizedBox(height: 1.5.h),
                                CustomTextField(
                                  label: 'Address',
                                  hintText: 'Street, City, Postal Code',
                                  prefixIcon: Icons.location_on_outlined,
                                  controller: walkInAddressController,
                                ),
                                SizedBox(height: 1.5.h),
                                CustomTextField(
                                  label: 'GSTIN / Tax Number',
                                  hintText: 'E.G. 24ABCDE1234F1Z5',
                                  prefixIcon: Icons.receipt_long_outlined,
                                  controller: walkInGstinController,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(height: 2.h),

                  // 3. Quoted Items
                  _buildCardContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Quoted Items',
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 0.3.h),
                                  Text(
                                    'Select from catalog or type any custom product/service description.',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 2.w),
                            InkWell(
                              onTap: _addQuotedItem,
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.w,
                                  vertical: 1.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.primary,
                                    width: 1.2,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.add,
                                      size: 16.sp,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(width: 1.w),
                                    Text(
                                      'Add Item',
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 1.8.h),

                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: quotedItems.length,
                          separatorBuilder: (_, __) => SizedBox(height: 1.5.h),
                          itemBuilder: (context, index) {
                            return _buildQuotedItemCard(
                              index: index,
                              item: quotedItems[index],
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 2.h),

                  // 4. Notes, Terms & Summary
                  _buildCardContainer(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomTextField(
                          label: 'Customer Notes',
                          hintText: 'Scope of work, remarks...',
                          prefixIcon: Icons.note_alt_outlined,
                          controller: customerNotesController,
                          maxLines: 3,
                        ),

                        SizedBox(height: 1.8.h),

                        CustomTextField(
                          label: 'Terms & Conditions',
                          hintText: 'Enter terms & conditions...',
                          prefixIcon: Icons.gavel_outlined,
                          controller: termsController,
                          maxLines: 4,
                        ),

                        SizedBox(height: 2.h),

                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(3.5.w),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSecondary,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total Qty:',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontFamily: AppFonts.medium,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    _formatCleanQty(totalQty),
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 1.h),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Subtotal:',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontFamily: AppFonts.medium,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    _formatCurrency(subTotalAmount),
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 1.h),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Discount (₹):',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontFamily: AppFonts.medium,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(
                                    width: 30.w,
                                    child: CustomTextField(
                                      label: '',
                                      hintText: '0',
                                      prefixIcon: Icons.currency_rupee,
                                      controller: discountController,
                                      inputType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      onChanged: (_) => setState(() {}),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 1.h),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Tax / GST:',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontFamily: AppFonts.medium,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    _formatCurrency(taxAmount),
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 1.2.h),
                                child: Divider(
                                  height: 1,
                                  color: AppColors.border,
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Grand Total:',
                                    style: TextStyle(
                                      fontSize: 15.5.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    _formatCurrency(grandTotalAmount),
                                    style: TextStyle(
                                      fontSize: 17.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 2.5.h),

                  // 5. Action Buttons
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: CustomButton(
                          text: 'Cancel',
                          height: 5.8.h,
                          fontSize: 14.5.sp,
                          isOutlined: true,
                          onPressed: () => Get.back(),
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        flex: 4,
                        child: CustomButton(
                          text: 'Update Quotation',
                          icon: Icons.save_outlined,
                          iconAtStart: true,
                          height: 5.8.h,
                          fontSize: 14.5.sp,
                          onPressed: _submitUpdateQuotation,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 3.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class QuotedItemModel {
  Equipments? selectedPreset;
  double taxRate;
  final TextEditingController descController;
  final TextEditingController hsnController;
  final TextEditingController qtyController;
  final TextEditingController priceController;

  QuotedItemModel({
    this.selectedPreset,
    this.taxRate = 18,
    String description = '',
    String hsnCode = '9987',
    String qty = '1',
    String price = '0',
  }) : descController = TextEditingController(text: description),
        hsnController = TextEditingController(text: hsnCode),
        qtyController = TextEditingController(text: qty),
        priceController = TextEditingController(text: price);

  double get total {
    final double q = double.tryParse(qtyController.text.trim()) ?? 0;
    final double p = double.tryParse(priceController.text.trim()) ?? 0;
    return q * p;
  }

  void dispose() {
    descController.dispose();
    hsnController.dispose();
    qtyController.dispose();
    priceController.dispose();
  }
}
