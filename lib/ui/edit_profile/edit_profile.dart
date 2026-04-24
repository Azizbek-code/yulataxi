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
      text: widget.userEditModel.password,
    );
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
      Get.snackbar(" Muvaffaqiyatli", "Profil yangilandi!");
      Get.back(result: true);
    } else {
      Get.snackbar(" Xatolik", "Profilni yangilashda muammo yuz berdi.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const CustomAppBar(
        title: Text("Profilni tahrirlash"),
        leading: BackButtonAppBar(),
      ),
      body: Padding(
        padding: AppDimens.p16,
        child: SingleChildScrollView(
          child: Column(
            children: [
              AppDimens.height20,
              GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.greyCircle,
                      backgroundImage: _imageFile != null
                          ? FileImage(_imageFile!)
                          : (widget.userEditModel.photo != null)
                          ? const AssetImage('assets/png/user.png')
                          : NetworkImage("${AppAndpoint.baseUrl}/$userImg"),
                    ),
                    const Positioned(
                      bottom: 4,
                      right: 4,
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: AppColors.green,
                        child: AppIcon.edit2,
                      ),
                    ),
                  ],
                ),
              ),
              AppDimens.height20,
              Card(
                color: AppColors.greey4,
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      AppDimens.height20,
                      SearchField(
                        hinteText: context.l10n!.name,
                        controller: _nameController,
                        onChanged: (val) => val.isEmpty ? "Ism kiriting" : null,
                      ),
                      AppDimens.height20,
                      SearchField(
                        hinteText: context.l10n!.email,
                        controller: _emailController,
                        onChanged: (val) =>
                            val.isEmpty ? "Email kiriting" : null,
                      ),
                      AppDimens.height20,
                      SearchField(
                        hinteText: context.l10n!.newPassword,
                        controller: _passwordController,
                        onChanged: (val) =>
                            val.isEmpty ? "parol kiriting" : null,
                      ),
                      AppDimens.height30,
                    ],
                  ),
                ),
              ),

              AppDimens.height80,
              _isLoading
                  ? const CircularProgressIndicator()
                  : Button(
                      width: double.infinity,
                      txt: context.l10n!.save,
                      onTap: _updateProfile,
                    ),

              AppDimens.height30,
            ],
          ),
        ),
      ),
    );
  }
}
