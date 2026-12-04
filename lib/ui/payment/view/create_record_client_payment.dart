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
import 'package:raiser_amc/ui/invoices/modal/invoice_list_modal.dart';
import 'package:raiser_amc/ui/payment/controller/payments_controller.dart';
import 'package:sizer/sizer.dart';

class CreateRecordClientPayment extends StatefulWidget {
  const CreateRecordClientPayment({super.key});

  @override
  State<CreateRecordClientPayment> createState() =>
      _CreateRecordClientPaymentState();
}

class _CreateRecordClientPaymentState
    extends State<CreateRecordClientPayment> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final InvoiceController invoiceController =
      Get.isRegistered<InvoiceController>()
          ? Get.find<InvoiceController>()
          : Get.put(InvoiceController());

  final PaymentsController paymentsController =
      Get.isRegistered<PaymentsController>()
          ? Get.find<PaymentsController>()
          : Get.put(PaymentsController());

  final TextEditingController receiptNoController = TextEditingController();

  final TextEditingController amountReceivedController =
      TextEditingController();

  final TextEditingController transactionIdController =
      TextEditingController();

  final TextEditingController paymentDateController = TextEditingController();

  final TextEditingController notesController = TextEditingController();

  String? selectedPaymentMethod;

  Invoices? selectedInvoice;

  bool _isUpdatingAmount = false;
  Worker? _paymentsWorker;

  double get totalBilled =>
      double.tryParse(selectedInvoice?.amount ?? '0') ?? 0.0;

  double get alreadyPaid =>
      double.tryParse(selectedInvoice?.paidAmount ?? '0') ?? 0.0;

  double get balanceDue =>
      double.tryParse(selectedInvoice?.dueAmount ?? '') ??
      (totalBilled - alreadyPaid).clamp(0, double.infinity);

  double get enteredAmount =>
      double.tryParse(amountReceivedController.text.trim()) ?? 0.0;

  double get remainingAmount =>
      (balanceDue - enteredAmount).clamp(0, balanceDue).toDouble();

  @override
  void initState() {
    super.initState();

    amountReceivedController.addListener(_onAmountChanged);

    paymentDateController.text = DateFormat(
      'MMM dd, yyyy',
    ).format(DateTime.now());
    receiptNoController.text = _generateNextReceiptNumber();

    _paymentsWorker = ever(paymentsController.items, (_) {
      if (mounted) {
        receiptNoController.text = _generateNextReceiptNumber();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        invoiceController.fetchUnpaidInvoicesForDropdown(),
        if (paymentsController.items.isEmpty &&
            !paymentsController.isLoading.value)
          paymentsController.loadInitial()
        else if (paymentsController.items.isNotEmpty)
          paymentsController.refreshList(),
      ]);
      if (mounted) {
        receiptNoController.text = _generateNextReceiptNumber();
      }
    });
  }

  String _generateNextReceiptNumber() {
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

    for (final p in paymentsController.items) {
      checkReceipt(p.receiptNumber);
    }
    for (final inv in invoiceController.items) {
      for (final p in inv.payments ?? const []) {
        checkReceipt(p.receiptNumber);
      }
    }
    for (final inv in invoiceController.unpaidInvoicesDropdownList) {
      for (final p in inv.payments ?? const []) {
        checkReceipt(p.receiptNumber);
      }
    }

    return 'REC-$year-${(maxSeq + 1).toString().padLeft(4, '0')}';
  }

  void _onAmountChanged() {
    if (_isUpdatingAmount || selectedInvoice == null) return;

    final value = amountReceivedController.text.trim();

    if (value.isNotEmpty) {
      final amount = double.tryParse(value);

      if (amount != null && amount > balanceDue) {
        _isUpdatingAmount = true;

        final correctedValue = balanceDue.toStringAsFixed(0);

        amountReceivedController.value = TextEditingValue(
          text: correctedValue,
          selection: TextSelection.collapsed(offset: correctedValue.length),
        );

        _isUpdatingAmount = false;
      }
    }

    if (mounted) {
      setState(() {});
    }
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

  void _selectInvoice(Invoices? invoice) {
    setState(() {
      selectedInvoice = invoice;

      _isUpdatingAmount = true;
      amountReceivedController.clear();
      _isUpdatingAmount = false;
    });
  }

  String _mapApiPaymentMethod(String? method) {
    switch (method) {
      case 'UPI / QR Code':
        return 'UPI';
      case 'Bank Transfer (NEFT/RTGS/IMPS)':
        return 'Bank Transfer';
      default:
        return method ?? 'UPI';
    }
  }

  String _formatApiPaymentDate(String text) {
    try {
      if (text.trim().isNotEmpty) {
        final dt = DateFormat('MMM dd, yyyy').parse(text.trim());
        return DateFormat('yyyy-MM-dd').format(dt);
      }
    } catch (_) {}
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  void _generateReceipt() async {
    FocusManager.instance.primaryFocus?.unfocus();

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (selectedInvoice == null || selectedInvoice?.id == null) {
      Get.snackbar(
        'Invoice Required',
        'Please select an unpaid or partially paid invoice.',
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
      );
      return;
    }

    final double amount = enteredAmount;
    if (amount <= 0) {
      Get.snackbar(
        'Invalid Amount',
        'Please enter a valid payment amount.',
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
      );
      return;
    }

    if (amount > balanceDue) {
      Get.snackbar(
        'Invalid Amount',
        'Payment cannot exceed ${_formatCurrency(balanceDue)}.',
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
      );
      return;
    }

    final String paymentMethod = _mapApiPaymentMethod(selectedPaymentMethod);
    final String paymentDate =
        _formatApiPaymentDate(paymentDateController.text);

    await paymentsController.createPayment(
      invoiceId: selectedInvoice!.id!,
      receiptNumber: receiptNoController.text.trim(),
      amount: amount,
      paymentDate: paymentDate,
      paymentMethod: paymentMethod,
      transactionReference: transactionIdController.text.trim(),
      notes: notesController.text.trim(),
    );
  }

  Future<void> _selectPaymentDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null && mounted) {
      setState(() {
        paymentDateController.text = DateFormat(
          'MMM dd, yyyy',
        ).format(pickedDate);
      });
    }
  }

  @override
  void dispose() {
    _paymentsWorker?.dispose();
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
      drawer: CustomSideDrawer(activeMenuId: 'payments'),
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
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Select Invoice
                    Obx(() {
                      final list = invoiceController
                          .unpaidInvoicesDropdownList
                          .toList();
                      return CustomDropdown<Invoices>(
                        label: 'Select Invoice *',
                        hintText: invoiceController
                                .isUnpaidInvoicesLoading.value
                            ? 'Loading invoices...'
                            : 'Choose an unpaid or partially paid invoice',
                        value: selectedInvoice,
                        items: list,
                        itemLabel: (inv) {
                          final double due =
                              double.tryParse(inv.dueAmount ?? '0') ?? 0;
                          final String client =
                              inv.client?.name ?? inv.company?.name ?? '-';
                          return '${inv.invoiceNumber ?? '-'} - $client (Due: ${_formatCurrency(due)})';
                        },
                        isSearch: true,
                        searchHintText: 'Search invoice or client...',
                        onChanged: _selectInvoice,
                        validator: (value) {
                          if (value == null) {
                            return 'Please select an invoice';
                          }
                          return null;
                        },
                      );
                    }),

                    if (selectedInvoice != null) ...[
                      SizedBox(height: 1.8.h),

                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.primary.withOpacity(0.22),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    selectedInvoice!.invoiceNumber ?? '-',
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                Flexible(
                                  child: Text(
                                    selectedInvoice!.client?.name ??
                                        selectedInvoice!.company?.name ??
                                        '-',
                                    textAlign: TextAlign.end,
                                    style: TextStyle(
                                      fontSize: 14.5.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.primary,
                                    ),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'TOTAL BILLED',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontFamily: AppFonts.semiBold,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      SizedBox(height: 0.5.h),
                                      Text(
                                        _formatCurrency(totalBilled),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'ALREADY PAID',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontFamily: AppFonts.semiBold,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      SizedBox(height: 0.5.h),
                                      Text(
                                        _formatCurrency(alreadyPaid),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'BALANCE DUE',
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          fontFamily: AppFonts.semiBold,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      SizedBox(height: 0.5.h),
                                      Text(
                                        _formatCurrency(balanceDue),
                                        style: TextStyle(
                                          fontSize: 15.5.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.danger,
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
                    ],

                    SizedBox(height: 2.2.h),

                    // 2. Receipt Number
                    CustomTextField(
                      label: 'Receipt ID / Number (Optional)',
                      hintText: 'REC-2026-0002',
                      controller: receiptNoController,
                      prefixIcon: Icons.confirmation_number_outlined,
                    ),

                    SizedBox(height: 0.6.h),

                    Text(
                      'Custom sequence allowed for GST / accounting compliance (must be unique).',
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        height: 1.3,
                        fontFamily: AppFonts.regular,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    SizedBox(height: 2.h),

                    CustomTextField(
                      label: 'Amount Received (₹) *',
                      hintText: 'Enter payment amount',
                      controller: amountReceivedController,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter the amount received';
                        }
                        final amount = double.tryParse(value.trim());
                        if (amount == null || amount <= 0) {
                          return 'Please enter a valid payment amount';
                        }
                        if (selectedInvoice != null && amount > balanceDue) {
                          return 'Payment cannot exceed ${_formatCurrency(balanceDue)}';
                        }
                        return null;
                      },
                      inputType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      prefixIcon: Icons.currency_rupee,
                    ),

                    // Remaining Balance
                    if (selectedInvoice != null && enteredAmount > 0) ...[
                      SizedBox(height: 0.8.h),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Remaining Balance after this payment:',
                              style: TextStyle(
                                fontSize: 12.5.sp,
                                fontFamily: AppFonts.medium,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),

                          SizedBox(width: 2.w),

                          Text(
                            remainingAmount == 0
                                ? 'Fully Paid (₹0)'
                                : _formatCurrency(remainingAmount),
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontFamily: AppFonts.bold,
                              color: remainingAmount == 0
                                  ? AppColors.success
                                  : AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ],

                    SizedBox(height: 2.h),

                    // 4. Payment Date & Method
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Payment Date',
                            hintText: 'Select Payment Date',
                            prefixIcon: Icons.calendar_today_outlined,
                            controller: paymentDateController,
                            isReadOnly: true,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please select a payment date';
                              }
                              return null;
                            },
                            onTap: _selectPaymentDate,
                          ),
                        ),

                        SizedBox(width: 3.w),

                        Expanded(
                          child: CustomDropdown<String>(
                            label: 'Payment Method',
                            hintText: 'Select an option',
                            value: selectedPaymentMethod,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please select a payment method';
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

                    // 5. Transaction Reference ID
                    CustomTextField(
                      label: 'Transaction / Reference ID (Optional)',
                      hintText: 'UTR number, Cheque number, Transaction ID...',
                      controller: transactionIdController,
                      prefixIcon: Icons.receipt_long_rounded,
                    ),

                    SizedBox(height: 2.h),

                    // 6. Notes
                    CustomTextField(
                      label: 'Notes / Remarks (Optional)',
                      hintText: 'Additional notes for receipt...',
                      controller: notesController,
                      prefixIcon: Icons.note_add,
                      maxLines: 3,
                    ),

                    SizedBox(height: 2.5.h),

                    // 7. Buttons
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
                            text: 'Save & Generate Receipt',
                            iconAtStart: true,
                            height: 5.5.h,
                            fontSize: 14.5.sp,
                            onPressed: _generateReceipt,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 2.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
