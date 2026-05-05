import 'dart:developer';

import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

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
  final _taxiReppo = Get.find<TaxiRepository>();
  final _userRepository = Get.find<UserRepository>();
  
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
    log(" Socketni ishga tushdi");
    // 🔗 Socketni ishga tushirish
    socketController.connectWebSocket(
      orderId: widget.orderId,
      userId: widget.userId,
      driverId: widget.driverId,
      isDriver: widget.isDriver,
    );

    // 🚀 MOCK: Haydovchi topilishini simulyatsiya qilish (5 soniyadan keyin)
    if (!widget.isDriver) {
      Future.delayed(const Duration(seconds: 5), () {
        if (mounted) {
          Get.back(); // SearchingTaxi ni yopish
          Get.bottomSheet(
            const TaxiBottomSheet(),
            isScrollControlled: true,
            backgroundColor: AppColors.transparent,
          );
          
          // Mock haydovchilarni mapga qo'shish
          Get.find<LocationController>().addMockDrivers();
        }
      });
    }
  }

  @override
  void dispose() {
    // ⚠️ MUHIM: Avval controller metodlarini chaqiramiz
    socketController.disconnectWebSocket();
    socketController.stopSendingLocation();
    
    // 🧹 Order cancel qilish
    _cancelOrder();
    
    // 🎬 Animatsiya controller'larni tozalaymiz
    _wave1Controller.dispose();
    _wave2Controller.dispose();

    log("🧹 SearchingTaxi dispose chaqirildi");
    super.dispose();
  }

  /// 🗑️ Order'ni cancel qilish
  Future<void> _cancelOrder() async {
    try {
      final orderId = _taxiReppo.orderId;
      final token = await _userRepository.secureStorage.read('access_token');

      log("🔍 Cancel tekshiruvi:");
      log("   Order ID: ${orderId.isEmpty ? 'BO\'SH' : orderId}");
      log("   Token: ${token != null ? 'MAVJUD' : 'YO\'Q'}");

      if (orderId.isNotEmpty && token != null) {
        log("❌ Order cancel qilinyapti: $orderId");
        await _taxiReppo.cancelOrder(token: token);
        log("✅ Order cancel qilindi");
      } else {
        log("⚠️ Cancel qilinmaydi - orderId yoki token yo'q");
      }
    } catch (e) {
      // ⚠️ Silent error - user allaqachon ketayapti
      log("⚠️ Order cancel xatosi (ignored): $e");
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
      color: AppColors.transparent,
      child: Column(
        children: [
          // 🔙 AppBar qismi
          Container(
            padding: AppDimens.oLeftTopP12,
            decoration: const BoxDecoration(
              color: AppColors.transparent,
              boxShadow: [
                BoxShadow(
                  color: AppColors.transparent,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                SafeArea(
                  child: GestureDetector(
                    onTap: () async {
                      log("🔚 Orqaga qaytish bosildi");

                      // 🔹 Socketni yopamiz
                      socketController.disconnectWebSocket();
                      socketController.stopSendingLocation();
                      
                      // 🔹 Order ni cancel qilamiz
                      await _cancelOrder();

                      // 🔹 Kichik kutish
                      await Future.delayed(const Duration(milliseconds: 100));

                      // 🔹 Navigatsiya - bottomSheet ni yopish
                      Get.back(closeOverlays: true);

                      log("✅ Socket yopildi va sahifa yopildi");
                    },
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

          // 🌊 Animatsion to‘lqinlar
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
                            color: AppColors.white.withOpacity(0.2 * opacity),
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
                            color: AppColors.white.withOpacity(0.25 * opacity),
                          ),
                        ),
                      );
                    },
                  ),

                  // 🎯 Markazdagi widget
                  widget.centerWidget,
                ],
              ),
            ),
          ),

          // 🚗 Driver yaqinlashganda button ko'rinadi
          if (!widget.isDriver)
            Obx(() {
              final distance = socketController.distanceToDriver.value;
              final isNearby = distance <= 50; // 50 metr yoki undan kam

              if (!isNearby) return const SizedBox.shrink();

              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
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
                          "🚗 Haydovchi ${distance.toStringAsFixed(0)} m yaqinda",
                          style: const TextStyle(
                            color: AppColors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ✅ "Yetib keldim" button
                      Button(
                        txt: context.l10n!.driverArrived,
                        onTap: () {
                          log("✅ Yetib keldim bosildi");
                          // Bu yerda kerakli logikani qo'shing
                          // Masalan: servergaorderStatusni yangilash
                          Get.snackbar(
                            "✅ Tasdiqlandi",
                            "Haydovchi yetib keldi",
                            backgroundColor: AppColors.green,
                            colorText: AppColors.white,
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}


/*//1
class SearchingTaxi extends StatefulWidget {
  final Widget centerWidget;

  const SearchingTaxi({super.key, required this.centerWidget});

  @override
  State<SearchingTaxi> createState() => _SearchingTaxiState();
}

class _SearchingTaxiState extends State<SearchingTaxi>
    with TickerProviderStateMixin {
  late AnimationController _wave1Controller;
  late AnimationController _wave2Controller;
  // close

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
    );
  }

  @override
  void dispose() {
    _wave1Controller.dispose();
    _wave2Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final circleMaxSize = size.width * 0.8;
    final circleMinSize = size.width * 0.4;

    // 🆕 Bottom sheet ichida Container ishlat (Scaffold emas)
    return Container(
      width: size.width,
      height: size.height,
      color: AppColors.transparent,
      child: Column(
        children: [
          // 🆕 Custom AppBar
          Container(
            padding: AppDimens.oLeftTopP12,
            decoration: const BoxDecoration(
              color: AppColors.transparent,
              boxShadow: [
                BoxShadow(
                  color: AppColors.transparent,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                SafeArea(
                  child: GestureDetector(
                    onTap: () {
                      _wave2Controller.dispose();
                      _wave1Controller.dispose();
                      log("search taxi close ");
                    },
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

          // 🆕 Body - Expanded
          Expanded(
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // 1-to'lqin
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
                            color: AppColors.white.withOpacity(0.2 * opacity),
                          ),
                        ),
                      );
                    },
                  ),

                  // 2-to'lqin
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
                            color: AppColors.white.withOpacity(0.25 * opacity),
                          ),
                        ),
                      );
                    },
                  ),

                  widget.centerWidget,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
*/

