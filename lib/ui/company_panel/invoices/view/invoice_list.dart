
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/company_panel/invoices/view/create_invoice.dart';
import 'package:raiser_amc/ui/company_panel/invoices/view/record_client_payment_screen.dart';
import 'package:raiser_amc/ui/company_panel/invoices/view/update_incvoice.dart';
import 'package:raiser_amc/ui/company_panel/invoices/widget/invoice_card_widget.dart';
import 'package:sizer/sizer.dart';

class InvoiceList extends StatefulWidget {
  const InvoiceList({super.key});

  @override
  State<InvoiceList> createState() => _InvoiceListState();
}

class _InvoiceListState extends State<InvoiceList> {
  final GlobalKey<ScaffoldState> _scaffoldKey =
  GlobalKey<ScaffoldState>();

  final TextEditingController searchController =
  TextEditingController();

  final List<Map<String, String>> allInvoices = [
    {
      'invoiceNo': 'INV-2026-0003',
      'status': 'Cancelled',
      'organizationName': 'Shree Ram Hospital & Trauma Centre',
      'clientName': 'Ramesh Patel',
      'contractNo': '',
      'dueDate': '12/4/2026',
      'totalAmount': '₹1,180',
      'paidAmount': '',
      'dueAmount': '',
    },
    {
      'invoiceNo': 'INV-GREW-8009',
      'status': 'Paid',
      'organizationName': 'Shree Ram Hospital & Trauma Centre',
      'clientName': 'Ramesh Patel',
      'contractNo': 'AMC-GREW-1009',
      'dueDate': '11/28/2026',
      'totalAmount': '₹12,000',
      'paidAmount': '₹12,000',
      'dueAmount': '₹0',
    },
    {
      'invoiceNo': 'INV-GREW-8010',
      'status': 'Partially Paid',
      'organizationName': 'Akshar Heights Commercial Hub',
      'clientName': 'Jignesh Shah',
      'contractNo': 'AMC-GREW-1010',
      'dueDate': '11/28/2026',
      'totalAmount': '₹16,500',
      'paidAmount': '₹5,000',
      'dueAmount': '₹11,500',
    },
  ];

  late List<Map<String, String>> filteredInvoices;

  @override
  void initState() {
    super.initState();
    filteredInvoices = List<Map<String, String>>.from(allInvoices);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void _filterInvoices(String query) {
    final trimmedQuery = query.trim().toLowerCase();

    setState(() {
      if (trimmedQuery.isEmpty) {
        filteredInvoices =
        List<Map<String, String>>.from(allInvoices);
      } else {
        filteredInvoices = allInvoices.where((invoice) {
          return invoice.values.any(
                (value) => value.toLowerCase().contains(trimmedQuery),
          );
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,

      drawer: CustomSideDrawer(
        activeMenuId: 'invoices',
      ),
      bottomNavigationBar: const CustomBottomBar(selected: -4),
      floatingActionButtonLocation:
      FloatingActionButtonLocation.endFloat,

      floatingActionButton: CustomButton(
        text: 'Add Invoices',
        icon: Icons.add_rounded,
        iconAtStart: true,
        width: 50.w,
        height: 5.6.h,
        fontSize: 14.5.sp,
        onPressed: () {
          Get.to(()=>CreateInvoice());
        },
      ),

      body: Column(
        children: [
          SizedBox(height: 6.h),

          CustomAppBar(
            title: 'Invoices',
            isMenu: true,
            onMenuTap: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),

          SizedBox(height: 2.h),

          CustomTextField(
            label: '',
            hintText: 'Search Invoices....',
            prefixIcon: Icons.search,
            controller: searchController,
            onChanged: _filterInvoices,
          ),

          SizedBox(height: 1.5.h),

          Expanded(
            child: filteredInvoices.isEmpty
                ? Center(
              child: Text(
                'No Invoices Found',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontFamily: AppFonts.medium,
                  color: AppColors.textSecondary,
                ),
              ),
            )
                : ListView.builder(
              padding: EdgeInsets.only(
                top: 0.5.h,
                bottom: 10.h,
              ),
              itemCount: filteredInvoices.length,
              itemBuilder: (context, index) {
                final item = filteredInvoices[index];

                return InvoiceCardWidget(
                  invoiceNo: item['invoiceNo'] ?? '',
                  status: item['status'] ?? '',
                  organizationName:
                  item['organizationName'] ?? '',
                  clientName: item['clientName'] ?? '',
                  contractNo: item['contractNo'] ?? '',
                  dueDate: item['dueDate'] ?? '',
                  totalAmount: item['totalAmount'] ?? '',
                  paidAmount: item['paidAmount'] ?? '',
                  dueAmount: item['dueAmount'] ?? '',

                  onPaymentTap: () {
                    Get.to(()=>RecordClientPaymentScreen());
                  },

                  onDownloadTap: () {
                    // Download PDF invoice
                  },

                  onEditTap: () {
                    Get.to(()=> UpdateInvoice());
                  },
                );
              },
            ),
          ),
        ],
      ).paddingSymmetric(
        horizontal: 4.w,
        vertical: 1.h,
      ),
    );
  }
}
