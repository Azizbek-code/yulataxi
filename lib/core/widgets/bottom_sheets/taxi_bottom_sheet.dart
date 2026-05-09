import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart' hide Order;
import 'package:yula/core/widgets/card/card.dart';
import 'package:yula/features/orders/models/order_model.dart';

const _taxiImg = "assets/png/Group.png";

/// 3 - taxi bottom sheet
class TaxiBottomSheet extends StatefulWidget {
  final Order? order;
  const TaxiBottomSheet({super.key, this.order});

  @override
  State<TaxiBottomSheet> createState() => _TaxiBottomSheetState();
}

class _TaxiBottomSheetState extends State<TaxiBottomSheet> {
  final CallServiceImpl callService = CallServiceImpl();

  @override
  Widget build(BuildContext context) {
    final driver = widget.order?.driver;
    
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.55,
      minChildSize: 0.3,
      maxChildSize: 0.7,
      builder: (context, scrollController) {
        return Container(
          padding: AppDimens.p16,
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                Row(
                  children: [
                    Image.asset(
                      _taxiImg,
                      width: 80,
                      height: 80,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(driver?.name ?? 'Haydovchi', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          Text("${driver?.carColor} ${driver?.carModel}", style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: AppColors.grey2,
                            ),
                            child: Text(
                              driver?.carNumber ?? "Noma'lum",
                              style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        const Icon(Icons.star, color: Colors.orange, size: 24),
                        Text(driver?.rating.toStringAsFixed(1) ?? "5.0", style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildQuickAction(AppIcon.call2, "Qo'ng'iroq", () async {
                      if (driver?.phone != null) await callService.call(number: driver!.phone);
                    }),
                    _buildQuickAction(AppIcon.message, "Xabar", () {
                      if (widget.order != null) {
                        Get.toNamed(RoutePath.chatDetail, arguments: {
                          'orderId': widget.order!.id,
                          'otherUserId': driver?.id,
                        });
                      }
                    }),
                    _buildQuickAction(AppIcon.cancel, "Bekor qilish", () => Get.back()),
                  ],
                ),
                const SizedBox(height: 32),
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
                      if (widget.order != null) {
                        Get.toNamed(RoutePath.chatDetail, arguments: {
                          'orderId': widget.order!.id,
                          'otherUserId': driver?.id,
                        });
                      }
                    },
                    child: const Text("HAYDOVCHIGA YOZISH", 
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickAction(Widget icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(color: AppColors.grey2, shape: BoxShape.circle),
              child: Center(child: icon),
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
