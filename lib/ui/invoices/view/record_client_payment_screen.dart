import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/invoices/controller/invoice_controller.dart';
import 'package:raiser_amc/ui/invoices/modal/invoice_details_modal.dart'
    as details_modal;
import 'package:sizer/sizer.dart';

class RecordClientPaymentScreen extends StatefulWidget {
  final int? invoiceId;
  const RecordClientPaymentScreen({super.key, this.invoiceId});

  @override
  State<RecordClientPaymentScreen> createState() =>
      _RecordClientPaymentScreenState();
}

class _RecordClientPaymentScreenState extends State<RecordClientPaymentScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final InvoiceController invoiceController =
      Get.isRegistered<InvoiceController>()
          ? Get.find<InvoiceController>()
          : Get.put(InvoiceController());

  final TextEditingController receiptNoController = TextEditingController();

  final TextEditingController amountReceivedController =
      TextEditingController();

  final TextEditingController transactionIdController = TextEditingController();
  final TextEditingController paymentDateController = TextEditingController();

  final TextEditingController notesController = TextEditingController();

  String? selectedPaymentMethod = 'Cash';

  String invoiceNumber = '-';
  String clientName = '-';
  String currencySymbol = '₹';
  double totalBilled = 0;
  double alreadyPaid = 0;
  double? apiDueAmount;

  bool _isUpdatingAmount = false;

  double get balanceDue =>
      apiDueAmount ?? (totalBilled - alreadyPaid).clamp(0, totalBilled);

  double get enteredAmount =>
      double.tryParse(amountReceivedController.text.trim()) ?? 0;

  double get remainingAmount {
    return (balanceDue - enteredAmount).clamp(0, balanceDue).toDouble();
  }

  @override
  void initState() {
    super.initState();

    amountReceivedController.addListener(_onAmountChanged);
    paymentDateController.text = DateFormat(
      'dd-MM-yyyy',
    ).format(DateTime.now());
    receiptNoController.text = _generateNextReceiptNumber(null);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInvoiceDetails();
    });
  }

  Future<void> _loadInvoiceDetails() async {
    if (widget.invoiceId == null) return;
    final details_modal.Data? data =
        await invoiceController.fetchInvoiceDetails(widget.invoiceId!);
    if (data == null || !mounted) return;

    setState(() {
      invoiceNumber = data.invoiceNumber ?? '-';
      clientName = data.client?.name ?? data.company?.name ?? '-';
      currencySymbol = data.currency?.symbolNative ?? '₹';
      totalBilled = double.tryParse(data.amount ?? '0') ?? 0;
      alreadyPaid = double.tryParse(data.paidAmount ?? '0') ?? 0;
      apiDueAmount = double.tryParse(data.dueAmount ?? '');

      receiptNoController.text = _generateNextReceiptNumber(data.payments);

      final String rawMethod = (data.paymentMethod ?? '').trim();
      if (rawMethod == 'UPI') {
        selectedPaymentMethod = 'UPI / QR';
      } else if (rawMethod == 'Credit Card' || rawMethod == 'Debit Card') {
        selectedPaymentMethod = 'Card';
      } else if ([
        'Cash',
        'UPI / QR',
        'Bank Transfer',
        'Cheque',
        'Card',
        'Other',
      ].contains(rawMethod)) {
        selectedPaymentMethod = rawMethod;
      }
    });
  }

  String _generateNextReceiptNumber(List<details_modal.Payments>? payments) {
    final int year = DateTime.now().year;
    int maxSeq = 0;
    final RegExp pattern = RegExp(r'^REC-(\d{4})-(\d+)$');

    void checkReceipt(String? raw) {
      final match = pattern.firstMatch((raw ?? '').trim());
      if (match != null) {
        final int? parsedYear = int.tryParse(match.group(1)!);
        final int? parsedSeq = int.tryParse(match.group(2)!);
        if (parsedYear == year && parsedSeq != null && parsedSeq > maxSeq) {
          maxSeq = parsedSeq;
        }
      }
    }

    for (final p in payments ?? const <details_modal.Payments>[]) {
      checkReceipt(p.receiptNumber);
    }

    final allInvoices = invoiceController.items;
    for (final inv in allInvoices) {
      for (final p in inv.payments ?? const []) {
        checkReceipt(p.receiptNumber);
      }
    }

    return 'REC-$year-${(maxSeq + 1).toString().padLeft(4, '0')}';
  }

  String _formatCleanAmount(double value) {
    return value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(2);
  }

  void _onAmountChanged() {
    if (_isUpdatingAmount) return;

    final value = amountReceivedController.text.trim();

    if (value.isNotEmpty) {
      final amount = double.tryParse(value);

      if (amount != null && amount > balanceDue) {
        _isUpdatingAmount = true;

        amountReceivedController.value = TextEditingValue(
          text: balanceDue.toStringAsFixed(0),
          selection: TextSelection.collapsed(
            offset: balanceDue.toStringAsFixed(0).length,
          ),
        );

        _isUpdatingAmount = false;
      }
    }

    if (mounted) {
      setState(() {});
    }
  }

  String _mapApiPaymentMethod(String? method) {
    switch (method) {
      case 'UPI / QR':
        return 'UPI';
      default:
        return method ?? 'Cash';
    }
  }

  String _formatApiPaymentDate(String text) {
    try {
      if (text.trim().isNotEmpty) {
        final dt = DateFormat('dd-MM-yyyy').parse(text.trim());
        return DateFormat('yyyy-MM-dd').format(dt);
      }
    } catch (_) {}
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  Future<void> _generateReceipt() async {
    if (invoiceController.isRecordingPayment.value) return;

    if (widget.invoiceId == null) {
      Get.snackbar(
        'Error',
        'Invoice ID is missing.',
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
      );
      return;
    }

    if (amountReceivedController.text.trim().isEmpty || enteredAmount <= 0) {
      Get.snackbar(
        'Invalid Amount',
        'Please enter a valid payment amount.',
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
      );
      return;
    }

    if (enteredAmount > balanceDue) {
      Get.snackbar(
        'Invalid Amount',
        'Payment cannot exceed $currencySymbol${_formatCleanAmount(balanceDue)}.',
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
      );
      return;
    }

    if (selectedPaymentMethod == null) {
      Get.snackbar(
        'Payment Method Required',
        'Please select a payment method.',
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
      );
      return;
    }

    final num cleanAmount = enteredAmount == enteredAmount.roundToDouble()
        ? enteredAmount.round()
        : double.parse(enteredAmount.toStringAsFixed(2));

    await invoiceController.recordPayment(
      invoiceId: widget.invoiceId!,
      receiptNumber: receiptNoController.text.trim(),
      amount: cleanAmount,
      paymentDate: _formatApiPaymentDate(paymentDateController.text),
      paymentMethod: _mapApiPaymentMethod(selectedPaymentMethod),
      transactionReference: transactionIdController.text.trim(),
      notes: notesController.text.trim(),
    );
  }

  Future<void> _selectPaymentDate() async {
    DateTime selectedDate = DateTime.now();

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null) {
      setState(() {
        paymentDateController.text = DateFormat(
          'dd-MM-yyyy',
        ).format(pickedDate);
      });
    }
  }

  @override
  void dispose() {
    amountReceivedController.removeListener(_onAmountChanged);

    receiptNoController.dispose();
    amountReceivedController.dispose();
    transactionIdController.dispose();
    paymentDateController.dispose();
    notesController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: CustomSideDrawer(activeMenuId: 'invoices'),

      body: Column(
        children: [
          SizedBox(height: 6.h),

          CustomAppBar(
            title: 'Record Client Payment',
            isBack: true,
            isRightMenu: true,
            onMenuTap: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ).paddingSymmetric(horizontal: 4.w),

          SizedBox(height: 1.5.h),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Invoice Summary Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.black.withOpacity(0.06),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withOpacity(0.10),
                          blurRadius: 12,
                          spreadRadius: 0,
                          offset: const Offset(0, 5),
                        ),
                        BoxShadow(
                          color: AppColors.white.withOpacity(0.95),
                          blurRadius: 6,
                          spreadRadius: 0,
                          offset: const Offset(0, -3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              invoiceNumber,
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.textPrimary,
                                letterSpacing: 0.3,
                              ),
                            ),
                            Text(
                              clientName,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontFamily: AppFonts.semiBold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),

                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 1.3.h),
                          child: Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.border,
                          ),
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'TOTAL BILLED',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 0.5.h),
                                  Text(
                                    '$currencySymbol${_formatCleanAmount(totalBilled)}',
                                    style: TextStyle(
                                      fontSize: 15.5.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ALREADY PAID',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 0.5.h),
                                  Text(
                                    '$currencySymbol${_formatCleanAmount(alreadyPaid)}',
                                    style: TextStyle(
                                      fontSize: 15.5.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.success,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'BALANCE DUE',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 0.5.h),
                                  Text(
                                    '$currencySymbol${_formatCleanAmount(remainingAmount)}',
                                    style: TextStyle(
                                      fontSize: 15.5.sp,
                                      fontFamily: AppFonts.bold,
                                      color: remainingAmount == 0
                                          ? AppColors.success
                                          : AppColors.danger,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 2.2.h),


                  CustomTextField(
                    label: 'Receipt ID / Number (Optional)',
                    hintText: 'REC-${DateTime.now().year}-0001',
                    controller: receiptNoController,
                    prefixIcon: Icons.confirmation_number_outlined,
                  ),

                  SizedBox(height: 0.6.h),

                  Text(
                    'Custom sequence allowed for GST / accounting compliance (must be unique).',
                    style: TextStyle(
                      fontSize: 13.sp,
                      height: 1.3,
                      fontFamily: AppFonts.regular,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  SizedBox(height: 2.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Amount Received (₹)',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontFamily: AppFonts.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      InkWell(
                        onTap: () {
                          amountReceivedController.text =
                              _formatCleanAmount(balanceDue);
                        },
                        child: Row(
                          children: [
                            Text(
                              'Fill : ',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontFamily: AppFonts.semiBold,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              '$currencySymbol${_formatCleanAmount(remainingAmount)}',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 1.2.h),

                  CustomTextField(
                    label: '',
                    hintText: 'Enter payment amount',
                    controller: amountReceivedController,
                    inputType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    prefixIcon: Icons.currency_rupee,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter the payment amount';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Please enter a valid amount';
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: 2.h),

                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: "Payment Date",
                          hintText: 'Select Payment Date',
                          prefixIcon: Icons.date_range,
                          controller: paymentDateController,
                          isReadOnly: true,
                          onTap: _selectPaymentDate,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select the payment date';
                            }
                            return null;
                          },
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: CustomDropdown<String>(
                          label: 'Payment Method',
                          hintText: 'Select Payment Method',
                          value: selectedPaymentMethod,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select the payment method';
                            }
                            return null;
                          },
                          items: const [
                            'UPI / QR Code',
                            'Bank Transfer (NEFT/RTGS/IMPS)',
                            'Cheque',
                            'Cash',
                            'Credit Card',
                            'Debit Card',
                            'Other',
                          ],
                          itemLabel: (item) => item,
                          isSearch: false,
                          onChanged: (val) {
                            setState(() {
                              selectedPaymentMethod = val;
                            });
                          },
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 2.h),

                  CustomTextField(
                    label: 'Transaction / Reference ID (Optional)',
                    hintText: 'UTR number, Cheque number, Transaction ID...',
                    controller: transactionIdController,
                    prefixIcon: Icons.receipt_long_rounded,
                  ),

                  SizedBox(height: 2.h),

                  CustomTextField(
                    label: 'Notes / Remarks (Optional)',
                    hintText: 'Additional notes for receipt...',
                    controller: notesController,
                    prefixIcon: Icons.note_add,
                    maxLines: 3,
                  ),

                  SizedBox(height: 3.h),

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
                        flex: 4,
                        child: CustomButton(
                          text: 'Generate Receipt',
                          iconAtStart: true,
                          height: 5.5.h,
                          fontSize: 14.5.sp,
                          onPressed: _generateReceipt,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
