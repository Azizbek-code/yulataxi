import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class NavigationPanel extends StatelessWidget {
  const NavigationPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final locationController = Get.find<LocationController>();

    return Obx(() {
      final route = locationController.currentRoute.value;
      if (route == null) return const SizedBox.shrink();

      final distance = route.metadata.weight.distance.text;
      final time = route.metadata.weight.time.text;
      final price = locationController.estimatedPrice.value;

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Yo'nalish Tafsilotlari", 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.black01)),
                GestureDetector(
                  onTap: locationController.clearRoute,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: Colors.grey[200], shape: BoxShape.circle),
                    child: const Icon(Icons.close, size: 20, color: Colors.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                _buildInfoItem(Icons.timer_outlined, time, "Vaqt"),
                const VerticalDivider(),
                _buildInfoItem(Icons.route_outlined, distance, "Masofa"),
                const VerticalDivider(),
                _buildInfoItem(Icons.payments_outlined, "${price.toInt()} so'm", "Narx"),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                onPressed: () {
                  // Final call action
                  Get.snackbar("Muvaffaqiyatli", "Buyurtma yuborildi", backgroundColor: AppColors.green, colorText: Colors.white);
                },
                child: const Text("TAKSI CHAQIRISH", 
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildInfoItem(IconData icon, String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.green, size: 22),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}
