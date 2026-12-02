import 'package:flutter/material.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:sizer/sizer.dart';

class CustomTextField extends StatefulWidget {
  final String label;
  final String hintText;
  final IconData prefixIcon;
  final bool isPassword;
  final TextInputType inputType;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final Function(String)? onChanged;
  final bool isFilter;
  final VoidCallback? onFilterChange;
  final VoidCallback? onTap;
  final bool isReadOnly;
  final int? maxLength;
  final int? maxLines;
  final int? minLines;

  const CustomTextField({
    Key? key,
    required this.label,
    required this.hintText,
    required this.prefixIcon,
    required this.controller,
    this.isPassword = false,
    this.inputType = TextInputType.text,
    this.validator,
    this.onChanged,
    this.isFilter = false,
    this.onFilterChange,
    this.onTap,
    this.maxLength,
    this.isReadOnly = false,
    this.maxLines,
    this.minLines,
  }) : super(key: key);

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    final bool isMultiline =
        !_obscureText &&
            ((widget.maxLines != null && widget.maxLines! > 1) ||
                (widget.minLines != null && widget.minLines! > 1));

    final int? effectiveMinLines = _obscureText
        ? 1
        : (widget.minLines ?? (widget.maxLines != null && widget.maxLines! > 1 ? widget.maxLines : 1));

    final int? effectiveMaxLines = _obscureText
        ? 1
        : (widget.maxLines ?? (widget.minLines != null && widget.minLines! > 1 ? widget.minLines : 1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.trim().isNotEmpty) ...[
          Text(
            widget.label,
            style: TextStyle(
              fontSize: 15.sp,
              fontFamily: AppFonts.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 1.h),
        ],

        TextFormField(
          controller: widget.controller,

          keyboardType: isMultiline
              ? TextInputType.multiline
              : widget.inputType,

          textInputAction: isMultiline
              ? TextInputAction.newline
              : TextInputAction.done,

          obscureText: _obscureText,

          onChanged: widget.onChanged,
          validator: widget.validator,
          onTap: widget.onTap,
          readOnly: widget.isReadOnly,
          maxLength: widget.maxLength,

          maxLines: effectiveMaxLines,
          minLines: effectiveMinLines,

          textAlignVertical: isMultiline
              ? TextAlignVertical.top
              : TextAlignVertical.center,

          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.textPrimary,
            fontFamily: AppFonts.regular,
          ),

          decoration: InputDecoration(
            alignLabelWithHint: isMultiline,
            hintText: widget.hintText,

            hintStyle: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textSecondary,
              fontFamily: AppFonts.semiBold,
            ),

            prefixIcon: isMultiline
                ? Container(
                    alignment: Alignment.topCenter,
                    width: 12.w,
                    padding: EdgeInsets.only(top: 1.4.h),
                    child: Icon(
                      widget.prefixIcon,
                      color: AppColors.primary,
                      size: 20.sp,
                    ),
                  )
                : Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3.w),
                    child: Icon(
                      widget.prefixIcon,
                      color: AppColors.primary,
                      size: 20.sp,
                    ),
                  ),

            prefixIconConstraints: BoxConstraints(
              minWidth: 12.w,
            ),

            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscureText
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: 18.sp,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                  )
                : (widget.isFilter
                    ? IconButton(
                        icon: Icon(
                          Icons.filter_list,
                          size: 18.sp,
                          color: AppColors.primary,
                        ),
                        onPressed: widget.onFilterChange,
                      )
                    : null),

            filled: true,
            fillColor: Colors.white,

            contentPadding: EdgeInsets.symmetric(
              horizontal: 4.w,
              vertical: 1.6.h,
            ),

            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
                width: 1,
              ),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.grey.shade300,
                width: 1,
              ),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),

            errorStyle: TextStyle(
              fontSize: 13.5.sp,
              fontFamily: AppFonts.medium,
              color: Colors.red,
            ),

            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Colors.red,
                width: 1,
              ),
            ),

            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Colors.red,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
