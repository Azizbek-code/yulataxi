import 'dart:io';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class EditProfile extends StatefulWidget {
  final UserEditModel userEditModel;

  const EditProfile({super.key, required this.userEditModel});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final _formKey = GlobalKey<FormState>();
  final picker = ImagePicker();

  late final UserRepository _userRepo;
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;

  File? _imageFile;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _userRepo = Get.find<UserRepository>();

    _nameController = TextEditingController(text: widget.userEditModel.name);
    _emailController = TextEditingController(text: widget.userEditModel.email);
    _passwordController = TextEditingController(
      text: widget.userEditModel.password ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final success = await _userRepo.updateUserProfile(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim().isEmpty
          ? null
          : _passwordController.text.trim(),
      photo: _imageFile,
    );

    setState(() => _isLoading = false);

    if (success) {
      Get.snackbar("Muvaffaqiyatli", "Profil yangilandi!",
          backgroundColor: AppColors.green, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
      Get.back(result: true);
    } else {
      Get.snackbar("Xatolik", "Profilni yangilashda muammo yuz berdi.",
          backgroundColor: Colors.redAccent, colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.black, size: 28),
          onPressed: () => Get.back(),
        ),
        title: Text(
          context.l10n?.editAccount ?? "Tahrirlash",
          style: const TextStyle(color: AppColors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 32),
            _buildPhotoPicker(),
            const SizedBox(height: 48),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildModernInput(
                    label: context.l10n?.name ?? "Ism",
                    controller: _nameController,
                    hint: "Ismingizni kiriting",
                    validator: (v) => v!.isEmpty ? "Ism kiriting" : null,
                  ),
                  const SizedBox(height: 24),
                  _buildModernInput(
                    label: context.l10n?.email ?? "Elektron pochta",
                    controller: _emailController,
                    hint: "email@example.com",
                    validator: (v) => v!.isEmpty ? "Email kiriting" : null,
                  ),
                  const SizedBox(height: 24),
                  _buildModernInput(
                    label: context.l10n?.newPassword ?? "Yangi parol",
                    controller: _passwordController,
                    hint: "Kamida 6 ta belgi",
                    obscureText: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 64),
            _isLoading
                ? const CircularProgressIndicator(color: AppColors.green)
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _updateProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.black01,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        elevation: 0,
                      ),
                      child: Text(
                        context.l10n?.save ?? "Saqlash",
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoPicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.green.withOpacity(0.3), width: 2),
            ),
            child: CircleAvatar(
              radius: 64,
              backgroundColor: const Color(0xFFF5F7FA),
              backgroundImage: _imageFile != null
                  ? FileImage(_imageFile!)
                  : (widget.userEditModel.photoUrl != null && widget.userEditModel.photoUrl!.isNotEmpty)
                      ? NetworkImage("${AppAndpoint.baseUrl}/${widget.userEditModel.photoUrl}")
                      : const AssetImage('assets/png/user.png') as ImageProvider,
            ),
          ),
          Container(
            height: 36,
            width: 36,
            decoration: const BoxDecoration(
              color: AppColors.green,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
            ),
            child: const Icon(Icons.camera_alt_rounded, color: AppColors.white, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildModernInput({
    required String label,
    required TextEditingController controller,
    String? hint,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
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
          validator: validator,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.normal),
            filled: true,
            fillColor: const Color(0xFFF5F7FA),
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.green, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
