import 'dart:developer';

import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class SignInWithPhone extends StatefulWidget {
  const SignInWithPhone({super.key});

  @override
  State<SignInWithPhone> createState() => _SignInWithPhoneState();
}

class _SignInWithPhoneState extends State<SignInWithPhone> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  bool _obscure = false;

  final AuthController _authController = Get.find<AuthController>();

  @override
  void dispose() {
    super.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
  }

  Future<void> _handleLogin() async {
    final rawPhone = _phoneController.text.trim();
    final password = _passwordController.text.trim();
    log("phone number  $rawPhone");

    log("phone number len ${rawPhone.length}");
    if (rawPhone.isEmpty || password.isEmpty) {
      AppDialog.error(
        context: context,
        content: context.l10n!.requiredInput,
        title: context.l10n!.error,
      );
      return;
    }
    await _authController.loginWithPhoneNumber(
      context: context,
      phoneNumber: rawPhone,
      password: password,
    );
  }

  @override
  void initState() {
    super.initState();
    _phoneController.text += "+9989";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        leading: AppDimens.height10,
        action: [
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: AppColors.transparent,
                builder: (context) => const LanguageContainer(),
              );
            },
            icon: buildLangIcon(context),
          ),
        ],
        title: Text(
          context.l10n!.signInWithPhone,
          style: AppTextStyle.forAppBar,
        ),
      ),
      body: Padding(
        padding: AppDimens.p12,
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: AppDimens.d303,
                  height: 650,
                  child: Column(
                    children: [
                      AppDimens.height40,

                      Input(
                        max: 13,
                        hintText: context.l10n!.inputPhone,
                        text: context.l10n!.phoneNumber,
                        isPhone: true,
                        controller: _phoneController,
                      ),

                      // Password Input
                      Input(
                        hintText: context.l10n!.inputPassword,
                        controller: _passwordController,
                        obscureText: _obscure,
                        text: context.l10n!.parol,
                        icon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscure = !_obscure;
                            });
                          },
                          icon: Icon(
                            _obscure ? Icons.visibility_off : Icons.visibility,
                            color: AppColors.greey,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.bottomRight,
                        child: TextButton(
                          onPressed: () async {
                            Get.toNamed(RoutePath.forgotPassword);
                          },
                          child: Text(
                            context.l10n!.forgotPassword,
                            style: AppTextStyle.inter400Green,
                          ),
                        ),
                      ),

                      AppDimens.height20,

                      Obx(
                        () => Button(
                          txt: _authController.isLoading.value
                              ? context.l10n!.loading
                              : context.l10n!.signUp2,
                          onTap: _authController.isLoading.value
                              ? () {}
                              : _handleLogin,
                        ),
                      ),

                      SizedBox(
                        width: AppDimens.d303,
                        height: AppDimens.d71,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(child: CustomLine.divider1()),
                            Text(
                              context.l10n!.signUpInfo,
                              textAlign: TextAlign.center,
                              style: AppTextStyle.headingw700,
                            ),
                            AppDimens.width5,
                            Expanded(child: CustomLine.divider1()),
                          ],
                        ),
                      ),

                      AppDimens.height10,
                      Center(
                        child: IconButton(
                          icon: AppIcon.gmail,
                          onPressed: () => Get.offNamed(RouteName.signIn),

                          highlightColor: AppColors.greey,
                        ),
                      ),
                      AppDimens.spacer,

                      // Sign Up Link
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: context.l10n!.accaount,
                              style: AppTextStyle.inter400,
                            ),
                            TextSpan(
                              text: context.l10n!.register,
                              style: AppTextStyle.inter400Green,
                              recognizer: TapGestureRecognizer()
                                ..onTap = () =>
                                    Get.offAllNamed(RoutePath.signUp),
                            ),
                          ],
                        ),
                      ),

                      AppDimens.height40,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
