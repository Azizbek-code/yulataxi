import 'dart:developer';
import 'dart:io';
import 'package:get/get.dart' hide FormData, MultipartFile;
import 'package:yula/core/all_file_path/all_file_path.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  late final LocaleController localeController;
  late String lang;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _phoneNumberController.text += "+9989";

    localeController = Get.find<LocaleController>();
  }

  File? _selectedPhotoFile;

  final Dio _dio = Dio(BaseOptions(baseUrl: AppAndpoint.baseUrl));

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedPhotoFile = File(pickedFile.path);
      });
    }
  }

  Future<void> registerUserWithPhoto({
    required BuildContext context,
    required String phoneNumber,
    required String language,
    required String name,
    required String email,
    required String password,
    File? photo,
  }) async {
    EasyLoading.show(status: "Ro'yxatdan o'tyapti...");

    try {
      // ✅ Phone formatni to'g'rilash (+ belgisini olib tashlash)
      final cleanPhone = phoneNumber.replaceAll('+', '').replaceAll(' ', '');

      log("SIGN UP REQUEST");
      log("name: $name");
      log("phone: $phoneNumber → $cleanPhone");
      log("$email");
      log("password: ${'*' * password.length}");
      log("language: $language");
      log("photo: ${photo != null ? 'Yes' : 'No'}");

      final formData = FormData.fromMap({
        "name": name,
        "phone": cleanPhone,
        "email": email,
        "password": password,
        "lang": language,
        if (photo != null)
          "photo": await MultipartFile.fromFile(
            photo.path,
            filename: photo.path.split('/').last,
          ),
      });

      final response = await _dio.post(
        "/auth/register",
        data: formData,
        options: Options(
          headers: {"Content-Type": "multipart/form-data"},
          validateStatus: (status) {
            return status != null &&
                (status >= 200 && status < 300 || status == 409);
          },
        ),
      );

      log("📥 SIGN UP RESPONSE");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      log("✅ Status: ${response.statusCode}");
      log("📦 Response: ${response.data}");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        // ✅ camelCase (backend format)
        final accessToken = data['accessToken'];
        final refreshToken = data['refreshToken'];
        final user = data['user'];

        log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
        log("💾 SAVING USER DATA");
        log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
        log("🔑 Access Token: ${accessToken?.substring(0, 20)}...");
        log("🔄 Refresh Token: ${refreshToken?.substring(0, 20)}...");
        log("👤 User ID: ${user?['id']}");
        log("📱 Phone: ${user?['phone']}");
        log("📧 Email: ${user?['email']}");
        log("👥 Role: ${user?['role']}");
        log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

        if (accessToken == null || refreshToken == null) {
          log("⚠️ Tokenlar null!");
          EasyLoading.showError("Token xatosi");
          return;
        }

        // Tokenlarni saqlash
        final storage = Get.find<SecureStorageService>();
        await storage.write('access_token', accessToken);
        await storage.write('refreshToken', refreshToken);
        
        // User ma'lumotlarini saqlash
        if (user != null) {
          await storage.write('userId', user['id'] ?? '');
          await storage.write('userRole', user['role'] ?? 'passenger');
          await storage.write(
            'userName',
            user['name_uz'] ?? user['name_ru'] ?? '',
          );
          await storage.write('userPhone', user['phone'] ?? '');
          await storage.write('userEmail', user['email'] ?? '');
        }

        log("✅ Tokenlar va user ma'lumotlari saqlandi");

        // ⚠️ MUHIM: AuthController state'larini yangilash
        final authController = Get.find<AuthController>();
        
        // ✅ Faqat authentication state'larini yangilash
        authController.isAuthenticated.value = true;
        authController.userRegisterCheck.value = true;
        authController.userRole.value = user?['role'] ?? 'passenger';
        
        log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
        log("✅ AuthController state'lari yangilandi");
        log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
        log("   isAuthenticated: ${authController.isAuthenticated.value}");
        log("   userRole: ${authController.userRole.value}");
        log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");

        try {
          final locationService = Get.find<LocationService>();
          final Position? position = await locationService.getCurrentLocation();
          log("📍 Location: ${position?.latitude}, ${position?.longitude}");
        } catch (e) {
          log("⚠️ Location error: $e");
        }

        EasyLoading.showSuccess("Ro'yxatdan o'tish muvaffaqiyatli!");
        
        // ⚠️ State yangilanishi uchun kichik delay
        await Future.delayed(const Duration(milliseconds: 500));
        if (!mounted) return;

        log("🏠 Home page'ga o'tish...");
        Get.offAllNamed(RoutePath.home);
      } else if (response.statusCode == 409) {
        // User allaqachon mavjud
        EasyLoading.showError("Bu foydalanuvchi allaqachon mavjud");
      } else {
        // Boshqa statuslar
        EasyLoading.showError("Xatolik: ${response.statusCode}");
      }
    } on DioException catch (e) {
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      log("❌ SIGN UP ERROR");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      log("🔴 Error type: ${e.type}");
      log("💬 Error message: ${e.message}");

      final response = e.response;
      if (response != null) {
        log("📥 Response status: ${response.statusCode}");
        log("📦 Response data: ${response.data}");
        log("🔍 Response headers: ${response.headers}");

        final status = response.statusCode;
        final message = response.data?['message'] ?? 'Xatolik yuz berdi';

        if (status == 409) {
          log("⚠️ 409: User already exists");
          EasyLoading.showError("Bu foydalanuvchi allaqachon mavjud!");
        } else if (status == 400) {
          log("⚠️ 400: Bad request - $message");
          EasyLoading.showError("Validation xatosi: $message");
        } else if (status == 404) {
          log("⚠️ 404: Endpoint not found");
          EasyLoading.showError("Server xatosi: Endpoint topilmadi");
        } else {
          log("⚠️ $status: Unknown error");
          EasyLoading.showError("Xatolik: $message");
        }
      } else {
        log("⚠️ No response from server");
        EasyLoading.showError("Server bilan bog'lanishda xatolik");
      }
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
    } catch (e, s) {
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      log("❌ UNKNOWN ERROR");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      log("Error: $e");
      log("Stacktrace: $s");
      log("━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━");
      EasyLoading.showError("Noma'lum xatolik yuz berdi!");
    } finally {
      EasyLoading.dismiss();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        leading: AppDimens.height10,
        action: [
          AppDimens.width20,
          IconButton(
            onPressed: () => openLanguageSheet(context),
            icon: buildLangIcon(context),
          ),
          AppDimens.width20,
        ],
        title: Text(
          context.l10n!.register,
          style: AppTextStyle.forAppBar,
          textAlign: TextAlign.center,
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: _pickPhoto,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundColor: AppColors.greyCircle,
                      backgroundImage: _selectedPhotoFile != null
                          ? FileImage(_selectedPhotoFile!)
                          : null,
                      child: _selectedPhotoFile == null ? AppIcon.user : null,
                    ),
                    AppDimens.height10,
                    Text(
                      context.l10n!.selectImage,
                      style: AppTextStyle.interLine,
                    ),
                  ],
                ),
              ),
              // AppDimens.height20,
              Input(text: context.l10n!.name, controller: _nameController),
              Input(
                isPhone: true,
                controller: _phoneNumberController,
                text: context.l10n!.phoneNumber,
              ),
              Input(text: context.l10n!.email, controller: _emailController),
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
              //   AppDimens.height20,
              Button(
                txt: context.l10n!.signUp,
                onTap: () async {
                  final email = _emailController.text.trim();
                  final name = _nameController.text.trim();
                  final phoneNumber = _phoneNumberController.text.trim();
                  final password = _passwordController.text.trim();

                  final isValid = Validator.emailAndPassword(
                    email: email,
                    name: name,
                    password: password,
                  );

                  if (isValid) {
                    log(
                      "yuborilgan l10n = ${localeController.currentLanguageName}",
                    );
                    await registerUserWithPhoto(
                      context: context,
                      name: name,
                      phoneNumber: phoneNumber,
                      email: email,
                      password: password,
                      language: localeController.currentLanguageName,
                      photo: _selectedPhotoFile,
                    );
                  } else {
                    AppDialog.error(
                      context: context,
                      content: context.l10n!.requiredInput,
                      title: context.l10n!.error,
                    );
                  }
                },
              ),
              AppDimens.height10,
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: context.l10n!.haveAccount,
                      style: AppTextStyle.inter400,
                    ),
                    TextSpan(
                      text: context.l10n!.signUp2,
                      style: AppTextStyle.inter400Green,
                      recognizer: TapGestureRecognizer()
                        ..onTap = () => Get.offAllNamed(RoutePath.signIn),
                    ),
                  ],
                ),
              ),

              AppDimens.height40,
            ],
          ),
        ),
      ),
    );
  }
}
