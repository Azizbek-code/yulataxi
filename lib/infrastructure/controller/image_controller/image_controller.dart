import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:get/get.dart';

class ImagePickerService extends GetxService {
  final ImagePicker _picker = ImagePicker();

  Future<File?> pickImageFromGallery() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      return File(pickedFile.path);
    }
    return null;
  }
}

// Dependency Injection uchun
void initImagePickerService() {
  Get.put(ImagePickerService());
}
