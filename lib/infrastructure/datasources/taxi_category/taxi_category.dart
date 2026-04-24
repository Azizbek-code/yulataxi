import 'package:yula/core/all_file_path/all_file_path.dart';

import 'package:get/get.dart';

class TaxiController extends GetxController {
  final TaxiRepository _repo = TaxiRepository();

  RxList<TaxiCategory> categories = <TaxiCategory>[].obs;
  RxBool isLoading = false.obs;
  RxInt selectedIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    debugPrint("start taxi fetchCategories ");

    try {
      isLoading(true);
      final result = await _repo.fetchCategories(globalL10n);
      categories.assignAll(result);
    } catch (e) {
      Get.snackbar("Xatolik", e.toString());
    } finally {
      isLoading(false);
    }
  }

  void selectCategory(int index) {
    selectedIndex.value = index;
  }
}
