import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';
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

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.directions, color: AppColors.green),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Navigation',
                        style: AppTextStyle.heading3,
                      ),
                      Text(
                        'Distance: $distance | Time: $time',
                        style: AppTextStyle.body2,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: locationController.clearRoute,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Follow the highlighted route on the map',
              style: AppTextStyle.body2.copyWith(color: AppColors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    });
  }
}