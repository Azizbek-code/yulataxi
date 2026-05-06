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
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.black, size: 20),
          onPressed: () => Get.back(),
        ),
        title: Text(
          context.l10n?.travelHistory ?? "Sayohatlar tarixi",
          style: const TextStyle(color: AppColors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            onPressed: () => controller.fetchOrderHistory(),
            icon: const Icon(Icons.refresh_rounded, color: AppColors.green),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: AppColors.green));
        }

        if (controller.orderHistory.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history_rounded, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text(
                  "Sizda hali buyurtmalar mavjud emas.",
                  style: TextStyle(color: Colors.grey[500], fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 12),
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
        case 'uz': return 'so\'m';
        case 'ru': return '₽';
        case 'en': return '\$';
        default: return 'sum';
      }
    }

    String moneyType = valuta(globalL10n);

    try {
      final number = double.parse(price);
      final formatter = NumberFormat("#,##0", globalL10n == 'uz' ? "uz_UZ" : "en_US");
      return "${formatter.format(number)} $moneyType";
    } catch (e) {
      return "$price $moneyType";
    }
  }

  String _formatDate(DateTime date) {
    final formatter = DateFormat("d MMMM, HH:mm", 'uz_UZ');
    return formatter.format(date);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrderHistoryController>();
    final statusText = controller.translateStatus(order.status);
    final statusColor = (order.status == 'finished' || order.status == 'accepted')
        ? AppColors.green
        : (order.status == 'canceled' ? AppColors.red : Colors.orange);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatDate(order.createdAt),
                      style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildAddressRow(Icons.circle, Colors.blue, order.startAddress.value),
                Padding(
                  padding: const EdgeInsets.only(left: 8.5),
                  child: Container(width: 1, height: 20, color: Colors.grey[200]),
                ),
                _buildAddressRow(Icons.location_on_rounded, Colors.redAccent, order.endAddress.value),
                const SizedBox(height: 20),
                const Divider(height: 1, thickness: 1, color: Color(0xFFF5F7FA)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatPrice(order.price),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.black01),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddressRow(IconData icon, Color color, String address) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            address,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.black01),
          ),
        ),
      ],
    );
  }
}
