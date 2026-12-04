import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/api_services/const.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/amc_contracts/controller/amc_contracts_controller.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/amc_contracts_modal.dart';
import 'package:raiser_amc/ui/clients/modal/clients_list_modal.dart'
    as client_modal;
import 'package:raiser_amc/ui/equipment/controller/equipment_controller.dart';
import 'package:raiser_amc/ui/equipment/modal/equipment_list_modal.dart';
import 'package:raiser_amc/ui/invoices/controller/invoice_controller.dart';
import 'package:raiser_amc/ui/invoices/modal/invoice_details_modal.dart'
    as details_modal;
import 'package:raiser_amc/ui/settings/controller/settings_controller.dart';
import 'package:sizer/sizer.dart';
import 'package:intl/intl.dart';

class UpdateInvoice extends StatefulWidget {
  final int? invoiceId;
  const UpdateInvoice({super.key, this.invoiceId});

  @override
  State<UpdateInvoice> createState() => _UpdateInvoiceState();
}

class _UpdateInvoiceState extends State<UpdateInvoice> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final InvoiceController invoiceController =
      Get.isRegistered<InvoiceController>()
          ? Get.find<InvoiceController>()
          : Get.put(InvoiceController());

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

  final TextEditingController invoiceNumberController =
      TextEditingController();

  final TextEditingController issueDateController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();
  final TextEditingController customerNotesController = TextEditingController();
  final TextEditingController termsController = TextEditingController(
    text:
    '1. Payment is due within 15 days of invoice date.\n2. In case of delayed payment, standard interest may apply.\n3. Goods or services once billed are subject to local jurisdiction.',
  );
  final TextEditingController discountController =
      TextEditingController(text: '0');
  final TextEditingController advancePaidController =
      TextEditingController(text: '0');
  final TextEditingController paymentReceivedDateController =
      TextEditingController();

  final Amcs _noneContract = Amcs(
    id: -1,
    contractNumber: '-- None / Standalone Service --',
  );

  String selectedBillingType = 'AMC Billing';
  String selectedBillingSchedule = 'Full Contract (100%)';
  String selectedSplitMode = 'None';
  final List<PaymentScheduleItemModel> paymentScheduleItems = [];
  client_modal.Users? selectedClient;
  Amcs? selectedContract;
  String? selectedStatus = 'Unpaid (Pending Payment)';
  String? selectedPaymentMethod = 'UPI / QR Code';

  final List<String> paymentMethodList = [
    'UPI / QR Code',
    'Bank Transfer (NEFT / RTGS / IMPS)',
    'Cheque',
    'Cash',
    'Credit Card',
    'Debit Card',
    'Other',
  ];

  late List<BillableItemModel> billableItems;
  String? selectedTaxRate;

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
    final today = DateFormat('dd-MM-yyyy').format(now);

    issueDateController.text = today;
    dueDateController.text = today;
    paymentReceivedDateController.text = today;
    invoiceNumberController.text = _generateNextInvoiceNumber(year: now.year);

    selectedContract = _noneContract;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      amcController.amcsByClientDropdownList.clear();
      final detailsFuture = widget.invoiceId != null
          ? invoiceController.fetchInvoiceDetails(widget.invoiceId!)
          : Future<details_modal.Data?>.value(null);

      await Future.wait([
        amcController.fetchClientsForDropdown(),
        equipmentController.fetchEquipmentsForDropdown(),
        settingsController.getSettings(group: 'invoice'),
        detailsFuture,
      ]);

      final details_modal.Data? details = await detailsFuture;
      if (details != null && mounted) {
        await _populateInvoiceDetails(details);
        return;
      }

      if (invoiceController.items.isEmpty) {
        await invoiceController.loadInitial();
        if (mounted) {
          final int targetYear = issueDateController.text.isNotEmpty
              ? DateFormat('dd-MM-yyyy').parse(issueDateController.text).year
              : DateTime.now().year;
          invoiceNumberController.text = _generateNextInvoiceNumber(
            year: targetYear,
          );
        }
      }
    });

    billableItems = [
      BillableItemModel(),
    ];
  }

  String _formatApiDateToUi(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return DateFormat('dd-MM-yyyy').format(DateTime.now());
    }
    try {
      final DateTime parsed = DateTime.parse(raw.trim()).toLocal();
      return DateFormat('dd-MM-yyyy').format(parsed);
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

  String _mapStatusToUi(String? apiStatus) {
    switch ((apiStatus ?? '').trim()) {
      case 'Paid':
        return 'Paid (Payment Received)';
      case 'Partially Paid':
        return 'Partially Paid (Advance / Partial)';
      default:
        return 'Unpaid (Pending Payment)';
    }
  }

  String _mapPaymentMethodToUi(String? apiMethod) {
    switch ((apiMethod ?? '').trim()) {
      case 'UPI':
        return 'UPI / QR Code';
      case 'Bank Transfer':
        return 'Bank Transfer (NEFT / RTGS / IMPS)';
      default:
        if (apiMethod != null && paymentMethodList.contains(apiMethod.trim())) {
          return apiMethod.trim();
        }
        return 'UPI / QR Code';
    }
  }

  Future<void> _populateInvoiceDetails(details_modal.Data data) async {
    if (data.invoiceType != null &&
        [
          'AMC Billing',
          'Equipment / Parts Sale',
          'Combined / Mixed',
        ].contains(data.invoiceType)) {
      selectedBillingType = data.invoiceType!;
    }

    invoiceNumberController.text = data.invoiceNumber ?? '';
    issueDateController.text = _formatApiDateToUi(data.issueDate);
    dueDateController.text = _formatApiDateToUi(data.dueDate);

    // Client
    client_modal.Users? matchedClient;
    if (data.clientId != null) {
      matchedClient = amcController.clientDropdownList.firstWhereOrNull(
        (c) => c.id == data.clientId,
      );
    }
    if (matchedClient == null && data.client != null) {
      matchedClient = client_modal.Users(
        id: data.client!.id,
        name: data.client!.name,
        businessName: data.client!.businessName,
        email: data.client!.email,
        phone: data.client!.phone,
        alternatePhone: data.client!.alternatePhone,
        street: data.client!.street,
        landmark: data.client!.landmark,
        city: data.client!.city,
        state: data.client!.state,
        postalCode: data.client!.postalCode,
        country: data.client!.country,
        gstNumber: data.client!.gstNumber,
      );
      amcController.clientDropdownList.add(matchedClient);
    }
    selectedClient = matchedClient;

    // Load client AMCs and match selectedContract
    if (selectedClient?.id != null) {
      await amcController.fetchAmcsForClientDropdown(
        clientId: selectedClient!.id!,
      );
    }
    if (!mounted) return;

    if (data.amcId != null) {
      Amcs? matchedAmc = amcController.amcsByClientDropdownList.firstWhereOrNull(
        (a) => a.id == data.amcId,
      );
      if (matchedAmc == null && data.amc != null) {
        matchedAmc = Amcs(
          id: data.amc!.id,
          contractNumber: data.amc!.contractNumber,
          clientId: data.amc!.clientId,
          equipmentId: data.amc!.equipmentId,
          amcType: data.amc!.amcType,
          numberOfServices: data.amc!.numberOfServices,
          assignedTechnicianId: data.amc!.assignedTechnicianId,
          startDate: data.amc!.startDate,
          endDate: data.amc!.endDate,
          serviceFrequency: data.amc!.serviceFrequency,
          totalAmount: data.amc!.totalAmount,
          hsnCode: data.amc!.hsnCode,
          taxRate: data.amc!.taxRate,
          paidAmount: data.amc!.paidAmount,
          paymentStatus: data.amc!.paymentStatus,
          status: data.amc!.status,
          terms: data.amc!.terms,
        );
        amcController.amcsByClientDropdownList.add(matchedAmc);
      }
      selectedContract = matchedAmc ?? _noneContract;
    } else {
      selectedContract = _noneContract;
    }

    // Status & Payment Details
    selectedStatus = _mapStatusToUi(data.status);
    advancePaidController.text = _cleanNumString(data.paidAmount);
    selectedPaymentMethod = _mapPaymentMethodToUi(data.paymentMethod);
    paymentReceivedDateController.text =
        (data.paymentDate ?? '').trim().isNotEmpty
            ? _formatApiDateToUi(data.paymentDate)
            : issueDateController.text;

    // Billable Items
    for (final item in billableItems) {
      item.dispose();
    }
    if ((data.items ?? []).isNotEmpty) {
      billableItems = data.items!.map((it) {
        return BillableItemModel(
          equipmentId: int.tryParse((it.equipmentId ?? '').trim()),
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
      billableItems = [BillableItemModel()];
    }

    // Payment Schedule
    for (final p in paymentScheduleItems) {
      p.dispose();
    }
    paymentScheduleItems.clear();
    if ((data.paymentSchedule ?? []).isNotEmpty) {
      for (final p in data.paymentSchedule!) {
        paymentScheduleItems.add(
          PaymentScheduleItemModel(
            label: (p.label ?? '').trim().isNotEmpty
                ? p.label!.trim()
                : 'Part ${p.partNo ?? paymentScheduleItems.length + 1}',
            dueDate: _formatApiDateToUi(p.dueDate),
            amount: _cleanNumString(p.amount, fallback: '0'),
          ),
        );
      }
      if (paymentScheduleItems.length == 2) {
        selectedSplitMode = '2 Parts';
      } else if (paymentScheduleItems.length == 3) {
        selectedSplitMode = '3 Parts';
      } else if (paymentScheduleItems.length == 4) {
        selectedSplitMode = '4 Parts';
      } else {
        selectedSplitMode = 'Custom';
      }
    } else {
      selectedSplitMode = 'None';
    }

    // Discount, Tax, Notes & Terms
    discountController.text = _cleanNumString(data.discount);
    final num? topTax = num.tryParse(data.taxRate?.toString() ?? '');
    if (topTax != null && topTax > 0) {
      final matchedGst = _gstOptions.firstWhereOrNull(
        (o) => num.tryParse(o['val']?.toString() ?? '') == topTax,
      );
      selectedTaxRate = matchedGst?['title']?.toString();
    } else {
      selectedTaxRate = null;
    }

    customerNotesController.text = data.notes ?? '';
    if ((data.terms ?? '').trim().isNotEmpty) {
      termsController.text = data.terms!;
    }

    setState(() {});
  }

  String _generateNextInvoiceNumber({required int year}) {
    final existing = invoiceController.items.isNotEmpty
        ? invoiceController.items
        : (invoiceListModal?.data?.invoices ?? []);

    int maxSeq = 0;
    final RegExp pattern = RegExp(r'^INV-(\d{4})-(\d+)$');

    for (final inv in existing) {
      final String num = (inv.invoiceNumber ?? '').trim();
      final Match? match = pattern.firstMatch(num);
      if (match != null && match.group(1) == year.toString()) {
        final int? seq = int.tryParse(match.group(2) ?? '');
        if (seq != null && seq > maxSeq) {
          maxSeq = seq;
        }
      }
    }

    final String nextSeq = (maxSeq + 1).toString().padLeft(4, '0');
    return 'INV-$year-$nextSeq';
  }

  @override
  void dispose() {
    invoiceNumberController.dispose();
    issueDateController.dispose();
    dueDateController.dispose();
    customerNotesController.dispose();
    termsController.dispose();
    discountController.dispose();
    advancePaidController.dispose();
    paymentReceivedDateController.dispose();

    for (var item in billableItems) {
      item.dispose();
    }
    for (var part in paymentScheduleItems) {
      part.dispose();
    }

    super.dispose();
  }

  // Issue Date Picker
  Future<void> _selectIssueDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        issueDateController.text =
            DateFormat('dd-MM-yyyy').format(pickedDate);
        invoiceNumberController.text = _generateNextInvoiceNumber(
          year: pickedDate.year,
        );

        if (dueDateController.text.isNotEmpty) {
          final dueDate =
              DateFormat('dd-MM-yyyy').parse(dueDateController.text);

          if (dueDate.isBefore(pickedDate)) {
            dueDateController.text =
                DateFormat('dd-MM-yyyy').format(pickedDate);
          }
        }
      });
    }
  }

  // Due Date Picker
  Future<void> _selectDueDate() async {
    DateTime initialDate = DateTime.now();

    if (issueDateController.text.isNotEmpty) {
      initialDate =
          DateFormat('dd-MM-yyyy').parse(issueDateController.text);
    }

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: initialDate,
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        dueDateController.text =
            DateFormat('dd-MM-yyyy').format(pickedDate);
      });
    }
  }

  Future<void> _selectPaymentReceivedDate() async {
    DateTime initialDate = DateTime.now();
    if (paymentReceivedDateController.text.isNotEmpty) {
      initialDate = DateFormat('dd-MM-yyyy')
          .parse(paymentReceivedDateController.text);
    }
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      setState(() {
        paymentReceivedDateController.text =
            DateFormat('dd-MM-yyyy').format(pickedDate);
      });
    }
  }

  double get remainingBalanceDue {
    final double paid = double.tryParse(advancePaidController.text.trim()) ?? 0;
    final double rem = grandTotalAmount - paid;
    return rem < 0 ? 0 : rem;
  }

  double get scheduledTotalAmount {
    double sum = 0;
    for (final part in paymentScheduleItems) {
      sum += part.amount;
    }
    return sum;
  }

  void _clearPaymentSchedule() {
    for (final part in paymentScheduleItems) {
      part.dispose();
    }
    paymentScheduleItems.clear();
    selectedSplitMode = 'None';
  }

  void _splitPaymentSchedule(int partsCount) {
    for (final part in paymentScheduleItems) {
      part.dispose();
    }
    paymentScheduleItems.clear();

    DateTime baseDate = DateTime.now();
    if (issueDateController.text.isNotEmpty) {
      try {
        baseDate = DateFormat('dd-MM-yyyy').parse(issueDateController.text);
      } catch (_) {}
    }

    final int totalRounded = remainingBalanceDue.round();
    final int baseAmt = partsCount > 0 ? totalRounded ~/ partsCount : 0;
    final int remainder = totalRounded - (baseAmt * partsCount);

    for (int i = 0; i < partsCount; i++) {
      final int amt = i == partsCount - 1 ? baseAmt + remainder : baseAmt;
      final DateTime partDate = baseDate.add(Duration(days: i * 15));
      paymentScheduleItems.add(
        PaymentScheduleItemModel(
          label: 'Part ${i + 1}',
          dueDate: DateFormat('dd-MM-yyyy').format(partDate),
          amount: amt.toString(),
        ),
      );
    }

    selectedSplitMode = '$partsCount Parts';
  }

  void _equalSplitExistingParts() {
    if (paymentScheduleItems.isEmpty) return;
    final int count = paymentScheduleItems.length;
    final int totalRounded = remainingBalanceDue.round();
    final int baseAmt = totalRounded ~/ count;
    final int remainder = totalRounded - (baseAmt * count);

    for (int i = 0; i < count; i++) {
      final int amt = i == count - 1 ? baseAmt + remainder : baseAmt;
      paymentScheduleItems[i].amountController.text = amt.toString();
    }
  }

  void _reSplitIfAutoMode() {
    if (selectedSplitMode == '2 Parts' ||
        selectedSplitMode == '3 Parts' ||
        selectedSplitMode == '4 Parts') {
      _equalSplitExistingParts();
    }
  }

  void _addPaymentSchedulePart() {
    final String defaultDue = dueDateController.text.isNotEmpty
        ? dueDateController.text
        : issueDateController.text;
    paymentScheduleItems.add(
      PaymentScheduleItemModel(
        label: 'Part ${paymentScheduleItems.length + 1}',
        dueDate: defaultDue,
        amount: '0',
      ),
    );
    selectedSplitMode = 'Custom';
  }

  Future<void> _selectPartDueDate(PaymentScheduleItemModel part) async {
    DateTime initialDate = DateTime.now();
    if (part.dueDateController.text.isNotEmpty) {
      try {
        initialDate = DateFormat('dd-MM-yyyy').parse(part.dueDateController.text);
      } catch (_) {}
    }
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        part.dueDateController.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  // Add Billable Item
  void _addBillableItem() {
    setState(() {
      billableItems.add(BillableItemModel());
    });
  }

  // Remove Billable Item
  void _removeBillableItem(int index) {
    if (billableItems.length <= 1) return;

    setState(() {
      billableItems[index].dispose();
      billableItems.removeAt(index);
    });
  }

  // Subtotal Calculation
  double get subTotalAmount {
    double sum = 0;
    for (var item in billableItems) {
      sum += item.total;
    }
    return sum;
  }

  // 2. Discount Calculation
  double get discountAmount {
    final double disc = double.tryParse(discountController.text.trim()) ?? 0;
    return disc > subTotalAmount ? subTotalAmount : (disc < 0 ? 0 : disc);
  }

  // 3. Tax Percentage
  double get taxPercentage {
    if (selectedTaxRate == null || selectedTaxRate == 'No Tax (0%)') return 0;
    final matched = _gstOptions.firstWhereOrNull(
      (o) => o['title']?.toString() == selectedTaxRate,
    );
    if (matched != null) {
      return double.tryParse(matched['val']?.toString() ?? '0') ?? 0;
    }
    return 0;
  }

  // 4. Tax Amount Calculation
  double get taxAmount {
    final double sub = subTotalAmount;
    if (sub <= 0) return 0;
    final double taxableAmount = sub - discountAmount;
    if (selectedTaxRate != null) {
      return (taxableAmount * taxPercentage) / 100;
    }
    double itemTaxSum = 0;
    for (final item in billableItems) {
      itemTaxSum += (item.total * item.taxRate) / 100;
    }
    return itemTaxSum * (taxableAmount / sub);
  }

  // 5. Grand Total Calculation
  double get grandTotalAmount {
    return (subTotalAmount - discountAmount) + taxAmount;
  }

  DateTime _parseUiDate(String text) {
    try {
      if (text.trim().isNotEmpty) {
        return DateFormat('dd-MM-yyyy').parse(text.trim());
      }
    } catch (_) {}
    return DateTime.now();
  }

  String _mapApiStatus() {
    if (selectedStatus == 'Paid (Payment Received)') return 'Paid';
    if (selectedStatus == 'Partially Paid (Advance / Partial)') {
      return 'Partially Paid';
    }
    return 'Unpaid';
  }

  String _mapApiPaymentMethod(String? method) {
    switch (method) {
      case 'UPI / QR Code':
        return 'UPI';
      case 'Bank Transfer (NEFT / RTGS / IMPS)':
        return 'Bank Transfer';
      default:
        return method ?? 'UPI';
    }
  }

  num _cleanNum(double value) {
    return value == value.roundToDouble()
        ? value.round()
        : double.parse(value.toStringAsFixed(2));
  }

  Future<void> _submitUpdateInvoice() async {
    if (invoiceController.isUpdating.value) return;

    if (widget.invoiceId == null) {
      AppSnackbar.show(
        title: 'Error',
        message: 'Invoice ID is missing.',
        isSuccess: false,
      );
      return;
    }

    final String invoiceNumber = invoiceNumberController.text.trim();
    if (invoiceNumber.isEmpty) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'Please enter an invoice number.',
        isSuccess: false,
      );
      return;
    }

    if (selectedClient == null || selectedClient!.id == null) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'Please select a client.',
        isSuccess: false,
      );
      return;
    }

    if (billableItems.isEmpty) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'Please add at least one billable item.',
        isSuccess: false,
      );
      return;
    }

    for (int i = 0; i < billableItems.length; i++) {
      final item = billableItems[i];
      if (item.descController.text.trim().isEmpty) {
        AppSnackbar.show(
          title: 'Validation Error',
          message: 'Please enter description/equipment for item ${i + 1}.',
          isSuccess: false,
        );
        return;
      }
      final double qty = double.tryParse(item.qtyController.text.trim()) ?? 0;
      if (qty <= 0) {
        AppSnackbar.show(
          title: 'Validation Error',
          message: 'Quantity must be greater than 0 for item ${i + 1}.',
          isSuccess: false,
        );
        return;
      }
    }

    final String apiStatus = _mapApiStatus();
    final double grandTotal = grandTotalAmount;
    num paidAmount = 0;
    String? paymentMethod;
    DateTime? paymentDate;

    if (apiStatus == 'Paid') {
      paidAmount = _cleanNum(grandTotal);
      paymentMethod = _mapApiPaymentMethod(selectedPaymentMethod);
      paymentDate = _parseUiDate(paymentReceivedDateController.text);
    } else if (apiStatus == 'Partially Paid') {
      final double adv =
          double.tryParse(advancePaidController.text.trim()) ?? 0;
      if (adv <= 0) {
        AppSnackbar.show(
          title: 'Validation Error',
          message: 'Please enter an advance / paid amount greater than 0.',
          isSuccess: false,
        );
        return;
      }
      if (adv > grandTotal) {
        AppSnackbar.show(
          title: 'Validation Error',
          message: 'Advance amount cannot exceed grand total.',
          isSuccess: false,
        );
        return;
      }
      paidAmount = _cleanNum(adv);
      paymentMethod = _mapApiPaymentMethod(selectedPaymentMethod);
      paymentDate = _parseUiDate(paymentReceivedDateController.text);
    }

    final int? amcId =
        selectedBillingType != 'Equipment / Parts Sale' &&
                selectedContract != null &&
                (selectedContract!.id ?? -1) > 0
            ? selectedContract!.id
            : null;

    final List<Map<String, dynamic>> itemsPayload = billableItems.map((item) {
      final double qty = double.tryParse(item.qtyController.text.trim()) ?? 1;
      final double price =
          double.tryParse(item.priceController.text.trim()) ?? 0;
      return <String, dynamic>{
        'equipmentId':
            item.equipmentId != null ? item.equipmentId.toString() : '',
        'description': item.descController.text.trim(),
        'hsnCode': item.hsnController.text.trim().isEmpty
            ? '9987'
            : item.hsnController.text.trim(),
        'taxRate': _cleanNum(item.taxRate),
        'quantity': _cleanNum(qty),
        'unitPrice': _cleanNum(price),
      };
    }).toList();

    final List<Map<String, dynamic>> schedulePayload =
        paymentScheduleItems.asMap().entries.map((entry) {
      final int idx = entry.key;
      final p = entry.value;
      final DateTime partDue = _parseUiDate(p.dueDateController.text);
      return <String, dynamic>{
        'partNo': idx + 1,
        'label': p.labelController.text.trim().isEmpty
            ? 'Part ${idx + 1}'
            : p.labelController.text.trim(),
        'dueDate': DateFormat('yyyy-MM-dd').format(partDue),
        'amount': _cleanNum(p.amount),
      };
    }).toList();

    final double taxableAmount = subTotalAmount - discountAmount;
    final double effectiveTaxRate = selectedTaxRate != null
        ? taxPercentage
        : (taxableAmount > 0 && taxAmount > 0
            ? (taxAmount * 100) / taxableAmount
            : 0);

    await invoiceController.updateInvoice(
      invoiceId: widget.invoiceId!,
      invoiceNumber: invoiceNumber,
      invoiceType: selectedBillingType,
      clientId: selectedClient!.id.toString(),
      amcId: amcId,
      status: apiStatus,
      issueDate: _parseUiDate(issueDateController.text),
      dueDate: _parseUiDate(dueDateController.text),
      items: itemsPayload,
      paymentSchedule: schedulePayload,
      subtotal: _cleanNum(subTotalAmount),
      discount: _cleanNum(discountAmount),
      taxRate: _cleanNum(effectiveTaxRate),
      taxAmount: _cleanNum(taxAmount),
      amount: _cleanNum(grandTotal),
      paidAmount: paidAmount,
      paymentMethod: paymentMethod,
      paymentDate: paymentDate,
      notes: customerNotesController.text,
      terms: termsController.text,
    );
  }

  // Currency Format
  String _formatCurrency(double amount) {
    final int intVal = amount.round();
    final String str = intVal.toString();

    if (str.length <= 3) return '₹$str';

    final String lastThree = str.substring(str.length - 3);
    final String rest = str.substring(0, str.length - 3);

    final RegExp reg = RegExp(r'\B(?=(\d{2})+(?!\d))');

    return '₹${rest.replaceAll(reg, ',')},$lastThree';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: CustomSideDrawer(activeMenuId: 'invoices'),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),

              CustomAppBar(
                title: 'Update Invoice',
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
                    children: [
                      // SELECT INVOICE BILLING TYPE
                      Container(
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SELECT INVOICE BILLING TYPE',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.textPrimary,
                                letterSpacing: 0.4,
                              ),
                            ),
                            SizedBox(height: 1.4.h),
                            _buildBillingTypeTile(
                              title: 'AMC Billing',
                              subtitle:
                                  'Contract & installment maintenance billing',
                              icon: Icons.verified_user_outlined,
                            ),
                            SizedBox(height: 1.h),
                            _buildBillingTypeTile(
                              title: 'Equipment / Parts Sale',
                              subtitle:
                                  'Products, equipment, spare parts & hardware sales',
                              icon: Icons.inventory_2_outlined,
                            ),
                            SizedBox(height: 1.h),
                            _buildBillingTypeTile(
                              title: 'Combined / Mixed',
                              subtitle:
                                  'AMC contract + extra spare parts & labour',
                              icon: Icons.layers_outlined,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // INVOICE DETAILS CONTAINER
                      Container(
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.description_outlined,
                                  size: 20.sp,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'Invoice Details',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 2.h),

                            CustomTextField(
                              label: 'Invoice Number',
                              hintText: 'INV-2026-0004',
                              controller: invoiceNumberController,
                              prefixIcon: Icons.receipt_long_rounded,
                            ),

                            SizedBox(height: 0.6.h),

                            Text(
                              'Custom numbering for GST compliance (unique per company).',
                              style: TextStyle(
                                fontSize: 13.sp,
                                height: 1.3,
                                fontFamily: AppFonts.regular,
                                color: AppColors.textSecondary,
                              ),
                            ),

                            SizedBox(height: 2.h),

                            Obx(() {
                              final clients =
                                  amcController.clientDropdownList.toList();
                              return CustomDropdown<client_modal.Users>(
                                label: 'Client',
                                hintText: 'Select Client',
                                value: selectedClient,
                                items: clients,
                                itemLabel: (item) {
                                  final name = item.name ?? '-';
                                  final phone = (item.phone ?? '').trim();
                                  return phone.isNotEmpty
                                      ? '$name ($phone)'
                                      : name;
                                },
                                isSearch: true,
                                onChanged: (val) async {
                                  setState(() {
                                    selectedClient = val;
                                    selectedContract = _noneContract;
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
                              );
                            }),

                            if (selectedClient != null) ...[
                              SizedBox(height: 1.4.h),

                              // Client Information Card
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.5.w,
                                  vertical: 1.4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySurface.withOpacity(
                                    0.6,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.primary.withOpacity(0.15),
                                    width: 1,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.person_outline_rounded,
                                          size: 16.5.sp,
                                          color: AppColors.primary,
                                        ),
                                        SizedBox(width: 1.5.w),
                                        Expanded(
                                          child: Text(
                                            selectedClient!.name ?? '-',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontFamily: AppFonts.medium,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 2.w),
                                        Icon(
                                          Icons.call_outlined,
                                          size: 15.5.sp,
                                          color: AppColors.primary,
                                        ),
                                        SizedBox(width: 1.w),
                                        Text(
                                          (selectedClient!.phone ?? '')
                                                  .trim()
                                                  .isNotEmpty
                                              ? selectedClient!.phone!
                                              : '-',
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 0.9.h),

                                    Row(
                                      children: [
                                        Icon(
                                          Icons.mail_outline_rounded,
                                          size: 18.sp,
                                          color: AppColors.primary,
                                        ),
                                        SizedBox(width: 1.5.w),
                                        Expanded(
                                          child: Text(
                                            (selectedClient!.email ?? '')
                                                    .trim()
                                                    .isNotEmpty
                                                ? selectedClient!.email!
                                                : '-',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontFamily: AppFonts.regular,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 0.9.h),

                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.location_on_outlined,
                                          size: 18.sp,
                                          color: AppColors.primary,
                                        ),
                                        SizedBox(width: 1.5.w),
                                        Expanded(
                                          child: Text(
                                            () {
                                              final addr = [
                                                selectedClient!.street,
                                                selectedClient!.landmark,
                                                selectedClient!.city,
                                                selectedClient!.state,
                                                selectedClient!.postalCode,
                                              ]
                                                  .where(
                                                    (e) =>
                                                        e != null &&
                                                        e.trim().isNotEmpty,
                                                  )
                                                  .map((e) => e!.trim())
                                                  .join(', ');
                                              return addr.isNotEmpty
                                                  ? addr
                                                  : '-';
                                            }(),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              height: 1.3,
                                              fontFamily: AppFonts.regular,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            if (selectedBillingType !=
                                'Equipment / Parts Sale') ...[
                              SizedBox(height: 2.h),

                              Obx(() {
                                final List<Amcs> contractItems = [
                                  _noneContract,
                                  ...amcController.amcsByClientDropdownList,
                                ];
                                if (selectedContract == null ||
                                    !contractItems.any(
                                      (c) => c.id == selectedContract!.id,
                                    )) {
                                  selectedContract = _noneContract;
                                }
                                final bool isLoading =
                                    amcController.isAmcsByClientLoading.value;
                                return CustomDropdown<Amcs>(
                                  label: selectedBillingType == 'AMC Billing'
                                      ? 'AMC Contract'
                                      : 'Link to AMC Contract (Optional)',
                                  hintText: isLoading
                                      ? 'Loading AMC Contracts...'
                                      : '-- None / Standalone Service --',
                                  value: selectedContract,
                                  items: contractItems,
                                  itemLabel: (item) {
                                    if (item.id == -1) {
                                      return '-- None / Standalone Service --';
                                    }
                                    final contractNo =
                                        item.contractNumber ?? '-';
                                    final equipName =
                                        (item.equipment?.name ?? '').trim();
                                    final double totalAmt =
                                        double.tryParse(
                                          item.totalAmount ?? '0',
                                        ) ??
                                        0;
                                    final String amtStr =
                                        _formatCurrency(totalAmt);
                                    return equipName.isNotEmpty
                                        ? '$contractNo ($equipName) - $amtStr'
                                        : '$contractNo - $amtStr';
                                  },
                                  isSearch: true,
                                  onChanged: (val) {
                                    setState(() {
                                      selectedContract = val;
                                      if (val != null && val.id != -1) {
                                        final String freq =
                                            (val.serviceFrequency ?? '')
                                                .toLowerCase();
                                        if (freq.contains('month')) {
                                          selectedBillingSchedule = 'Monthly';
                                        } else if (freq.contains('quarter')) {
                                          selectedBillingSchedule =
                                              'Quarterly (25%)';
                                        } else if (freq.contains('half')) {
                                          selectedBillingSchedule =
                                              'Half-Yearly (50%)';
                                        } else {
                                          selectedBillingSchedule =
                                              'Full Contract (100%)';
                                        }
                                        _applyContractToBillableItem();
                                      }
                                    });
                                  },
                                );
                              }),
                            ],

                            SizedBox(height: 2.h),

                            CustomDropdown<String>(
                              label: 'Status',
                              hintText: 'Select Status',
                              value: selectedStatus,
                              items: const [
                                'Unpaid (Pending Payment)',
                                'Partially Paid (Advance / Partial)',
                                'Paid (Payment Received)',
                                'Overdue',
                                'Cancelled',
                              ],
                              itemLabel: (item) => item,
                              isSearch: false,
                              onChanged: (val) {
                                setState(() {
                                  selectedStatus = val;
                                });
                              },
                            ),

                            SizedBox(height: 2.h),

                            Row(
                              children: [
                                Expanded(
                                  child: CustomTextField(
                                    label: 'Issue Date',
                                    hintText: 'Select Issue Date',
                                    prefixIcon: Icons.date_range,
                                    controller: issueDateController,
                                    isReadOnly: true,
                                    onTap: _selectIssueDate,
                                  ),
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child: CustomTextField(
                                    label: 'Due Date',
                                    hintText: 'Select Due Date',
                                    prefixIcon: Icons.date_range,
                                    controller: dueDateController,
                                    isReadOnly: true,
                                    onTap: _selectDueDate,
                                  ),
                                ),
                              ],
                            ),

                            if (selectedStatus ==
                                'Partially Paid (Advance / Partial)') ...[
                              SizedBox(height: 2.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(3.5.w),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withOpacity(
                                    0.55,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.primary.withOpacity(0.35),
                                    width: 1,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.credit_card_outlined,
                                                size: 20.sp,
                                                color: AppColors.primary,
                                              ),
                                              SizedBox(width: 1.5.w),
                                              Flexible(
                                                child: Text(
                                                  'Advance / Partial Payment Details',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 13.5.sp,
                                                    fontFamily: AppFonts.bold,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 2.w),

                                      ],
                                    ),
                                    SizedBox(height: 1.5.h),
                                    CustomTextField(
                                      label: 'Advance / Paid Amount (₹)',
                                      hintText: '0',
                                      prefixIcon: Icons.currency_rupee_rounded,
                                      controller: advancePaidController,
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return 'Please enter the advance/paid amount';
                                        }
                                        return null;
                                      },
                                      inputType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      onChanged: (_) => setState(() {
                                        _reSplitIfAutoMode();
                                      }),
                                    ),
                                    SizedBox(height: 1.5.h),
                                    CustomDropdown<String>(
                                      label: 'Payment Method',
                                      hintText: 'Select Payment Method',
                                      value: selectedPaymentMethod,
                                      items: paymentMethodList,
                                      itemLabel: (item) => item,
                                      isSearch: false,
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return 'Please select a payment method';
                                        }
                                        return null;
                                      },
                                      onChanged: (val) {
                                        setState(() {
                                          selectedPaymentMethod = val;
                                        });
                                      },
                                    ),
                                    SizedBox(height: 1.5.h),
                                    CustomTextField(
                                      label: 'Payment Received Date',
                                      hintText: 'Select Payment Date',
                                      prefixIcon: Icons.date_range,
                                      controller: paymentReceivedDateController,
                                      isReadOnly: true,
                                      onTap: _selectPaymentReceivedDate,
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return 'Please select a payment date';
                                        }
                                        return null;
                                      },
                                    ),
                                    SizedBox(height: 1.h,),

                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 2.5.w,
                                        vertical: 0.45.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.warningSurface,
                                        borderRadius: BorderRadius.circular(
                                          8,
                                        ),
                                        border: Border.all(
                                          color: AppColors.warning
                                              .withOpacity(0.35),
                                        ),
                                      ),
                                      child: Text(
                                        'Remaining Balance Due: ${_formatCurrency(remainingBalanceDue)}',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontFamily: AppFonts.semiBold,
                                          color: AppColors.warning,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ] else if (selectedStatus ==
                                'Paid (Payment Received)') ...[
                              SizedBox(height: 2.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(3.5.w),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withOpacity(
                                    0.55,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.primary.withOpacity(0.35),
                                    width: 1,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.credit_card_outlined,
                                          size: 17.sp,
                                          color: AppColors.success,
                                        ),
                                        SizedBox(width: 1.5.w),
                                        Text(
                                          'Payment Received Details',
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 1.5.h),
                                    CustomDropdown<String>(
                                      label: 'Payment Method',
                                      hintText: 'Select Payment Method',
                                      value: selectedPaymentMethod,
                                      items: paymentMethodList,
                                      itemLabel: (item) => item,
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return 'Please select a payment method';
                                        }
                                        return null;
                                      },
                                      isSearch: false,
                                      onChanged: (val) {
                                        setState(() {
                                          selectedPaymentMethod = val;
                                        });
                                      },
                                    ),
                                    SizedBox(height: 1.5.h),
                                    CustomTextField(
                                      label: 'Payment Received Date',
                                      hintText: 'Select Payment Date',
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return 'Please select a payment date';
                                        }
                                        return null;
                                      },
                                      prefixIcon: Icons.date_range,
                                      controller: paymentReceivedDateController,
                                      isReadOnly: true,
                                      onTap: _selectPaymentReceivedDate,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      if (selectedBillingType != 'Equipment / Parts Sale' &&
                          selectedContract != null &&
                          selectedContract!.id != -1) ...[
                        SizedBox(height: 2.h),
                        Container(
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'AMC Billing Schedule',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontFamily: AppFonts.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 0.4.h),
                              Text(
                                'Choose whether to bill full contract amount or a periodic installment.',
                                style: TextStyle(
                                  fontSize: 12.8.sp,
                                  fontFamily: AppFonts.regular,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              SizedBox(height: 1.4.h),
                              Wrap(
                                spacing: 2.w,
                                runSpacing: 1.h,
                                children: [
                                  'Full Contract (100%)',
                                  'Half-Yearly (50%)',
                                  'Quarterly (25%)',
                                  'Monthly',
                                ].map((schedule) {
                                  final bool active =
                                      selectedBillingSchedule == schedule;
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        selectedBillingSchedule = schedule;
                                        _applyContractToBillableItem();
                                      });
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 3.w,
                                        vertical: 0.85.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? AppColors.primary
                                            : AppColors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: active
                                              ? AppColors.primary
                                              : AppColors.border,
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        schedule,
                                        style: TextStyle(
                                          fontSize: 12.5.sp,
                                          fontFamily: active
                                              ? AppFonts.bold
                                              : AppFonts.medium,
                                          color: active
                                              ? AppColors.white
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ],

                      SizedBox(height: 2.h),

                      // BILLABLE ITEMS CONTAINER
                      Container(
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.receipt_long_outlined,
                                      size: 20.sp,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(width: 2.w),
                                    Text(
                                      'Billable Items',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),

                                InkWell(
                                  onTap: _addBillableItem,
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.w,
                                      vertical: 0.85.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius:
                                          BorderRadius.circular(10),
                                      border: Border.all(
                                        color: AppColors.border,
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.add_rounded,
                                          size: 16.5.sp,
                                          color: AppColors.white,
                                        ),
                                        SizedBox(width: 1.w),
                                        Text(
                                          'Add Item',
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontFamily: AppFonts.semiBold,
                                            color: AppColors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 0.8.h),

                            Text(
                              'Select equipment or item from dropdown to automatically fill price.',
                              style: TextStyle(
                                fontSize: 14.sp,
                                height: 1.35,
                                fontFamily: AppFonts.regular,
                                color: AppColors.textSecondary,
                              ),
                            ),

                            SizedBox(height: 2.h),

                            // Dynamic Billable Items List
                            ...List.generate(billableItems.length, (index) {
                              final item = billableItems[index];

                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: index == billableItems.length - 1
                                      ? 0
                                      : 1.8.h,
                                ),
                                child: _buildBillableItemCard(
                                  index: index,
                                  item: item,
                                ),
                              );
                            }),

                            SizedBox(height: 2.h),

                            // Subtotal Card
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 3.5.w,
                                vertical: 1.3.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primarySurface.withOpacity(0.75),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.primary.withOpacity(0.20),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.12),
                                    blurRadius: 12,
                                    spreadRadius: 1,
                                    offset: const Offset(0, 5),
                                  ),
                                  BoxShadow(
                                    color: AppColors.white.withOpacity(0.9),
                                    blurRadius: 5,
                                    spreadRadius: 0,
                                    offset: const Offset(0, -2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Items Subtotal (${billableItems.length} ${billableItems.length == 1 ? 'Item' : 'Items'})',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    _formatCurrency(subTotalAmount),
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      _buildPaymentScheduleCard(),

                      SizedBox(height: 2.h,),

                      Container(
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomTextField(
                              label: 'Customer Notes',
                              hintText:
                              'Special instructions, scope of service, remarks...',
                              controller: customerNotesController,
                              maxLines: 3,
                              prefixIcon: Icons.note_add,
                            ),
                            SizedBox(height: 2.h),
                            CustomTextField(
                              label: 'Terms & Conditions',
                              hintText: 'Enter terms and conditions...',
                              controller: termsController,
                              prefixIcon: Icons.note_alt,
                              maxLines: 4,
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),
                      Container(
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
                        child: Column(
                          children: [
                            // Subtotal Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Subtotal',
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontFamily: AppFonts.medium,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  _formatCurrency(subTotalAmount),
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.6.h),

                            // Discount (₹) Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Discount (₹)',
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontFamily: AppFonts.medium,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Container(
                                  width: 34.w,
                                  height: 44,
                                  padding:
                                  EdgeInsets.symmetric(horizontal: 3.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.border,
                                      width: 1,
                                    ),
                                  ),
                                  child: TextField(
                                    controller: discountController,
                                    keyboardType:
                                    const TextInputType.numberWithOptions(
                                        decimal: true),
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      fontSize: 14.5.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                    onChanged: (_) => setState(() {}),
                                    decoration: const InputDecoration(
                                      isDense: true,
                                      contentPadding:
                                      EdgeInsets.symmetric(vertical: 10),
                                      border: InputBorder.none,
                                      hintText: '0',
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.6.h),

                            // Tax Rate Dropdown Row

                            SizedBox(height: 1.6.h),

                            // Tax Amount Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Tax Amount',
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontFamily: AppFonts.medium,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  _formatCurrency(taxAmount),
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),

                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 1.6.h),
                              child: Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.border,
                              ),
                            ),

                            // Grand Total Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Grand Total',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                Text(
                                  _formatCurrency(grandTotalAmount),
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 3.h),

                      // Submit / Create Invoice Button
                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              text: "Cancel",
                              backgroundColor: AppColors.white,
                              isOutlined: true,
                              height: 6.h,
                              fontSize: 15.sp,
                              onPressed: () => Get.back(),
                            ),
                          ),

                          SizedBox(width: 3.w,),
                          Expanded(
                            child: CustomButton(
                              text: 'Update Invoice',
                              height: 6.h,
                              fontSize: 15.sp,
                              onPressed: _submitUpdateInvoice,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ).paddingSymmetric(
            horizontal: 4.w,
            vertical: 1.h,
          ),
        ],
      ),
    );
  }

  // Billable Item Card
  Widget _buildBillableItemCard({
    required int index,
    required BillableItemModel item,
  }) {
    final bool canDelete = billableItems.length > 1;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(2.5.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Description / Equipment Picker
          Text(
            'Description / Equipment *',
            style: TextStyle(
              fontSize: 13.5.sp,
              fontFamily: AppFonts.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 0.8.h),
          InkWell(
            onTap: () => _showEquipmentPickerSheet(item),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 3.5.w,
                vertical: 1.4.h,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      item.descController.text.trim().isNotEmpty
                          ? item.descController.text.trim()
                          : 'Type description or tap to select equipment...',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.8.sp,
                        fontFamily: item.descController.text.trim().isNotEmpty
                            ? AppFonts.medium
                            : AppFonts.regular,
                        color: item.descController.text.trim().isNotEmpty
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 19.sp,
                    color: AppColors.iconMuted,
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 1.6.h),

          // HSN/SAC & GST (%) Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'HSN/SAC',
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.8.h),
                    Container(
                      height: 46,
                      padding: EdgeInsets.symmetric(horizontal: 2.5.w),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.border,
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: item.hsnController,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontFamily: AppFonts.medium,
                          color: AppColors.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 11),
                          border: InputBorder.none,
                          hintText: '9987',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 2.5.w),
              Expanded(
                flex: 5,
                child: Obx(() {
                  final options = _gstOptions;
                  Map<String, dynamic>? currentOpt = options.firstWhereOrNull(
                    (o) =>
                        (double.tryParse(o['val']?.toString() ?? '0') ?? 0) ==
                        item.taxRate,
                  );
                  currentOpt ??= options.first;
                  return CustomDropdown<Map<String, dynamic>>(
                    label: 'GST (%)',
                    hintText: 'Select GST',
                    value: currentOpt,
                    items: options,
                    itemLabel: (o) => o['title']?.toString() ?? '-',
                    isSearch: false,
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          item.taxRate =
                              double.tryParse(val['val']?.toString() ?? '0') ??
                              0;
                          _reSplitIfAutoMode();
                        });
                      }
                    },
                  );
                }),
              ),
            ],
          ),

          SizedBox(height: 1.6.h),

          // Qty, Price, Total and Delete Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Qty Input (Clean Compact Input Box)
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Qty',
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.8.h),
                    Container(
                      height: 44,
                      padding: EdgeInsets.symmetric(horizontal: 2.w),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.border,
                          width: 1,
                        ),
                      ),
                      child: TextField(
                        controller: item.qtyController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: AppFonts.bold,
                          color: AppColors.textPrimary,
                        ),
                        onChanged: (_) {
                          setState(() {});
                        },
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 10),
                          border: InputBorder.none,
                          hintText: '1',
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 2.5.w),

              // 2. Price Input (Clean Currency Input Box)
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Price (₹)',
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.8.h),
                    Container(
                      height: 44,
                      padding: EdgeInsets.symmetric(horizontal: 2.5.w),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.border,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            '₹ ',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontFamily: AppFonts.bold,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: item.priceController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.textPrimary,
                              ),
                              onChanged: (_) {
                                setState(() {});
                              },
                              decoration: const InputDecoration(
                                isDense: true,
                                contentPadding:
                                    EdgeInsets.symmetric(vertical: 10),
                                border: InputBorder.none,
                                hintText: '0',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 2.5.w),

              // 3. Total Display Box
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.8.h),
                    Container(
                      height: 44,
                      padding: EdgeInsets.symmetric(horizontal: 2.5.w),
                      alignment: Alignment.centerLeft,
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _formatCurrency(item.total),
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 2.w),

              // 4. Delete Action Button
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '',
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontFamily: AppFonts.bold,
                    ),
                  ),
                  SizedBox(height: 0.8.h),
                  InkWell(
                    onTap: canDelete ? () => _removeBillableItem(index) : null,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      height: 44,
                      width: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: canDelete
                            ? AppColors.danger
                            : AppColors.borderLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: canDelete
                              ? AppColors.danger.withOpacity(0.2)
                              : AppColors.border,
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 18.sp,
                        color: canDelete
                            ? AppColors.white
                            : AppColors.iconMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _applyContractToBillableItem() {
    final contract = selectedContract;
    if (contract == null || contract.id == -1) return;

    int divisor = 1;
    String suffix = 'Full Contract';
    switch (selectedBillingSchedule) {
      case 'Half-Yearly (50%)':
        divisor = 2;
        suffix = 'Half-Yearly Installment';
        break;
      case 'Quarterly (25%)':
        divisor = 4;
        suffix = 'Quarterly Installment';
        break;
      case 'Monthly':
        divisor = 12;
        suffix = 'Monthly Installment';
        break;
      default:
        divisor = 1;
        suffix = 'Full Contract';
    }

    final double totalAmt = double.tryParse(contract.totalAmount ?? '0') ?? 0;
    final double installmentAmt = totalAmt / divisor;
    final String equipName = (contract.equipment?.name ?? '').trim();
    final String contractNo = contract.contractNumber ?? '-';
    final String desc = equipName.isNotEmpty
        ? 'Annual Maintenance Contract - $contractNo ($equipName) - $suffix'
        : 'Annual Maintenance Contract - $contractNo - $suffix';

    if (billableItems.isEmpty) {
      billableItems.add(BillableItemModel());
    }

    final firstItem = billableItems.first;
    firstItem.equipmentId = contract.equipmentId ?? contract.equipment?.id;
    firstItem.selectedEquipmentTitle = desc;
    firstItem.descController.text = desc;
    firstItem.hsnController.text =
        (contract.hsnCode ?? '').trim().isNotEmpty ? contract.hsnCode! : '9987';
    firstItem.qtyController.text = '1';
    firstItem.priceController.text =
        installmentAmt == installmentAmt.roundToDouble()
            ? installmentAmt.round().toString()
            : installmentAmt.toStringAsFixed(2);
    firstItem.taxRate = double.tryParse(contract.taxRate ?? '0') ?? 0;
  }

  Widget _buildPaymentScheduleCard() {
    final double grandTotal = grandTotalAmount;
    final double advanceAmt =
        double.tryParse(advancePaidController.text.trim()) ?? 0;
    final double targetToSchedule = remainingBalanceDue;
    final double scheduledTotal = scheduledTotalAmount;
    final double diff = targetToSchedule - scheduledTotal;
    final bool isFullyScheduled = diff.abs() < 0.5;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Schedule / Installments (Optional)',
            style: TextStyle(
              fontSize: 15.sp,
              fontFamily: AppFonts.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 0.4.h),
          Text(
            'Split invoice into parts with due dates for reminders. Manual payments in between will auto-adjust.',
            style: TextStyle(
              fontSize: 12.5.sp,
              height: 1.35,
              fontFamily: AppFonts.regular,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 1.4.h),
          Wrap(
            spacing: 2.w,
            runSpacing: 1.h,
            children: [
              _buildScheduleActionChip(
                label: 'None',
                isSelected:
                    paymentScheduleItems.isEmpty && selectedSplitMode == 'None',
                onTap: () => setState(_clearPaymentSchedule),
              ),
              _buildScheduleActionChip(
                label: '2 Parts',
                isSelected: selectedSplitMode == '2 Parts',
                onTap: () => setState(() => _splitPaymentSchedule(2)),
              ),
              _buildScheduleActionChip(
                label: '3 Parts',
                isSelected: selectedSplitMode == '3 Parts',
                onTap: () => setState(() => _splitPaymentSchedule(3)),
              ),
              _buildScheduleActionChip(
                label: '4 Parts',
                isSelected: selectedSplitMode == '4 Parts',
                onTap: () => setState(() => _splitPaymentSchedule(4)),
              ),
              _buildScheduleActionChip(
                label: '+ Add Part',
                isSelected: false,
                onTap: () => setState(_addPaymentSchedulePart),
              ),
              if (paymentScheduleItems.isNotEmpty)
                _buildScheduleActionChip(
                  label: 'Equal Split',
                  isSelected: false,
                  onTap: () => setState(_equalSplitExistingParts),
                ),
            ],
          ),

          if (paymentScheduleItems.isNotEmpty) ...[
            SizedBox(height: 1.6.h),

            // Advance Received Now Bar
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: AppColors.surfaceSecondary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Advance Received Now (₹):',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 2.5.w,
                          vertical: 0.4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warningSurface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.warning.withOpacity(0.35),
                          ),
                        ),
                        child: Text(
                          'Status: ${selectedStatus?.split(' ').first ?? 'Unpaid'}',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontFamily: AppFonts.semiBold,
                            color: AppColors.warning,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 0.4.h),
                  Text(
                    'Entering an amount automatically sets status to Partially Paid.',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontFamily: AppFonts.regular,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Container(
                    height: 42,
                    padding: EdgeInsets.symmetric(horizontal: 3.w),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: advancePaidController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.textPrimary,
                      ),
                      onChanged: (val) {
                        final double amt = double.tryParse(val.trim()) ?? 0;
                        setState(() {
                          if (amt > 0 &&
                              selectedStatus == 'Unpaid (Pending Payment)') {
                            selectedStatus =
                                'Partially Paid (Advance / Partial)';
                          }
                          _reSplitIfAutoMode();
                        });
                      },
                      decoration: const InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                        border: InputBorder.none,
                        hintText: '0',
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 1.6.h),

            // Parts List
            ...List.generate(paymentScheduleItems.length, (i) {
              final part = paymentScheduleItems[i];
              final double partAmt = part.amount;
              final double partPaid = 0;
              final double partDue = partAmt;
              final String partStatus = partDue <= 0 && partAmt > 0
                  ? 'Paid'
                  : 'Pending';

              return Container(
                margin: EdgeInsets.only(
                  bottom: i == paymentScheduleItems.length - 1 ? 0 : 1.2.h,
                ),
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Part Label',
                                style: TextStyle(
                                  fontSize: 11.8.sp,
                                  fontFamily: AppFonts.semiBold,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              SizedBox(height: 0.5.h),
                              Container(
                                height: 40,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 2.5.w,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: TextField(
                                  controller: part.labelController,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontFamily: AppFonts.medium,
                                    color: AppColors.textPrimary,
                                  ),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 9,
                                    ),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Due Date',
                                style: TextStyle(
                                  fontSize: 11.8.sp,
                                  fontFamily: AppFonts.semiBold,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              SizedBox(height: 0.5.h),
                              InkWell(
                                onTap: () => _selectPartDueDate(part),
                                borderRadius: BorderRadius.circular(9),
                                child: Container(
                                  height: 40,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 2.5.w,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(9),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        size: 14.sp,
                                        color: AppColors.iconMuted,
                                      ),
                                      SizedBox(width: 1.5.w),
                                      Expanded(
                                        child: Text(
                                          part.dueDateController.text,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5.sp,
                                            fontFamily: AppFonts.medium,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Amount (₹)',
                                style: TextStyle(
                                  fontSize: 11.8.sp,
                                  fontFamily: AppFonts.semiBold,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              SizedBox(height: 0.5.h),
                              Container(
                                height: 40,
                                padding: EdgeInsets.symmetric(horizontal: 2.w),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: TextField(
                                  controller: part.amountController,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(
                                      vertical: 9,
                                    ),
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          text: TextSpan(
                            text: 'Paid: ${_formatCurrency(partPaid)}  |  ',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontFamily: AppFonts.medium,
                              color: AppColors.textSecondary,
                            ),
                            children: [
                              TextSpan(
                                text: 'Due: ${_formatCurrency(partDue)}',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontFamily: AppFonts.bold,
                                  color: partDue > 0
                                      ? AppColors.danger
                                      : AppColors.success,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 2.2.w,
                                vertical: 0.3.h,
                              ),
                              decoration: BoxDecoration(
                                color: partStatus == 'Paid'
                                    ? AppColors.successSurface
                                    : AppColors.borderLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                partStatus,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontFamily: AppFonts.semiBold,
                                  color: partStatus == 'Paid'
                                      ? AppColors.success
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            SizedBox(width: 2.w),
                            InkWell(
                              onTap: () {
                                setState(() {
                                  paymentScheduleItems[i].dispose();
                                  paymentScheduleItems.removeAt(i);
                                  if (paymentScheduleItems.isEmpty) {
                                    selectedSplitMode = 'None';
                                  } else {
                                    selectedSplitMode = 'Custom';
                                  }
                                });
                              },
                              child: Icon(
                                Icons.delete_outline_rounded,
                                size: 17.sp,
                                color: AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),

            SizedBox(height: 1.4.h),
            Divider(height: 1, color: AppColors.border),
            SizedBox(height: 1.2.h),

            // Footer Summary
            Wrap(
              spacing: 2.w,
              runSpacing: 0.8.h,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(
                  'Scheduled Total: ${_formatCurrency(scheduledTotal)}',
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontFamily: AppFonts.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 2.5.w,
                    vertical: 0.4.h,
                  ),
                  decoration: BoxDecoration(
                    color: isFullyScheduled
                        ? AppColors.successSurface
                        : (diff > 0
                              ? AppColors.warningSurface
                              : AppColors.dangerSurface),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isFullyScheduled
                        ? 'Fully Scheduled (₹0 remaining)'
                        : (diff > 0
                              ? 'Remaining: ${_formatCurrency(diff)}'
                              : 'Exceeds by: ${_formatCurrency(-diff)}'),
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      fontFamily: AppFonts.semiBold,
                      color: isFullyScheduled
                          ? AppColors.success
                          : (diff > 0 ? AppColors.warning : AppColors.danger),
                    ),
                  ),
                ),
                Text(
                  advanceAmt > 0
                      ? 'Pending Balance: ${_formatCurrency(targetToSchedule)}'
                      : 'Invoice Grand Total: ${_formatCurrency(grandTotal)}',
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontFamily: AppFonts.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScheduleActionChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.75.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontFamily: isSelected ? AppFonts.bold : AppFonts.medium,
            color: isSelected ? AppColors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildBillingTypeTile({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final bool isSelected = selectedBillingType == title;
    return InkWell(
      onTap: () {
        setState(() {
          selectedBillingType = title;
          if (title == 'Equipment / Parts Sale') {
            selectedContract = _noneContract;
          }
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 3.5.w, vertical: 1.3.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primarySurface.withOpacity(0.45)
              : AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 10.w,
              width: 10.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.surfaceSecondary,
                borderRadius: BorderRadius.circular(10),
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
                      fontSize: 14.sp,
                      fontFamily: AppFonts.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 0.25.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13.sp,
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

  void _showEquipmentPickerSheet(BillableItemModel item) {
    final TextEditingController searchCtrl = TextEditingController(
      text: '',
    );
    String selectedFilter = 'All';
    const List<String> filters = ['All', 'Asset', 'Spare Part', 'Service'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final String q = searchCtrl.text.trim().toLowerCase();
            final List<Equipments> filtered =
                equipmentController.equipmentDropdownList.where((eq) {
              final String type = (eq.itemType ?? '').toLowerCase();
              final bool matchesType = selectedFilter == 'All' ||
                  (selectedFilter == 'Asset' && type.contains('asset')) ||
                  (selectedFilter == 'Spare Part' && type.contains('spare')) ||
                  (selectedFilter == 'Service' && type.contains('service'));
              if (!matchesType) return false;
              if (q.isEmpty) return true;
              return (eq.name ?? '').toLowerCase().contains(q) ||
                  (eq.brand ?? '').toLowerCase().contains(q) ||
                  (eq.modelNumber ?? '').toLowerCase().contains(q) ||
                  (eq.serialNumber ?? '').toLowerCase().contains(q);
            }).toList();

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
              ),
              child: Container(
                height: MediaQuery.of(sheetContext).size.height * 0.78,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(22),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(4.w, 1.5.h, 4.w, 2.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 12.w,
                        height: 0.5.h,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    SizedBox(height: 1.4.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Select Equipment / Item',
                          style: TextStyle(
                            fontSize: 15.5.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(sheetContext),
                          child: Icon(
                            Icons.close_rounded,
                            size: 20.sp,
                            color: AppColors.iconMuted,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.2.h),
                    CustomTextField(
                      label: '',
                      hintText:
                          'Search equipment by name, brand, model, or S/N...',
                      prefixIcon: Icons.search,
                      controller: searchCtrl,
                      onChanged: (_) => setModalState(() {}),
                    ),
                    SizedBox(height: 1.2.h),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: filters.map((f) {
                          final bool active = selectedFilter == f;
                          return Padding(
                            padding: EdgeInsets.only(right: 2.w),
                            child: GestureDetector(
                              onTap: () {
                                setModalState(() {
                                  selectedFilter = f;
                                });
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.5.w,
                                  vertical: 0.7.h,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.primary
                                      : AppColors.surfaceSecondary,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: active
                                        ? AppColors.primary
                                        : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  f,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontFamily: active
                                        ? AppFonts.bold
                                        : AppFonts.medium,
                                    color: active
                                        ? AppColors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    SizedBox(height: 1.2.h),
                    Expanded(
                      child: filtered.isEmpty
                          ? Center(
                              child: Text(
                                'No matching equipment found',
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontFamily: AppFonts.medium,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) => Divider(
                                height: 1,
                                color: AppColors.border,
                              ),
                              itemBuilder: (context, idx) {
                                final eq = filtered[idx];
                                final double priceVal =
                                    double.tryParse(eq.price ?? '0') ?? 0;
                                final int taxPct =
                                    (double.tryParse(eq.taxRate ?? '0') ?? 0)
                                        .round();
                                final String subtitle = [
                                  eq.brand,
                                  eq.modelNumber,
                                  if ((eq.serialNumber ?? '').trim().isNotEmpty)
                                    'S/N: ${eq.serialNumber}',
                                ]
                                    .where(
                                      (e) => e != null && e.trim().isNotEmpty,
                                    )
                                    .join(' | ');

                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      item.equipmentId = eq.id;
                                      item.selectedEquipmentTitle =
                                          eq.name ?? '';
                                      item.descController.text = eq.name ?? '';
                                      item.hsnController.text =
                                          (eq.hsnCode ?? '').trim().isNotEmpty
                                              ? eq.hsnCode!
                                              : '9987';
                                      item.priceController.text =
                                          priceVal == priceVal.roundToDouble()
                                              ? priceVal.round().toString()
                                              : priceVal.toStringAsFixed(2);
                                      item.taxRate =
                                          double.tryParse(eq.taxRate ?? '0') ??
                                              0;
                                    });
                                    Navigator.pop(sheetContext);
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 1.2.h,
                                      horizontal: 1.w,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Wrap(
                                                spacing: 1.5.w,
                                                runSpacing: 0.4.h,
                                                crossAxisAlignment:
                                                    WrapCrossAlignment.center,
                                                children: [
                                                  Text(
                                                    eq.name ?? '-',
                                                    style: TextStyle(
                                                      fontSize: 15.sp,
                                                      fontFamily: AppFonts.bold,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                                  ),
                                                  if ((eq.itemType ?? '')
                                                      .trim()
                                                      .isNotEmpty)
                                                    Container(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                        horizontal: 2.w,
                                                        vertical: 0.25.h,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: AppColors
                                                            .surfaceSecondary,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(6),
                                                      ),
                                                      child: Text(
                                                        eq.itemType!,
                                                        style: TextStyle(
                                                          fontSize: 14.sp,
                                                          fontFamily:
                                                              AppFonts.medium,
                                                          color: AppColors
                                                              .textSecondary,
                                                        ),
                                                      ),
                                                    ),
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                      horizontal: 2.w,
                                                      vertical: 0.25.h,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: AppColors
                                                          .successSurface,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        6,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      '$taxPct% GST',
                                                      style: TextStyle(
                                                        fontSize: 14.sp,
                                                        fontFamily:
                                                            AppFonts.semiBold,
                                                        color:
                                                            AppColors.success,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              if (subtitle.isNotEmpty) ...[
                                                SizedBox(height: 0.4.h),
                                                Text(
                                                  subtitle,
                                                  style: TextStyle(
                                                    fontSize: 14.sp,
                                                    fontFamily:
                                                        AppFonts.regular,
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 2.w),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 2.5.w,
                                            vertical: 0.45.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primarySurface,
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            _formatCurrency(priceVal),
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontFamily: AppFonts.bold,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 400), () {
        searchCtrl.dispose();
      });
    });
  }
}

// Billable Item Model
class BillableItemModel {
  int? equipmentId;
  double taxRate;
  String selectedEquipmentTitle;
  final TextEditingController descController;
  final TextEditingController hsnController;
  final TextEditingController qtyController;
  final TextEditingController priceController;

  BillableItemModel({
    this.equipmentId,
    this.taxRate = 0,
    String description = '',
    String hsnCode = '9987',
    String qty = '1',
    String price = '0',
  })  : selectedEquipmentTitle = description,
        descController = TextEditingController(text: description),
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

class PaymentScheduleItemModel {
  final TextEditingController labelController;
  final TextEditingController dueDateController;
  final TextEditingController amountController;

  PaymentScheduleItemModel({
    String label = '',
    String dueDate = '',
    String amount = '0',
  })  : labelController = TextEditingController(text: label),
        dueDateController = TextEditingController(text: dueDate),
        amountController = TextEditingController(text: amount);

  double get amount => double.tryParse(amountController.text.trim()) ?? 0;

  void dispose() {
    labelController.dispose();
    dueDateController.dispose();
    amountController.dispose();
  }
}
