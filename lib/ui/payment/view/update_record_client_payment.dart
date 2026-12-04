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
import 'package:raiser_amc/ui/payment/controller/payments_controller.dart';
import 'package:raiser_amc/ui/payment/modal/payment_list_modal.dart';
import 'package:sizer/sizer.dart';

class UpdateRecordClientPayment extends StatefulWidget {
  final Payments? payment;
  const UpdateRecordClientPayment({super.key, this.payment});

  @override
  State<UpdateRecordClientPayment> createState() =>
      _UpdateRecordClientPaymentState();
}

class _UpdateRecordClientPaymentState
    extends State<UpdateRecordClientPayment> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final PaymentsController paymentsController =
      Get.isRegistered<PaymentsController>()
          ? Get.find<PaymentsController>()
          : Get.put(PaymentsController());

  final TextEditingController receiptNoController = TextEditingController();
  final TextEditingController transactionIdController = TextEditingController();
  final TextEditingController paymentDateController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  String? selectedPaymentMethod;

  final List<String> paymentMethodList = const [
    'UPI / QR Code',
    'Bank Transfer (NEFT/RTGS/IMPS)',
    'Cheque',
    'Cash',
    'Credit Card',
    'Debit Card',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _populateFromPayment();
  }

  void _populateFromPayment() {
    final p = widget.payment;
    if (p == null) {
      paymentDateController.text = DateFormat('dd/MM/yy').format(DateTime.now());
      return;
    }

    receiptNoController.text = (p.receiptNumber ?? '').trim();
    paymentDateController.text = _formatApiDateToUi(p.paymentDate);
    selectedPaymentMethod = _mapPaymentMethodToUi(p.paymentMethod);
    transactionIdController.text = (p.transactionReference ?? '').trim();
    notesController.text = (p.notes ?? '').trim();
  }

  String _formatApiDateToUi(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return DateFormat('dd/MM/yy').format(DateTime.now());
    }
    try {
      final dt = DateTime.parse(raw.trim()).toLocal();
      return DateFormat('dd/MM/yy').format(dt);
    } catch (_) {
      return DateFormat('dd/MM/yy').format(DateTime.now());
    }
  }

  String? _mapPaymentMethodToUi(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return null;
    switch (trimmed) {
      case 'UPI':
        return 'UPI / QR Code';
      case 'Bank Transfer':
        return 'Bank Transfer (NEFT/RTGS/IMPS)';
      default:
        return paymentMethodList.contains(trimmed) ? trimmed : null;
    }
  }

  String _formatCurrency(double amount, {String symbol = '₹'}) {
    final int intVal = amount.round();
    final String str = intVal.toString();

    if (str.length <= 3) return '$symbol$str';

    final String lastThree = str.substring(str.length - 3);
    final String rest = str.substring(0, str.length - 3);
    final RegExp reg = RegExp(r'\B(?=(\d{2})+(?!\d))');

    return '$symbol${rest.replaceAll(reg, ',')},$lastThree';
  }

  Future<void> _selectPaymentDate() async {
    DateTime initialDate = DateTime.now();
    try {
      if (paymentDateController.text.trim().isNotEmpty) {
        initialDate = DateFormat('dd/MM/yy').parse(
          paymentDateController.text.trim(),
        );
      }
    } catch (_) {}

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null && mounted) {
      setState(() {
        paymentDateController.text = DateFormat('dd/MM/yy').format(pickedDate);
      });
    }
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
        final dt = DateFormat('dd/MM/yy').parse(text.trim());
        return DateFormat('yyyy-MM-dd').format(dt);
      }
    } catch (_) {}
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  Future<void> _saveChanges() async {
    if (paymentsController.isUpdating.value) return;

    if (widget.payment?.id == null) {
      Get.snackbar(
        'Error',
        'Payment ID is missing.',
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
      );
      return;
    }

    if (receiptNoController.text.trim().isEmpty) {
      Get.snackbar(
        'Receipt ID Required',
        'Please enter receipt ID / number.',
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

    if (selectedPaymentMethod == null) {
      Get.snackbar(
        'Payment Method Required',
        'Please select a payment method.',
        backgroundColor: AppColors.danger,
        colorText: AppColors.white,
      );
      return;
    }

    await paymentsController.updatePayment(
      paymentId: widget.payment!.id!,
      receiptNumber: receiptNoController.text.trim(),
      paymentDate: _formatApiPaymentDate(paymentDateController.text),
      paymentMethod: _mapApiPaymentMethod(selectedPaymentMethod),
      transactionReference: transactionIdController.text.trim(),
      notes: notesController.text.trim(),
    );
  }

  @override
  void dispose() {
    receiptNoController.dispose();
    transactionIdController.dispose();
    paymentDateController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.payment;
    final String invoiceNo = p?.invoice?.invoiceNumber ?? '-';
    final String clientName = p?.client?.name ?? p?.company?.name ?? '-';
    final String symbol = p?.invoice?.currency?.symbolNative ?? '₹';
    final double paidAmount = double.tryParse(p?.amount ?? '0') ?? 0.0;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: CustomSideDrawer(activeMenuId: 'payments'),
      body: Column(
        children: [
          SizedBox(height: 6.h),

          CustomAppBar(
            title: 'Edit Payment Receipt Details',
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
                  // Summary Card
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface.withOpacity(0.55),
                      borderRadius: BorderRadius.circular(14),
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
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.description_outlined,
                                    size: 16.sp,
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(width: 1.5.w),
                                  Flexible(
                                    child: Text(
                                      invoiceNo,
                                      style: TextStyle(
                                        fontSize: 14.5.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Flexible(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Icon(
                                    Icons.person_outline,
                                    size: 15.sp,
                                    color: AppColors.textSecondary,
                                  ),
                                  SizedBox(width: 1.w),
                                  Flexible(
                                    child: Text(
                                      clientName,
                                      textAlign: TextAlign.end,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: AppFonts.medium,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 1.2.h),
                          child: Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.primary.withOpacity(0.15),
                          ),
                        ),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Paid in this Receipt:',
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontFamily: AppFonts.medium,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              _formatCurrency(paidAmount, symbol: symbol),
                              style: TextStyle(
                                fontSize: 15.5.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 2.2.h),

                  // Receipt ID / Number *
                  CustomTextField(
                    label: 'Receipt ID / Number',
                    hintText: 'REC-2026-0001',
                    controller: receiptNoController,
                    prefixIcon: Icons.confirmation_number_outlined,
                  ),

                  SizedBox(height: 0.6.h),

                  Text(
                    'Custom receipt ID for GST filing compliance (must be unique per company).',
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      height: 1.3,
                      fontFamily: AppFonts.regular,
                      color: AppColors.textSecondary,
                    ),
                  ),

                  SizedBox(height: 2.h),

                  // Payment Date & Method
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
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please select a payment method';
                            }
                            return null;
                          },
                          value: selectedPaymentMethod,
                          items: paymentMethodList,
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

                  // Transaction / Reference ID (Optional)
                  CustomTextField(
                    label: 'Transaction / Reference ID (Optional)',
                    hintText: 'UTR number, Cheque number, Transaction ID...',
                    controller: transactionIdController,
                    prefixIcon: Icons.receipt_long_rounded,
                  ),

                  SizedBox(height: 2.h),

                  // Notes / Remarks (Optional)
                  CustomTextField(
                    label: 'Notes / Remarks (Optional)',
                    hintText: 'Additional notes for receipt...',
                    controller: notesController,
                    prefixIcon: Icons.note_add,
                    maxLines: 3,
                  ),

                  SizedBox(height: 3.h),

                  // Cancel & Save Changes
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
                          text: 'Save Changes',
                          icon: Icons.check_circle_outline,
                          iconAtStart: true,
                          height: 5.5.h,
                          fontSize: 14.5.sp,
                          onPressed: _saveChanges,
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
