import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/widget_extensions.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:sizer/sizer.dart';

class CreateUpdateTechnicians extends StatefulWidget {
  bool isEdite;
   CreateUpdateTechnicians({super.key,this.isEdite = false});

  @override
  State<CreateUpdateTechnicians> createState() => _CreateUpdateTechniciansState();
}

class _CreateUpdateTechniciansState extends State<CreateUpdateTechnicians> {

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'technicians'),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),
              CustomAppBar(
                title: widget.isEdite ? 'Update Technicians' : 'Create Technicians',
                isRightMenu: true,
                isBack: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ).paddingSymmetric(horizontal: 4.w),

              SizedBox(height: 2.h,),


            ],
          )
        ],
      ),
    );
  }
}
