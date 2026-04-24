import 'dart:developer';

import 'package:yula/core/all_file_path/all_file_path.dart';

import 'package:get/get.dart';
import 'package:intl/intl.dart';

class OrderHistory extends GetView<OrderHistoryController> {
  const OrderHistory({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(OrderHistoryController());

    return Scaffold(
      appBar: CustomAppBar(
        title: Text(context.l10n!.promocod),
        action: [
          IconButton(
            onPressed: () => controller.fetchOrderHistory(),
            icon: AppIcon.refresh,
          ),
        ],
      ),

      body: Obx(() {
        if (controller.isLoading.value) {
          return const Loading();
        }

        if (controller.orderHistory.isEmpty) {
          return Center(
            child: Text(
              "Sizda hali buyurtmalar mavjud emas.",
              style: context.textTheme.titleMedium?.copyWith(
                color: AppColors.grey,
              ),
            ),
          );
        }
        return ListView.builder(
          itemCount: controller.orderHistory.length,
          itemBuilder: (context, index) {
            final order = controller.orderHistory[index];
            return OrderHistoryCard(order: order);
          },
        );
      }),
    );
  }
}

class OrderHistoryCard extends StatelessWidget {
  final OrderModel order;
  const OrderHistoryCard({super.key, required this.order});

  String _formatPrice(String price) {
    String valuta(String locale) {
      switch (locale.toLowerCase()) {
        case 'uz':
          return 'UZS';
        case 'ru':
          return '₽';
        case 'en':
          return '\$';
        default:
          return 'SUM';
      }
    }

    String moneyType = valuta(globalL10n);

    try {
      final number = double.parse(price);
      final formatter = NumberFormat(
        "#,##0",
        globalL10n == 'uz' ? "uz_UZ" : "en_US",
      );
      return "${formatter.format(number)} $moneyType";
    } catch (e) {
      log("Narxni formatlashda xato: $e. Qiymat: $price");
      return "$price $moneyType";
    }
  }

  String _formatDate(DateTime date) {
    final formatter = DateFormat("d MMM, y | HH:mm", 'uz_UZ');
    return formatter.format(date);
  }

  Widget _buildLocationRow({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return SizedBox(
      height: AppDimens.d30,
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrderHistoryController>();
    final statusText = controller.translateStatus(order.status);
    final statusColor =
        (order.status == 'finished' || order.status == 'accepted')
        ? AppColors.green
        : (order.status == 'canceled' ? AppColors.red : Colors.orange);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {},
        borderRadius: AppDimens.borderRadiusCircular12,
        child: Padding(
          padding: AppDimens.p16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatPrice(order.price),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: AppDimens.borderRadiusCircular20,
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              AppDimens.height10,

              Obx(
                () => _buildLocationRow(
                  icon: Icons.my_location,
                  text: "Qayerdan: ${order.startAddress.value}",
                  color: AppColors.blue,
                ),
              ),
              AppDimens.height16,

              Obx(
                () => _buildLocationRow(
                  icon: Icons.location_on,
                  text: "Qayerga: ${order.endAddress.value}",
                  color: AppColors.red,
                ),
              ),

              AppDimens.height20,
              CustomLine.divider1(),
              AppDimens.height10,

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formatDate(order.createdAt),
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  Text(
                    "ID: ${order.id.substring(0, 8)}...",
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
