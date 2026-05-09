import 'dart:developer';

import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/core/services/notification_service.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final __notificationService = Get.find<NotificationPermissionService>();
  final _storage = Get.find<SecureStorageService>();
  final _authController = Get.find<AuthController>();
  
  bool isSwitched = false;
  bool isLoading = true;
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

  Future<void> _getUserProfile() async {
    try {
      setState(() => isLoading = true);
      final user = _authController.currentUser.value;
      
      if (user != null) {
        setState(() {
          name = user.nameUz ?? 'No name';
          email = user.email ?? '';
          phone = user.phone ?? '';
          photoUrl = user.profilePhoto;
          role = user.role;
          isLoading = false;
        });
      } else {
        await _authController.checkAuthStatus();
        final updatedUser = _authController.currentUser.value;
        if (updatedUser != null) {
          setState(() {
            name = updatedUser.nameUz ?? 'No name';
            email = updatedUser.email ?? '';
            phone = updatedUser.phone ?? '';
            photoUrl = updatedUser.profilePhoto;
            role = updatedUser.role;
            isLoading = false;
          });
        } else {
          _setMockProfile();
        }
      }
    } catch (e) {
      _setMockProfile();
    }
  }

  void _setMockProfile() {
    setState(() {
      name = "Azizbek";
      email = "azizbek@example.com";
      phone = "+998 90 123 45 67";
      role = "passenger";
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.black, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.grey2,
                      backgroundImage: (photoUrl != null && photoUrl!.isNotEmpty)
                          ? NetworkImage("${Endpoints.baseUrl}/$photoUrl")
                          : const AssetImage("assets/png/user.png") as ImageProvider,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(phone, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 30),
                  _buildProfileItem(Icons.person, "Foydalanuvchi nomi", name),
                  _buildProfileItem(Icons.email, "Email", email),
                  _buildProfileItem(Icons.phone, "Telefon raqami", phone),
                  const SizedBox(height: 20),
                  if (_authController.isDriver)
                    Button(
                      width: double.infinity,
                      txt: "Haydovchi Paneli",
                      onTap: () => Get.toNamed(RoutePath.driver),
                    ),
                  const SizedBox(height: 20),
                  Button(
                    width: double.infinity,
                    txt: "Chiqish",
                    onTap: () => _authController.logout(context: context),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileItem(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.grey2,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.green),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}
