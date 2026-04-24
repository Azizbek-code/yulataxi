import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class CallController extends GetxController {
  // CallService interfeysi orqali chaqirish tavsiya etiladi.
  late final CallService _callService;

  @override
  void onInit() {
    super.onInit();
    // Service ni xotiradan topish va Controller ga yuklash
    _callService = Get.find<CallService>();
  }

  void onCallDriverButtonPressed(String driverPhoneNumber) {
    try {
      _callService.call(number: driverPhoneNumber);
    } catch (e) {
      Get.snackbar('Xatolik', 'Qo\'ng\'iroqni amalga oshirib bo\'lmadi.');
    }
  }
}
