import 'package:flutter/services.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class SearchField extends StatelessWidget {
  final String? hinteText;
  final TextEditingController controller;
  final Widget? rightIcon;
  final ValueChanged<String> onChanged;

  const SearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.rightIcon,
    this.hinteText,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      color: AppColors.white,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          focusedBorder: OutlineInputBorder(
            borderRadius: AppDimens.borderRadiusCircular16,
            borderSide: const BorderSide(color: AppColors.transparent),
          ),
          prefixIcon: rightIcon,
          hintText: hinteText ?? context.l10n!.permissionLocation,
          filled: true,
          fillColor: AppColors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(
            borderRadius: AppDimens.borderRadiusCircular16,
            borderSide: const BorderSide(color: AppColors.white),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppDimens.borderRadiusCircular16,
            borderSide: const BorderSide(color: AppColors.white),
          ),
        ),
      ),
    );
  }
}

class ModernInput extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final bool obscureText;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  const ModernInput({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.obscureText = false,
    this.suffix,
    this.keyboardType,
    this.inputFormatters,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey[800],
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.grey[400],
              fontWeight: FontWeight.normal,
            ),
            filled: true,
            fillColor: const Color(0xFFF5F7FA),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            suffixIcon: suffix,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.green, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.redAccent, width: 1),
            ),
          ),
        ),
      ],
    );
  }
}

class Input extends StatelessWidget {
  final int? max;
  final int? min;
  final bool? isPhone;
  final Widget? leftWidget;
  final String text;
  final String? hintText;
  final VoidCallback? onFocus;
  final TextEditingController controller;
  final bool obscureText;
  final Widget? icon;

  const Input({
    super.key,
    required this.text,
    this.obscureText = false,
    this.icon,
    required this.controller,
    this.isPhone,
    this.hintText,
    this.max,
    this.min,
    this.onFocus,
    this.leftWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppDimens.pOnlyLeft12,
          child: Text(text, style: AppTextStyle.heading3ptSans),
        ),
        SizedBox(
          width: AppDimens.d303,
          height: AppDimens.d71,
          child: TextField(
            maxLength: max,
            controller: controller,
            obscureText: obscureText,
            keyboardType: isPhone == true
                ? TextInputType.number
                : TextInputType.text,
            inputFormatters: isPhone == true
                ? [
                    FilteringTextInputFormatter.allow(RegExp(r'[\+0-9]')),
                    LengthLimitingTextInputFormatter(13),
                  ]
                : [],
            decoration: InputDecoration(
              prefixIcon: leftWidget,
              hintText: hintText,
              counterText: "",
              filled: true,
              fillColor: AppColors.grey2,
              suffixIcon: icon,
              focusedBorder:const  OutlineInputBorder(
                borderSide: BorderSide(width: 2.0, color: AppColors.greey),
                borderRadius: BorderRadius.all(AppDimens.r15),
              ),
              enabledBorder:const OutlineInputBorder(
                borderSide: BorderSide(
                  width: 2.0,
                  color: AppColors.borderColor,
                ),
                borderRadius: BorderRadius.all(AppDimens.r15),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Widget inputField(
  TextEditingController conntroller,
  String label, {
  int? maxLength,
  bool? border,
  bool? isNumber,
  TextInputType keyboardType = TextInputType.text,
  required Function(String) onChanged,
}) {
  return Padding(
    padding: AppDimens.symetricVertical8,
    child: TextField(
      controller: conntroller,
      inputFormatters: isNumber != null
          ? [FilteringTextInputFormatter.digitsOnly]
          : [],
      onChanged: onChanged,
      maxLength: maxLength,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        border: border == null
            ? OutlineInputBorder(borderRadius: AppShape.borderRadiusCircular12)
            : null,
      ),
    ),
  );
}
