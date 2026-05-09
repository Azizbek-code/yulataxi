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
                activeThumbColor: AppColors.green,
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
                SizedBox(height: 10),
                Text("Siz hozir offlinesiz", style: TextStyle(fontSize: 18)),
                Text("Buyurtmalarni qabul qilish uchun onlineni yoqing"),
              ],
            ),
          );
        }

        if (controller.activeOrder.value != null) {
          final order = controller.activeOrder.value!;
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Aktiv Buyurtma", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.green.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            order.status.toUpperCase(),
                            style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _buildInfoRow(Icons.location_on_outlined, "Mijoz: ", order.from.address),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.flag_outlined, "Manzil: ", order.to.address),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.payments_outlined, "Narxi: ", "${order.price} so'm"),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: _buildActionButton(order, controller),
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
              SizedBox(height: 10),
              Text("Yangi buyurtmalar kutilmoqda..."),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 12),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(color: Colors.black, fontSize: 14),
              children: [
                TextSpan(text: label, style: const TextStyle(color: Colors.grey)),
                TextSpan(text: value, style: const TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(dynamic order, DriverController controller) {
    String text = "";
    VoidCallback? onPressed;
    Color color = AppColors.green;

    switch (order.status) {
      case 'accepted':
        text = "Manzilga yetib keldim";
        onPressed = () => controller.updateStatus(order.id, 'arrived');
        break;
      case 'arrived':
        text = "Mijozni oldim (Safar boshlash)";
        onPressed = () => controller.updateStatus(order.id, 'started');
        break;
      case 'started':
        text = "Manzilga yetib keldik (Tugatish)";
        onPressed = () => controller.finishOrder(order.id);
        break;
      default:
        text = "Holatni yangilash";
        onPressed = null;
    }

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: controller.isLoading.value ? null : onPressed,
      child: controller.isLoading.value
          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : Text(text, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }
}
