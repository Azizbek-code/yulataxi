import 'dart:developer';

import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/core/services/notification_service.dart';
import 'package:yula/core/widgets/card/card.dart';

String? userImg;

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final __notificationService = Get.find<NotificationPermissionService>();
  final _storage = Get.find<SecureStorageService>();
  bool isSwitched = false;
  bool isLoading = true;
  String? errorMessage;

  String name = '';
  String email = '';
  String phone = '';
  String? photoUrl;
  String? role;

  @override
  void initState() {
    super.initState();
    _checkPermission();
    _getUserProfile();
  }

  Future<void> _checkPermission() async {
    final granted = await __notificationService.isGranted();
    setState(() => isSwitched = granted);
  }

  Future<void> _toggleSwitch(bool value) async {
    if (value) {
      final granted = await __notificationService.requestPermission();
      setState(() => isSwitched = granted);
    } else {
      setState(() => isSwitched = false);
      openAppSettings();
    }
  }

  /// 🔹 API orqali foydalanuvchini olish
  Future<void> _getUserProfile() async {
    try {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });

      // ✅ Tokenni SecureStorage orqali olish
      final token = await _storage.read('access_token');
      if (token == null || token.isEmpty) {
        throw Exception('Token topilmadi. Iltimos, qayta kiring.');
      }

      final dio = Dio(
        BaseOptions(
          baseUrl: AppAndpoint.baseUrl,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      final response = await dio.get(AppAndpoint.userMe);
      log(" profile response code ${response.statusCode}");
      log(" profile response code ${response.data}");

      if (response.statusCode == 200 && response.data['success'] == true) {
        final user = response.data['data']['user'];
        if (mounted) {
          setState(() {
            name = user['name_uz'] ?? 'No name';
            email = user['email'] ?? '';
            phone = user['phone'] ?? '';
            photoUrl = user['profile_photo'];
            userImg = user['profile_photo'];
            role = user['role'] ?? '';
            isLoading = false;
          });
        }
      } else {
        throw Exception('Foydalanuvchi ma’lumotlarini yuklab bo‘lmadi');
      }
    } catch (e, s) {
      debugPrint('❌ Xatolik: $e');
      debugPrint('❌ Xatolik: $s');

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        leading: const BackButtonAppBar(),
        action: [
          IconButton.filled(
            style: ButtonStyle(
              backgroundColor: WidgetStatePropertyAll(AppColors.green),
            ),
            onPressed: () {
              final user = UserEditModel(name: name, email: email);
              Get.toNamed(RoutePath.edtProfil, arguments: user);
            },
            icon: AppIcon.edit2,
          ),
        ],
      ),
      backgroundColor: AppColors.white,
      body: Padding(
        padding: AppDimens.p12,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : errorMessage != null
            ? Center(child: Text('Error: $errorMessage'))
            : _buildProfileBody(context),
      ),
    );
  }

  Widget _buildProfileBody(BuildContext context) {
    return Column(
      children: [
        AppDimens.height40,
        CircleAvatar(
          radius: AppDimens.d40,
          backgroundColor: AppColors.greyCircle,
          child: ClipOval(
            child: (photoUrl != null && photoUrl!.isNotEmpty)
                ? Image.network(
                    "${AppAndpoint.baseUrl}/$photoUrl",
                    fit: BoxFit.cover,
                    width: AppDimens.d82,
                    height: AppDimens.d82,
                    errorBuilder: (context, error, stackTrace) {
                      return Center(child: AppIcon.user);
                    },
                  )
                : Center(child: AppIcon.user),
          ),
        ),
        AppDimens.height10,
        Text(name, style: AppTextStyle.heading3ptSans),
        AppDimens.height20,
        Card(
          elevation: 4,
          color: AppColors.white,
          shadowColor: AppColors.black,
          child: Column(
            children: [
              ProfileCard(title: phone, icon: AppIcon.phone),
              CustomLine.profileLine,
              ProfileCard(title: email, icon: AppIcon.mail),
              CustomLine.profileLine,
              ProfileCard(title: name, icon: AppIcon.profile),

              ProfileCard(title: role ?? "role null", icon: AppIcon.profile),
              AppDimens.height10,
            ],
          ),
        ),
        AppDimens.height40,
        _buildNotificationSwitch(),
        AppDimens.spacer,
        Button(
          width: double.infinity,
          txt: context.l10n!.goToHome,
          onTap: () => Get.offAllNamed(RouteName.home),
        ),
        AppDimens.height40,
      ],
    );
  }

  Widget _buildNotificationSwitch() {
    return SizedBox(
      height: AppDimens.d60,
      child: Row(
        children: [
          AppDimens.width10,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                context.l10n!.notification,
                style: const TextStyle(fontSize: 16),
              ),
              Text(
                context.l10n!.notificationPermission,
                style: TextStyle(fontSize: 12, color: AppColors.greey),
              ),
            ],
          ),
          AppDimens.spacer,
          Switch(
            value: isSwitched,
            onChanged: _toggleSwitch,
            activeColor: AppColors.green,
            activeTrackColor: AppColors.green.withOpacity(0.3),
            trackOutlineColor: const WidgetStatePropertyAll(
              AppColors.transparent,
            ),
            inactiveThumbColor: AppColors.white,
            inactiveTrackColor: AppColors.greey.withOpacity(0.4),
          ),
          AppDimens.width20,
        ],
      ),
    );
  }
}
