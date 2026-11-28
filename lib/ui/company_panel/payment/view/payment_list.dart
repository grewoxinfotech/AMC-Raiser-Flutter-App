import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/company_panel/payment/view/create_record_client_payment.dart';
import 'package:raiser_amc/ui/company_panel/payment/view/update_record_client_payment.dart';
import 'package:raiser_amc/ui/company_panel/payment/widget/payment_card_widget.dart';
import 'package:sizer/sizer.dart';

class PaymentList extends StatefulWidget {
  const PaymentList({super.key});

  @override
  State<PaymentList> createState() => _PaymentListState();
}

class _PaymentListState extends State<PaymentList> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController searchController = TextEditingController();

  // Sample Payment Data
  final List<Map<String, dynamic>> allPayments = [
    {
      'receiptNo': 'REC-2026-0001',
      'status': 'Success',
      'clientName': 'Jignesh Shah',
      'clientPhone': '9879054321',
      'invoiceNo': 'INV-GREW-8010',
      'contractNo': 'AMC-GREW-1010',
      'dateObj': DateTime(2026, 11, 19),
      'paymentDate': '19 Nov 2026',
      'paymentMethod': 'UPI',
      'amount': '₹5,000',
    },
    {
      'receiptNo': 'REC-2026-0002',
      'status': 'Success',
      'clientName': 'Ramesh Patel',
      'clientPhone': '9825012345',
      'invoiceNo': 'INV-GREW-8009',
      'contractNo': 'AMC-GREW-1009',
      'dateObj': DateTime(2026, 11, 22),
      'paymentDate': '22 Nov 2026',
      'paymentMethod': 'Bank Transfer',
      'amount': '₹12,000',
    },
    {
      'receiptNo': 'REC-2026-0003',
      'status': 'Pending',
      'clientName': 'Ramesh Patel',
      'clientPhone': '9825012345',
      'invoiceNo': 'INV-2026-0004',
      'contractNo': '',
      'dateObj': DateTime(2026, 11, 27),
      'paymentDate': '27 Nov 2026',
      'paymentMethod': 'Cheque',
      'amount': '₹4,500',
    },
  ];

  late List<Map<String, dynamic>> filteredPayments;

  @override
  void initState() {
    super.initState();

    // Initially show all payments
    filteredPayments = List<Map<String, dynamic>>.from(allPayments);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Search / Filter Payments
  void _filterPayments(String query) {
    final trimmed = query.trim().toLowerCase();

    setState(() {
      if (trimmed.isEmpty) {
        filteredPayments = List<Map<String, dynamic>>.from(allPayments);
      } else {
        filteredPayments = allPayments.where((item) {
          return item['receiptNo'].toString().toLowerCase().contains(trimmed) ||
              item['clientName'].toString().toLowerCase().contains(trimmed) ||
              item['clientPhone'].toString().toLowerCase().contains(trimmed) ||
              item['invoiceNo'].toString().toLowerCase().contains(trimmed) ||
              item['contractNo'].toString().toLowerCase().contains(trimmed) ||
              item['paymentMethod'].toString().toLowerCase().contains(
                trimmed,
              ) ||
              item['status'].toString().toLowerCase().contains(trimmed) ||
              item['paymentDate'].toString().toLowerCase().contains(trimmed) ||
              item['amount'].toString().toLowerCase().contains(trimmed);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: CustomSideDrawer(activeMenuId: 'payments'),
      floatingActionButtonLocation:
      FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: const CustomBottomBar(selected: -5),
      floatingActionButton: CustomButton(
        text: 'Record Payments',
        icon: Icons.add_rounded,
        iconAtStart: true,
        width: 50.w,
        height: 5.6.h,
        fontSize: 14.5.sp,

        onPressed: () {
          Get.to(()=>CreateRecordClientPayment());
        },
      ),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),

              CustomAppBar(
                title: 'Payments',
                isMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),

              SizedBox(height: 2.h),

              CustomTextField(
                label: '',
                hintText: 'Search Payments.....',
                prefixIcon: Icons.search,
                controller: searchController,
                onChanged: _filterPayments,
              ),

              SizedBox(height: 2.h),

              Expanded(
                child: filteredPayments.isEmpty
                    ? Center(
                        child: Text(
                          'No Payments Found',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontFamily: AppFonts.medium,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.builder(

                        padding: EdgeInsets.only(top: 0.5.h, bottom: 3.h),
                        itemCount: filteredPayments.length,
                        itemBuilder: (context, index) {
                          final item = filteredPayments[index];

                          return PaymentCardWidget(
                            receiptNo: item['receiptNo'].toString(),
                            status: item['status'].toString(),
                            clientName: item['clientName'].toString(),
                            clientPhone: item['clientPhone'].toString(),
                            invoiceNo: item['invoiceNo'].toString(),
                            contractNo: item['contractNo'].toString(),
                            paymentDate: item['paymentDate'].toString(),
                            paymentMethod: item['paymentMethod'].toString(),
                            amount: item['amount'].toString(),

                            onCallTap: () {},

                            onInvoiceTap: () {},

                            onPrintTap: () {},

                            onDownloadTap: () {},

                            onEditTap: () {
                              Get.to(()=>UpdateRecordClientPayment());
                            },
                          );
                        },
                      ),
              ),
            ],
          ).paddingSymmetric(horizontal: 4.w, vertical: 1.h),
        ],
      ),
    );
  }
}
