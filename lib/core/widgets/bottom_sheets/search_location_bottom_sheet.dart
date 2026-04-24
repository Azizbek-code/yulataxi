import 'package:get/get.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'dart:developer';

/// 1- ochilganda chiqadigan
class SearchLocationSheet extends StatefulWidget {
  const SearchLocationSheet({super.key});

  @override
  State<SearchLocationSheet> createState() => _SearchLocationSheetState();
}

class _SearchLocationSheetState extends State<SearchLocationSheet> {
  final TextEditingController _startSearchController = TextEditingController();
  final TextEditingController _endSearchController = TextEditingController();

  final LocationController _locationController = Get.find<LocationController>();

  final RxBool isSettingStart = true.obs;

  @override
  void initState() {
    super.initState();
    _startSearchController.text = _locationController.startPointTitle.value;
    _endSearchController.text = _locationController.endPointTitle.value;
  }

  @override
  void dispose() {
    _startSearchController.dispose();
    _endSearchController.dispose();
    super.dispose();
  }

  Future<void> _checkAndDrawRoute() async {
    final start = _locationController.startPoint.value;
    final end = _locationController.endPoint.value;

    if (start != null && end != null) {
      log("Marshrut chizilmoqda: ${start.latitude} -> ${end.latitude}");
      // Controller orqali marshrut chizish
      await _locationController.drawRoute(start, end);

      //  start va end nuqtalardan olinadi
      final userLocationList = [
        start.latitude,
        start.longitude,
        end.latitude,
        end.longitude,
      ];

      Get.back(); // Hozirgi qidiruv oynasini yopish
      Future.delayed(const Duration(milliseconds: 300), () {
        Get.bottomSheet(
          SheetHandleBar(userLocation: userLocationList),
          isScrollControlled: true,
          backgroundColor: AppColors.transparent,
        );
      });
    } else {
      log(" Marshrut chizish uchun ikkala nuqta ham kerak.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.4,
      minChildSize: 0.3,
      maxChildSize: 0.7,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: AppDimens.r20),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  isSettingStart.value = true; // Aktiv maydonni belgilash
                  log("ℹ️ 'Qayerdan' maydoni tanlandi");
                },
                child: SearchField(
                  hinteText: "Qayerdan",
                  rightIcon: AppIcon.searchGreen,
                  controller:
                      _startSearchController, // ✅ Controller to'g'irlandi
                  onChanged: (String value) {
                    isSettingStart.value = true; // Qidiruvda ham aktivlash
                    // ✅ Controllerdagi yangi searchLocation'ga moslashtirildi
                    _locationController.searchLocation(value);
                  },
                ),
              ),

              AppDimens.height10,

              // 🔹 "Qayerga" maydoni
              GestureDetector(
                onTap: () {
                  isSettingStart.value = false; // Aktiv maydonni belgilash
                  log(" 'Qayerga' maydoni tanlandi");
                },
                child: SearchField(
                  hinteText: "Qayerga",
                  rightIcon: AppIcon.searchGreen,
                  controller: _endSearchController, // ✅ Controller to'g'irlandi
                  onChanged: (String value) {
                    isSettingStart.value = false; // Qidiruvda ham aktivlash
                    _locationController.searchLocation(value);
                  },
                ),
              ),

              ListTile(
                leading: const Icon(Icons.my_location, color: AppColors.green),
                title: const Text("Mening joylashuvim"),
                subtitle: const Text(
                  "Joriy joylashuvni 'Qayerdan' uchun ishlatish",
                ),
                dense: true,
                contentPadding: EdgeInsets.zero,
                onTap: () {
                  final userLoc = _locationController.userLocation.value;
                  if (userLoc == null) {
                    Get.snackbar('Xatolik', 'Joylashuvingiz hali aniqlanmagan');
                    return;
                  }

                  log("📍 Joriy joylashuv 'Qayerdan' uchun tanlandi");

                  // "Qayerdan" maydonini to'ldiramiz
                  _locationController.startPoint.value = userLoc;
                  _locationController.startPointTitle.value =
                      "Mening joylashuvim";
                  _startSearchController.text = "Mening joylashuvim";

                  // Keyingi bosqich - "Qayerga" ni tanlashga o'tkazamiz
                  isSettingStart.value = false;
                  _locationController.searchResults.clear();

                  // Marshrut chizishga tayyorligini tekshiramiz
                  _checkAndDrawRoute();
                },
              ),

              // Yangi tugma shu yerda tugadi
              Obx(
                () => _locationController.isSearching.value
                    ? const Padding(padding: AppDimens.p20, child: Loading())
                    : const SizedBox.shrink(),
              ),
              // AppDimens.height10, // Bu joy ochuvchi kerakmas, ListTile o'zi joy oladi

              // 🔹 Natijalar
              Expanded(
                child: Obx(() {
                  final results = _locationController.searchResults;

                  if (results.isEmpty) {
                    return Center(
                      child: Obx(
                        () => Text(
                          // Qaysi maydon aktiv bo'lsa, o'shanga qarab matn ko'rsatish
                          isSettingStart.value
                              ? 'Qayerdan ketishingizni qidiring'
                              : 'Qayerga borishingizni qidiring',
                          style: AppTextStyle.greyColor,
                        ),
                      ),
                    );
                  }

                  // ⚠️ scrollController ni shu yerda ulaymiz
                  return ListView.builder(
                    controller: scrollController,
                    physics: const ClampingScrollPhysics(),
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final item = results[index];
                      Point? point;

                      if (item.center != null) {
                        point = Point(
                          latitude: item.center!.latitude,
                          longitude: item.center!.longitude,
                        );
                      }

                      return ListTile(
                        leading: AppIcon.locationGreen,
                        title: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          item.subtitle ?? '',
                          style: const TextStyle(fontSize: 12),
                        ),
                        onTap: () {
                          if (point == null) return;

                          // Qaysi maydon aktivligiga qarab qiymatni saqlaymiz
                          if (isSettingStart.value) {
                            log(
                              "📍 Qidiruvdan 'Qayerdan' tanlandi: ${item.title}",
                            );
                            _locationController.startPoint.value = point;
                            _locationController.startPointTitle.value =
                                item.title;
                            _startSearchController.text = item.title;

                            // Avtomatik "Qayerga" ga o'tish
                            isSettingStart.value = false;
                          } else {
                            // "Qayerga" uchun tanlandi
                            log(
                              "📍 Qidiruvdan 'Qayerga' tanlandi: ${item.title}",
                            );
                            _locationController.endPoint.value = point;
                            _locationController.endPointTitle.value =
                                item.title;
                            _endSearchController.text = item.title;
                          }

                          _locationController.searchResults.clear();

                          // ✅ Marshrut chizishga tayyorligini tekshiramiz
                          _checkAndDrawRoute();
                        },
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }
}
