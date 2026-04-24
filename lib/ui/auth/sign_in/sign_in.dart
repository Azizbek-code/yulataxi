import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final TextEditingController _emailController = TextEditingController();
  bool _obscure = false;

  final AuthController _authController = Get.find<AuthController>();

  @override
  void dispose() {
    super.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    final isValid = Validator.emailAndPassword(
      email: email,
      password: password,
    );

    if (isValid) {
      await _authController.login(email, password, context);
    } else {
      AppDialog.error(
        context: context,
        content: context.l10n!.requiredInput,
        title: context.l10n!.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        leading: AppDimens.height10,
        title: Text(
          context.l10n!.signInWitEmail,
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

                      // Email Input
                      Input(
                        text: context.l10n!.email,
                        controller: _emailController,
                      ),

                      // Password Input
                      Input(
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

                      AppDimens.height40,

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

                      AppDimens.height20,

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

                      SizedBox(
                        height: AppDimens.d56,
                        child: GestureDetector(
                          onTap: () => Get.offNamed(RouteName.signInWithPhone),
                          child: SizedBox(
                            height: 50,
                            width: 50,
                            child: Card(
                              elevation: 0,
                              shape: AppShape.circle,
                              color: AppColors.grey3,
                              child: AppIcon.call,
                            ),
                          ),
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
