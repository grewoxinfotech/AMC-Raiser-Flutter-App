import 'package:flutter/material.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:sizer/sizer.dart';
import 'package:intl/intl.dart';

class CreateInvoice extends StatefulWidget {
  const CreateInvoice({super.key});

  @override
  State<CreateInvoice> createState() => _CreateInvoiceState();
}

class _CreateInvoiceState extends State<CreateInvoice> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController invoiceNumberController =
      TextEditingController(text: 'INV-2026-0004');

  final TextEditingController issueDateController = TextEditingController();
  final TextEditingController dueDateController = TextEditingController();
  final TextEditingController customerNotesController = TextEditingController();
  final TextEditingController termsController = TextEditingController(
    text:
    '1. Payment is due within 15 days of invoice date.\n2. In case of delayed payment, standard interest may apply.\n3. Goods or services once billed are subject to local jurisdiction.',
  );
  final TextEditingController discountController =
  TextEditingController(text: '0');

  String? selectedClient = 'Ramesh Patel (9825012345)';
  String? selectedContract = 'AMC-GREW-1009 (OT & Stretcher Bed Elevator)';
  String? selectedStatus = 'Unpaid (Pending Payment)';

  late List<BillableItemModel> billableItems;

  final List<Map<String, String>> existingEquipments = [
    {
      'title': 'OT & Stretcher Bed Elevator (16 Passenger)',
      'subtitle': 'Schindler | SCH-5500-MED | S/N: SN-SCH-2024-8841',
      'price': '12000',
    },
    {
      'title': 'Daikin VRV IV Central AC Plant',
      'subtitle': 'Daikin | RXYQ24TY1 | S/N: DK-VRV-99214A',
      'price': '16500',
    },
    {
      'title': 'Otis High-Speed Commercial Elevator (13 Passenger)',
      'subtitle': 'Otis | Gen2 Life MRL | S/N: OT-G2-2023-5512',
      'price': '15000',
    },
    {
      'title': 'Blue Star Ductable Commercial AC Unit',
      'subtitle': 'Blue Star | DS1100R | S/N: BS-DCT-84721',
      'price': '8500',
    },
    {
      'title': 'General AMC Maintenance Service Charge',
      'subtitle': 'Routine Service & Preventive Inspection',
      'price': '2500',
    },
  ];
  String? selectedTaxRate;
  final List<String> taxRateList = [
    'No Tax (0%)',
    'GST 5%',
    'GST 12%',
    'GST 18%',
    'GST 28%',
  ];

  @override
  void initState() {
    super.initState();

    final today = DateFormat('dd-MM-yyyy').format(DateTime.now());

    issueDateController.text = today;
    dueDateController.text = today;

    billableItems = [
      BillableItemModel(
        description: 'OT & Stretcher Bed Elevator (16 Passenger)',
        qty: '1',
        price: '12000',
      ),
    ];
  }

  @override
  void dispose() {
    invoiceNumberController.dispose();
    issueDateController.dispose();
    dueDateController.dispose();
    customerNotesController.dispose();
    termsController.dispose();
    discountController.dispose();

    for (var item in billableItems) {
      item.dispose();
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
    if (selectedTaxRate == 'GST 5%') return 5;
    if (selectedTaxRate == 'GST 12%') return 12;
    if (selectedTaxRate == 'GST 18%') return 18;
    if (selectedTaxRate == 'GST 28%') return 28;
    return 0;
  }

  // 4. Tax Amount Calculation
  double get taxAmount {
    final double taxableAmount = subTotalAmount - discountAmount;
    return (taxableAmount * taxPercentage) / 100;
  }

  // 5. Grand Total Calculation
  double get grandTotalAmount {
    return (subTotalAmount - discountAmount) + taxAmount;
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
                title: 'Create Invoice',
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

                            CustomDropdown<String>(
                              label: 'Client',
                              hintText: 'Select Client',
                              value: selectedClient,
                              items: const [
                                'Ramesh Patel (9825012345)',
                                'Jignesh Shah (9879054321)',
                              ],
                              itemLabel: (item) => item,
                              isSearch: true,
                              onChanged: (val) {
                                setState(() {
                                  selectedClient = val;
                                });
                              },
                            ),

                            SizedBox(height: 1.4.h),

                            // Client Information Card
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 3.5.w,
                                vertical: 1.4.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primarySurface.withOpacity(0.6),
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
                                          'Ramesh Patel',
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
                                        '9825012345',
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
                                          'contact@shreeramhospital.com',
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
                                          'Near Ring Road, Kalawad Road, Rajkot, Gujarat',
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

                            SizedBox(height: 2.h),

                            CustomDropdown<String>(
                              label: 'Link to AMC Contract (Optional)',
                              hintText: 'Select AMC Contract',
                              value: selectedContract,
                              items: const [
                                'AMC-GREW-1009 (OT & Stretcher Bed Elevator)',
                                'AMC-GREW-1010 (Daikin VRV IV Central AC Plant)',
                              ],
                              itemLabel: (item) => item,
                              isSearch: true,
                              onChanged: (val) {
                                setState(() {
                                  selectedContract = val;
                                });
                              },
                            ),

                            SizedBox(height: 2.h),

                            CustomDropdown<String>(
                              label: 'Status',
                              hintText: 'Select Status',
                              value: selectedStatus,
                              items: const [
                                'Unpaid (Pending Payment)',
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
                          ],
                        ),
                      ),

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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Tax Rate',
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontFamily: AppFonts.medium,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                SizedBox(
                                  width: 44.w,
                                  child: CustomDropdown<String>(
                                    label: '',
                                    hintText: 'Select Tax',
                                    value: selectedTaxRate,
                                    items: taxRateList,
                                    itemLabel: (item) => item,
                                    isSearch: false,
                                    onChanged: (val) {
                                      setState(() {
                                        selectedTaxRate = val;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),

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
                              onPressed: () {},
                            ),
                          ),

                          SizedBox(width: 3.w,),
                          Expanded(
                            child: CustomButton(
                              text: 'Create Invoice',
                              height: 6.h,
                              fontSize: 15.sp,
                              onPressed: () {},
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
      padding: EdgeInsets.all(3.5.w),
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
          // Equipment / Description Dropdown
          CustomDropdown<String>(
            label: 'Equipment / Description',
            hintText: 'Select Equipment or Item',
            value: item.selectedEquipmentTitle.isNotEmpty
                ? item.selectedEquipmentTitle
                : null,
            items: existingEquipments.map((e) => e['title']!).toList(),
            itemLabel: (title) => title,
            isSearch: true,
            onChanged: (val) {
              if (val != null) {
                setState(() {
                  item.selectedEquipmentTitle = val;
                  item.descController.text = val;
                  final selectedEq = existingEquipments.firstWhere(
                    (e) => e['title'] == val,
                    orElse: () => {},
                  );
                  if (selectedEq.isNotEmpty) {
                    item.priceController.text = selectedEq['price'] ?? '0';
                  }
                });
              }
            },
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
}

// Billable Item Model
class BillableItemModel {
  String selectedEquipmentTitle;
  final TextEditingController descController;
  final TextEditingController qtyController;
  final TextEditingController priceController;

  BillableItemModel({
    String description = '',
    String qty = '1',
    String price = '0',
  })  : selectedEquipmentTitle = description,
        descController = TextEditingController(text: description),
        qtyController = TextEditingController(text: qty),
        priceController = TextEditingController(text: price);

  double get total {
    final double q = double.tryParse(qtyController.text.trim()) ?? 0;
    final double p = double.tryParse(priceController.text.trim()) ?? 0;
    return q * p;
  }

  void dispose() {
    descController.dispose();
    qtyController.dispose();
    priceController.dispose();
  }
}
