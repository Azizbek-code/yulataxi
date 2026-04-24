import 'package:get/get_navigation/get_navigation.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:flutter/services.dart';

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

class AddPromocod extends StatefulWidget {
  const AddPromocod({super.key});

  @override
  State<AddPromocod> createState() => _AddPromocodState();
}

class _AddPromocodState extends State<AddPromocod> {
  final TextEditingController _controller = TextEditingController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        leading: const BackButtonAppBar(),
        title: Text(context.l10n!.addPromocod, style: AppTextStyle.forAppBar),
      ),
      body: Padding(
        padding: AppDimens.p16,
        child: Column(
          children: [
            AppDimens.height80,
            Center(
              child: TextField(
                textCapitalization: TextCapitalization.characters,
                inputFormatters: [
                  UpperCaseTextFormatter(), // custom formatter (pastda bor)
                ],
                maxLength: 10,
                textAlign: TextAlign.center,
                style: AppTextStyle.promocodStyle,
                controller: _controller,
                decoration: InputDecoration(
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.green, width: 3.0),
                  ),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.green),
                  ),
                  counterText: "",
                  helperStyle: AppTextStyle.inter400Green2,
                ),
              ),
            ),
            AppDimens.spacer,
            Button(
              width: double.infinity,
              txt: context.l10n!.apply,
              onTap: () async {
                final text = _controller.text.trim();

                if (text.isEmpty || text.length != 10) {
                  Get.back();
                }
                Get.back(result: text);

                debugPrint(_controller.text);
              },
            ),
            AppDimens.height30,
          ],
        ),
      ),
    );
  }
}
