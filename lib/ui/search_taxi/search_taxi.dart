import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/features/orders/orders_controller.dart';

class SearchingTaxi extends StatefulWidget {
  final Widget centerWidget;
  final String orderId;
  final String userId;
  final String driverId;
  final bool isDriver;

  const SearchingTaxi({
    super.key,
    required this.centerWidget,
    required this.orderId,
    required this.userId,
    required this.driverId,
    this.isDriver = false,
  });

  @override
  State<SearchingTaxi> createState() => _SearchingTaxiState();
}

class _SearchingTaxiState extends State<SearchingTaxi>
    with TickerProviderStateMixin {
  late AnimationController _wave1Controller;
  late AnimationController _wave2Controller;
  
  final socketController = Get.find<LocationSocketController>();
  final ordersController = Get.find<OrdersController>();
  final _taxiRepo = Get.find<TaxiRepository>();
  final _userRepository = Get.find<UserRepository>();
  
  Worker? _statusWorker;

  @override
  void initState() {
    super.initState();

    _wave1Controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    _wave2Controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    
    log("📡 SearchingTaxi: Socket ulanmoqda...");
    
    // 🔗 Socketni ishga tushirish (agar kerak bo'lsa)
    socketController.connectWebSocket(
      orderId: widget.orderId,
      userId: widget.userId,
      driverId: widget.driverId,
      isDriver: widget.isDriver,
    );

    // 👂 Order statusini kuzatish
    _statusWorker = ever(ordersController.orderStatus, (String status) {
      if (status == 'accepted') {
        log("✅ Order status accepted! SearchingTaxi ni yopamiz.");
        // OrdersController zaten TaxiBottomSheet'ni ochadi
      }
    });
    
    // 🚀 Fallback: Agar 60 soniya ichida haydovchi topilmasa, xabar ko'rsatish
    Future.delayed(const Duration(seconds: 60), () {
      if (mounted && ordersController.orderStatus.value == 'pending') {
        Get.snackbar("Kuting", "Haydovchilar biroz band, qidiruv davom etmoqda...", 
          backgroundColor: Colors.orange, colorText: Colors.white);
      }
    });
  }

  @override
  void dispose() {
    _statusWorker?.dispose();
    _wave1Controller.dispose();
    _wave2Controller.dispose();
    log("🧹 SearchingTaxi dispose chaqirildi");
    super.dispose();
  }

  Future<void> _manualCancel() async {
    try {
      socketController.disconnectWebSocket();
      socketController.stopSendingLocation();
      
      final orderId = widget.orderId.isNotEmpty ? widget.orderId : _taxiRepo.orderId;
      final token = await _userRepository.secureStorage.read('access_token');

      if (orderId.isNotEmpty && token != null) {
        log("❌ Order bekor qilinyapti (Manual): $orderId");
        await _taxiRepo.cancelOrder(token: token);
      }
      
      Get.back(closeOverlays: true);
    } catch (e) {
      log("⚠️ Manual cancel error: $e");
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final circleMaxSize = size.width * 0.8;
    final circleMinSize = size.width * 0.4;

    return Container(
      width: size.width,
      height: size.height,
      color: AppColors.white.withOpacity(0.95),
      child: Column(
        children: [
          Container(
            padding: AppDimens.oLeftTopP12,
            child: Row(
              children: [
                SafeArea(
                  child: GestureDetector(
                    onTap: _manualCancel,
                    child: const BackButtonAppBar(),
                  ),
                ),
                Expanded(
                  child: Text(
                    context.l10n!.searchTaxi,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _wave1Controller,
                    builder: (context, child) {
                      final scale = 1 + _wave1Controller.value;
                      final opacity = 1 - _wave1Controller.value;
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: circleMaxSize,
                          height: circleMaxSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.green.withOpacity(0.2 * opacity),
                          ),
                        ),
                      );
                    },
                  ),
                  AnimatedBuilder(
                    animation: _wave2Controller,
                    builder: (context, child) {
                      final scale = 1 + _wave2Controller.value * 1.3;
                      final opacity = 1 - _wave2Controller.value;
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: circleMinSize,
                          height: circleMinSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.green.withOpacity(0.25 * opacity),
                          ),
                        ),
                      );
                    },
                  ),
                  Hero(
                    tag: 'taxi_icon',
                    child: widget.centerWidget,
                  ),
                ],
              ),
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.only(bottom: 150),
            child: Column(
              children: [
                Text(
                  "Haydovchi qidirilmoqda...",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.green),
                ),
                SizedBox(height: 8),
                Text(
                  "Iltimos, kutib turing",
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
