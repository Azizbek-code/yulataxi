import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final TextEditingController _phoneController = TextEditingController();
  final AuthController _authController = Get.find<AuthController>();

  @override
  void initState() {
    super.initState();
    _phoneController.text = "+998";
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        leading: const BackButton(),
        title: Text(context.l10n!.forgotPassword),
      ),
      body: Padding(
        padding: AppDimens.p12,
        child: Column(
          children: [
            AppDimens.height40,
            Text(
              "Parolni tiklash uchun telefon raqamingizni kiriting",
              style: AppTextStyle.inter400,
              textAlign: TextAlign.center,
            ),
            AppDimens.height20,
            Input(
              isPhone: true,
              controller: _phoneController,
              text: context.l10n!.phoneNumber,
              hintText: "+998901234567",
            ),
            AppDimens.height20,
            Obx(() => Button(
              width: double.infinity,
              txt: _authController.isLoading.value ? "Yuborilmoqda..." : "Kodni yuborish",
              onTap: () {
                final phone = _phoneController.text.trim();
                if (phone.length < 9) {
                  Get.snackbar("Xato", "Telefon raqamini kiriting", backgroundColor: AppColors.red, colorText: Colors.white);
                  return;
                }
                _authController.sendResetOtp(phone);
              },
            )),
          ],
        ),
      ),
    );
  }
}
