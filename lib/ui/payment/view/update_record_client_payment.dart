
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
import 'package:sizer/sizer.dart';

class UpdateRecordClientPayment extends StatefulWidget {
  const UpdateRecordClientPayment({super.key});

  @override
  State<UpdateRecordClientPayment> createState() =>
      _UpdateRecordClientPaymentState();
}

class _UpdateRecordClientPaymentState
    extends State<UpdateRecordClientPayment> {
  final GlobalKey<ScaffoldState> _scaffoldKey =
  GlobalKey<ScaffoldState>();

  final TextEditingController receiptNoController =
  TextEditingController(text: 'REC-2026-0002');

  final TextEditingController amountReceivedController =
  TextEditingController();

  final TextEditingController transactionIdController =
  TextEditingController();

  final TextEditingController paymentDateController =
  TextEditingController();

  final TextEditingController notesController =
  TextEditingController();

  String? selectedPaymentMethod;

  Map<String, dynamic>? selectedInvoice;

  bool _isUpdatingAmount = false;

  // Unpaid / Partially Paid Invoices
  final List<Map<String, dynamic>> unpaidInvoicesList = [
    {
      'label': 'INV-GREW-8010 - Jignesh Shah (Due: ₹11,500)',
      'invoiceNo': 'INV-GREW-8010',
      'clientName': 'Jignesh Shah',
      'totalBilled': 16500.0,
      'alreadyPaid': 5000.0,
    },
    {
      'label': 'INV-2026-0004 - Ramesh Patel (Due: ₹12,000)',
      'invoiceNo': 'INV-2026-0004',
      'clientName': 'Ramesh Patel',
      'totalBilled': 12000.0,
      'alreadyPaid': 0.0,
    },
  ];

  double get totalBilled =>
      (selectedInvoice?['totalBilled'] as num?)?.toDouble() ?? 0.0;

  double get alreadyPaid =>
      (selectedInvoice?['alreadyPaid'] as num?)?.toDouble() ?? 0.0;

  double get balanceDue => (totalBilled - alreadyPaid).clamp(0, double.infinity);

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
          selection: TextSelection.collapsed(
            offset: correctedValue.length,
          ),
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

  void _selectInvoice(Map<String, dynamic>? invoice) {
    setState(() {
      selectedInvoice = invoice;

      _isUpdatingAmount = true;
      amountReceivedController.clear();
      _isUpdatingAmount = false;
    });
  }

  void _generateReceipt() {
    if (selectedInvoice == null) {
      Get.snackbar(
        'Invoice Required',
        'Please select an unpaid or partially paid invoice.',
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
      );
      return;
    }

    if (amountReceivedController.text.trim().isEmpty ||
        enteredAmount <= 0) {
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
        'Payment cannot exceed ${_formatCurrency(balanceDue)}.',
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

    if (paymentDateController.text.trim().isEmpty) {
      Get.snackbar(
        'Payment Date Required',
        'Please select payment date.',
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
      );
      return;
    }

    Get.snackbar(
      'Success',
      'Payment recorded & receipt generated successfully!',
      backgroundColor: AppColors.success,
      colorText: AppColors.white,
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
              padding: EdgeInsets.symmetric(
                horizontal: 4.w,
                vertical: 1.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Select Invoice
                  CustomDropdown<Map<String, dynamic>>(
                    label: 'Select Invoice *',
                    hintText: 'Choose an unpaid or partially paid invoice',
                    value: selectedInvoice,
                    items: unpaidInvoicesList,
                    itemLabel: (item) => item['label'].toString(),
                    isSearch: true,
                    searchHintText: 'Search invoice or client...',
                    onChanged: _selectInvoice,
                  ),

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
                                  selectedInvoice!['invoiceNo'].toString(),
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
                                  selectedInvoice!['clientName'].toString(),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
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

                  // 3. Amount Received
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(
                        text: TextSpan(
                          text: 'Amount Received (₹) ',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.textPrimary,
                          ),
                          children: [
                            TextSpan(
                              text: '*',
                              style: TextStyle(
                                color: AppColors.danger,
                                fontFamily: AppFonts.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (selectedInvoice != null && balanceDue > 0)
                        GestureDetector(
                          onTap: () {
                            amountReceivedController.text =
                                balanceDue.toStringAsFixed(0);
                          },
                          child: Text(
                            'Fill ${_formatCurrency(balanceDue)}',
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              fontFamily: AppFonts.semiBold,
                              color: AppColors.primary,
                            ),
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
                          label: 'Payment Date *',
                          hintText: 'Select Payment Date',
                          prefixIcon: Icons.calendar_today_outlined,
                          controller: paymentDateController,
                          isReadOnly: true,
                          onTap: _selectPaymentDate,
                        ),
                      ),

                      SizedBox(width: 3.w),

                      Expanded(
                        child: CustomDropdown<String>(
                          label: 'Payment Method *',
                          hintText: 'Select an option',
                          value: selectedPaymentMethod,
                          items: const [
                            'Cash',
                            'UPI / QR',
                            'Bank Transfer',
                            'Cheque',
                            'Card',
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
        ],
      ),
    );
  }
}
