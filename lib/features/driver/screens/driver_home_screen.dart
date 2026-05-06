import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:yula/core/constants/colors/app_colors.dart';
import '../controllers/driver_controller.dart';

class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DriverController());

    return Scaffold(
      appBar: AppBar(
        title: const Text("Haydovchi Paneli"),
        actions: [
          Obx(() => Switch(
                value: controller.isOnline.value,
                onChanged: (val) => controller.toggleOnline(),
                activeColor: AppColors.green,
              )),
        ],
      ),
      body: Obx(() {
        if (!controller.isOnline.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.offline_bolt, size: 80, color: Colors.grey),
                const SizedBox(height: 10),
                const Text("Siz hozir offlinesiz", style: TextStyle(fontSize: 18)),
                const Text("Buyurtmalarni qabul qilish uchun onlineni yoqing"),
              ],
            ),
          );
        }

        if (controller.activeOrder.value != null) {
          final order = controller.activeOrder.value!;
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text("Aktiv Buyurtma", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                    const Divider(),
                    Text("Mijoz: ${order.from.address}"),
                    Text("Manzil: ${order.to.address}"),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.green),
                        onPressed: () {
                          // TODO: Complete order logic
                        },
                        child: const Text("Manzilga yetib keldim", style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              const SizedBox(height: 10),
              const Text("Yangi buyurtmalar kutilmoqda..."),
            ],
          ),
        );
      }),
    );
  }
}
