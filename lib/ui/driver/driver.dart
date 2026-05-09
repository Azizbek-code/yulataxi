import 'dart:developer';
import 'dart:math' as math;

import 'package:get/get.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/features/driver/controllers/driver_controller.dart';

class Driver extends StatefulWidget {
  const Driver({super.key});

  @override
  State<Driver> createState() => _DriverState();
}

class _DriverState extends State<Driver> {
  final driverController = Get.find<DriverController>();
  final locationController = Get.find<LocationController>();
  final socketController = Get.find<LocationSocketController>();

  void _toggleWork() {
    driverController.toggleOnline();
    
    if (driverController.isOnline.value) {
      Get.snackbar(
        "Ish boshlandi",
        "Siz onlinesiz. Buyurtmalar kutilmoqda...",
        backgroundColor: AppColors.green,
        colorText: AppColors.white,
      );
    } else {
      Get.snackbar(
        "Ish tugatildi",
        "Siz offlinesiz.",
        backgroundColor: AppColors.red,
        colorText: AppColors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.35,
      minChildSize: 0.25,
      maxChildSize: 0.8,
      builder: (context, scrollController) {
        return DecoratedBox(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 10,
                offset: Offset(0, -5),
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
                Obx(() => Text(
                  driverController.isOnline.value ? "Onlinesiz" : "Offlinesiz",
                  style: AppTextStyle.heading2.copyWith(
                    color: driverController.isOnline.value ? AppColors.green : Colors.grey,
                  ),
                )),
                AppDimens.height20,
                
                Obx(() => SpeedWidget(speed: locationController.speed.value)),

                AppDimens.height20,
                Obx(() => Button(
                  width: double.infinity,
                  txt: driverController.isOnline.value ? "Ishni yakunlash" : "Ishni boshlash",
                  onTap: _toggleWork,
                )),
                
                const SizedBox(height: 20),
                
                // 🎯 Active Order UI inside the sheet if exists
                Obx(() {
                  final order = driverController.activeOrder.value;
                  if (order == null) return const SizedBox.shrink();

                  return Column(
                    children: [
                      const Divider(),
                      const SizedBox(height: 10),
                      Text("Aktiv Buyurtma", style: AppTextStyle.heading3),
                      const SizedBox(height: 10),
                      _buildOrderInfoRow(Icons.person_pin_circle_outlined, "Mijoz manzili", order.from.address),
                      const SizedBox(height: 8),
                      _buildOrderInfoRow(Icons.flag_circle_outlined, "Borish manzili", order.to.address),
                      const SizedBox(height: 20),
                      
                      _buildActionButton(order),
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

  Widget _buildOrderInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.green),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(dynamic order) {
    String text = "";
    VoidCallback? onPressed;

    switch (order.status) {
      case 'accepted':
        text = "Manzilga yetib keldim";
        onPressed = () => driverController.updateStatus(order.id, 'arrived');
        break;
      case 'arrived':
        text = "Mijozni oldim";
        onPressed = () => driverController.updateStatus(order.id, 'started');
        break;
      case 'started':
        text = "Safar yakunlandi";
        onPressed = () => driverController.finishOrder(order.id);
        break;
      default:
        return const SizedBox.shrink();
    }

    return Button(
      width: double.infinity,
      txt: text,
      onTap: onPressed ?? () {},
    );
  }
}

class SpeedWidget extends StatelessWidget {
  final double speed;
  const SpeedWidget({super.key, required this.speed});

  @override
  Widget build(BuildContext context) {
    final isHighSpeed = speed > 70;
    return Container(
      height: 100,
      width: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: isHighSpeed ? AppColors.red : AppColors.green, width: 4),
        color: Colors.white,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              speed.toStringAsFixed(0),
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: isHighSpeed ? AppColors.red : AppColors.black,
              ),
            ),
            const Text("km/h", style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
