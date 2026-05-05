import 'dart:developer';
import 'dart:math' as math;

import 'package:get/get.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class Driver extends StatefulWidget {
  const Driver({super.key});

  @override
  State<Driver> createState() => _DriverState();
}

class _DriverState extends State<Driver> {
  final locationController = Get.put(LocationController());
  final socketController = Get.find<LocationSocketController>();
  bool isWorking = false;

  void _toggleWork() async {
    if (isWorking) {
      //  locationController.stopSendingLocation();
      //locationController.closeSocket();

      Get.snackbar(
        "Ish tugatildi",
        "Socket yopildi va location yuborish to‘xtadi",
        backgroundColor: AppColors.red,
        colorText: AppColors.white,
      );
    } else {
      // locationController.connectToSocket(
      //   AppAndpoint.savePassangerServiceFullUrl,
      // );
      // locationController.startSendingLocation(isDriver: true);

      Get.snackbar(
        "Ish boshlandi",
        "Joylashuv yuborilmoqda...",
        backgroundColor: AppColors.green,
        colorText: AppColors.white,
      );
    }

    setState(() => isWorking = !isWorking);
    
    if (isWorking) {
       // Mock an incoming order after 3 seconds
       Future.delayed(const Duration(seconds: 3), () {
         if (mounted && isWorking) {
           _showMockOrder();
         }
       });
    }
  }

  void _showMockOrder() {
    Get.snackbar(
      "Yangi buyurtma!",
      "Chilonzor - Yunusobod",
      backgroundColor: AppColors.green,
      colorText: AppColors.white,
      snackPosition: SnackPosition.TOP,
      mainButton: TextButton(
        onPressed: () {
          if (Get.isSnackbarOpen) {
            Get.back();
          }
          final start = Point(latitude: 41.2827, longitude: 69.2155);
          final end = Point(latitude: 41.3644, longitude: 69.2867);
          locationController.drawRoute(start, end).then((_) {
            if (locationController.currentRoute.value != null) {
                locationController.startSimulatedTrip(locationController.currentRoute.value!);
            }
          });
        },
        child: const Text("QABUL QILISH", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      duration: const Duration(seconds: 10),
    );
  }

  @override
  void dispose() {
    // locationController.closeSocket();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.3,
      minChildSize: 0.25,
      maxChildSize: 0.6,
      builder: (context, scrollController) {
        return DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: AppColors.black,
                blurRadius: 6,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            padding: AppDimens.p20,
            child: Column(
              children: [
                const Icon(Icons.drag_handle, color: AppColors.grey),
                AppDimens.height10,
                Text(
                  isWorking ? "Ish faol" : "Ish boshlanmadi",
                  style: AppTextStyle.heading2,
                ),
                AppDimens.height20,
                Align(
                  alignment: Alignment.topRight,
                  child: Obx(
                    () => Column(
                      children: [
                        SpeedWidget(locationController: locationController),

                        AppDimens.height8,
                      ],
                    ),
                  ),
                ),
                AppDimens.height20,
                Button(
                  txt: isWorking ? "Ishni tugatish" : "Ishni boshlash",
                  onTap: _toggleWork,
                ),
                AppDimens.height10,
                CustomLine.divider1(),
                AppDimens.height10,

                // 🎯 Manzilga yaqinlashganda button ko'rinadi
                Obx(() {
                  final distance = socketController.distanceToDestination.value;
                  final hasOrder = socketController.hasActiveOrder.value;
                  final isNearDestination = distance <= 100 && hasOrder;

                  if (!isNearDestination) return const SizedBox.shrink();

                  return Column(
                    children: [
                      // 📏 Masofa ko'rsatish
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.green),
                        ),
                        child: Text(
                          "🎯 Manzilgacha ${distance.toStringAsFixed(0)} m",
                          style: const TextStyle(
                            color: AppColors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      AppDimens.height10,

                      // ✅ "Yetib keldim" button
                      Button(
                        txt: context.l10n!.driverArrived,
                        onTap: () {
                          log("✅ Manzilga yetib keldim bosildi");

                          // Order'ni tugatish
                          socketController.clearDestination();

                          Get.snackbar(
                            "✅ Tasdiqlandi",
                            "Yo'lovchi manzilga yetkazildi",
                            backgroundColor: AppColors.green,
                            colorText: AppColors.white,
                          );

                          // Bu yerda kerakli logikani qo'shing:
                          // - Serverga order completed yuborish
                          // - To'lovni amalga oshirish
                          // - Keyingi sahifaga o'tish
                        },
                      ),
                      AppDimens.height10,
                    ],
                  );
                }),

                AppDimens.height30,
              ],
            ),
          ),
        );
      },
    );
  }
}

class SpeedWidget extends StatelessWidget {
  const SpeedWidget({super.key, required this.locationController});

  final LocationController locationController;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppDimens.d100,
      width: AppDimens.d100,
      child: Card(
        elevation: 0,
        shape: AppShape.circle,
        color: AppColors.red,
        child: SizedBox(
          height: AppDimens.d82,
          width: AppDimens.d82,
          child: Card(
            shape: AppShape.circle,
            elevation: 0,
            color: locationController.speed.value > 70
                ? AppColors.red
                : AppColors.white,
            child: Center(
              child: Text(
                " ${locationController.speed.value.toStringAsFixed(1)} km/h",
                style: locationController.speed.value > 70
                    ? AppTextStyle.heading2White
                    : AppTextStyle.heading1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DriverMarker extends StatelessWidget {
  final RxDouble bearing; // yo‘nalish (0-360)
  const DriverMarker({super.key, required this.bearing});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Transform.rotate(
        angle:
            (bearing.value * math.pi) / 180, // gradusni radianlarga aylantirish
        child: CustomPaint(
          size: const Size(40, 40),
          painter: _TrianglePainter(),
        ),
      );
    });
  }
}

class _TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = Colors.blueAccent
      ..style = PaintingStyle.fill;

    final Path path = Path();
    // 🔺 Uchburchak chizish (oldi yuqoriga qaragan)
    path.moveTo(size.width / 2, 0); // yuqori uchi
    path.lineTo(size.width, size.height); // past o‘ng
    path.lineTo(0, size.height); // past chap
    path.close();

    canvas.drawShadow(path, Colors.black, 3, true);
    canvas.drawPath(path, paint);

    // ✅ O‘rtasiga “taksi” belgisi (agar xohlasang)
    final Paint inner = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width / 2, size.height * 0.6), 5, inner);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
