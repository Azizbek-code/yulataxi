import 'dart:developer';

import 'package:get/get.dart';
import 'package:yula/features/orders/orders_controller.dart';

import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/core/widgets/card/card.dart';

String selectedTaxiId = "";

class SheetHandleBar extends StatefulWidget {
  final List<double> userLocation;

  const SheetHandleBar({super.key, required this.userLocation});

  @override
  State<SheetHandleBar> createState() => _SheetHandleBarState();
}

class _SheetHandleBarState extends State<SheetHandleBar> {
  final TaxiController _taxiController = Get.put(TaxiController());
  final TaxiRepository _taxiRepo = Get.find<TaxiRepository>();
  final SecureStorageService _storage = Get.find<SecureStorageService>();
  final CardController _cardController = Get.find<CardController>();

  String? _token;
  String _promoCode = '';
  bool _isCard = false;
  int _selectedIndex = 0;
  bool _isCreatingOrder = false;

  double _startLatitude = 0.0;
  double _startLongitude = 0.0;
  double _endLatitude = 0.0;
  double _endLongitude = 0.0;

  @override
  void initState() {
    super.initState();
    _loadAccessToken();
    _validateLocations();
    _loadCards();
    if (_taxiController.categories.isNotEmpty) {
      selectedTaxiId = _taxiController.categories[0].id;
      log(
        " Dastlabki taksi tanlandi: ${_taxiController.categories[0].name} ID: $selectedTaxiId",
      );
    }
  }

  Future<void> _loadCards() async {
    await _cardController.loadCards();
  }

  Future<void> _loadAccessToken() async {
    try {
      final token = await _storage.read('access_token');

      if (token != null && token.isNotEmpty) {
        setState(() => _token = token);
        log(' Access Token yuklandi');
      } else {
        log('⚠️ Access Token topilmadi');
        if (mounted) {
          Get.snackbar(
            'Xatolik',
            'Access token topilmadi, qayta kiring.',
            backgroundColor: AppColors.red,
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        'Token olishda xatolik',
        'Access token topilmadi, qayta kiring.',
        backgroundColor: AppColors.red,
      );
      log('❌ Token olishda xatolik: $e');
    }
  }

  void _validateLocations() {
    if (widget.userLocation.length < 4) {
      log(' Manzillar toliq emas');
      Get.snackbar(
        'Xatolik',
        'Manzillar toliq aniqlanmadi',
        backgroundColor: AppColors.red,
      );
      // Agar manzillar xato bo'lsa, sheetni yopish mumkin
      // Future.delayed(Duration.zero, () => Get.back());
      return;
    }

    _startLatitude = widget.userLocation[0];
    _startLongitude = widget.userLocation[1];
    _endLatitude = widget.userLocation[2];
    _endLongitude = widget.userLocation[3];

    log('(SheetHandleBar) Start: ($_startLatitude, $_startLongitude)');
    log('(SheetHandleBar) End: ($_endLatitude, $_endLongitude)');
  }

  Future<void> _createOrder() async {
    setState(() => _isCreatingOrder = true);

    try {
      final OrdersController ordersController = Get.find<OrdersController>();
      final String method = _isCard ? 'card' : 'cash';

      log('📤 Order yaratilmoqda...');

      final result = await _taxiRepo.createOrder(
        request: CreateOrderRequest(
          startLat: _startLatitude.toString(),
          startLng: _startLongitude.toString(),
          endLat: _endLatitude.toString(),
          endLng: _endLongitude.toString(),
          taxiCategoryId: selectedTaxiId,
          paymentMethod: method,
          promoCode: _promoCode.isNotEmpty ? _promoCode : null,
        ),
        token: _token!,
      );

      final orderId = result.data.order.id;
      final userId = await _storage.read('userId') ?? '';

      // Update OrdersController state
      ordersController.currentOrderId.value = orderId;
      ordersController.orderStatus.value = 'pending';

      if (!mounted) return;

      if (Get.isBottomSheetOpen ?? false) {
        Get.back();
      }

      await Future.delayed(const Duration(milliseconds: 300));

      log("🚖 Searching taxi sheet ochilmoqda...");

      Get.bottomSheet(
        SearchingTaxi(
          centerWidget: Image.asset('assets/png/car_top.png'),
          orderId: orderId,
          userId: userId,
          driverId: '',
          isDriver: false,
        ),
        isScrollControlled: true,
        backgroundColor: AppColors.transparent,
        isDismissible: false,
        enableDrag: false,
      );
    } catch (e) {
      log('❌ Order yaratishda xatolik: $e');
      Get.snackbar('Xatolik', 'Buyurtma berishda xato: $e', backgroundColor: AppColors.red, colorText: Colors.white);
    } finally {
      if (mounted) {
        setState(() => _isCreatingOrder = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (_taxiController.isLoading.value) {
        return const Loading();
      }

      final taxis = _taxiController.categories;

      if (taxis.isEmpty) {
        return Container(
          decoration: Decorationstyle.bottomSheetStyle,
          padding: AppDimens.p16,
          child: const Center(child: Text('Taksi kategoriyalari topilmadi')),
        );
      }

      if (selectedTaxiId.isEmpty && taxis.isNotEmpty) {
        selectedTaxiId = taxis[0].id;
      }

      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        minChildSize: 0.3,
        maxChildSize: 0.8,
        shouldCloseOnMinExtent: false,

        builder: (context, scrollController) {
          return DecoratedBox(
            decoration: Decorationstyle.bottomSheetStyle,
            child: Padding(
              padding: AppDimens.p16,

              child: CustomScrollView(
                controller: scrollController,
                physics: const ClampingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Column(
                      children: [
                        AppDimens.height10,
                        Center(
                          child: Container(
                            width: AppDimens.d40,
                            height: 5,
                            decoration: BoxDecoration(
                              color: AppColors.greey,
                              borderRadius: AppDimens.borderRadiusCircular10,
                            ),
                          ),
                        ),
                        AppDimens.height20,
                        Padding(
                          padding: AppDimens.p12,
                          child: Text(
                            'Taksi turini tanlang',
                            style: AppTextStyle.heading3,
                          ),
                        ),
                        AppDimens.height10,
                      ],
                    ),
                  ),

                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: AppDimens.d130,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: taxis.length,
                        itemBuilder: (context, index) {
                          final taxi = taxis[index];
                          final isSelected = index == _selectedIndex;

                          final LocationController locController = Get.find<LocationController>();
                          final double estimatedPrice = locController.estimatedPrice.value;
                          final double basePrice = (taxi.price is num) ? (taxi.price as num).toDouble() : double.tryParse(taxi.price?.toString() ?? '5000') ?? 5000.0;
                          final double totalPrice = estimatedPrice > 0 ? (estimatedPrice + (basePrice / 10)) : basePrice;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedIndex = index;
                                selectedTaxiId = taxi.id;
                              });
                            },
                            child: TaxiCard(
                              title: taxi.name ?? 'Unknown',
                              imagePath:
                                  (taxi.iconUrl.isNotEmpty &&
                                      taxi.iconUrl.startsWith('http'))
                                  ? taxi.iconUrl
                                  : '${AppAndpoint.baseUrl}${taxi.iconUrl}',
                              price: "${totalPrice.toStringAsFixed(0)} so'm",
                              isSelected: isSelected,
                              index: index,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  const SliverToBoxAdapter(child: AppDimens.height20),

                  SliverList(
                    delegate: SliverChildListDelegate([
                      Padding(
                        padding: AppDimens.p12,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'To\'lov usuli',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                // Add Card tugmasi
                                TextButton.icon(
                                  onPressed: () async {
                                    await Get.toNamed(RouteName.addCard);
                                    _loadCards();
                                  },
                                  icon: const Icon(Icons.add_card, size: 16),
                                  label: const Text('Karta qo\'shish'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.green,
                                  ),
                                ),
                              ],
                            ),
                            AppDimens.height10,
                            Obx(() {
                              final card = _cardController.defaultCard.value;

                              if (card == null) {
                                return MaterialButton(
                                  elevation: 2,
                                  color: AppColors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  onPressed: () async {
                                    await Get.toNamed(RouteName.addCard);
                                    _loadCards();
                                  },
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.add_card, size: 20),
                                      AppDimens.width8,
                                      Text('Karta qo\'shing'),
                                    ],
                                  ),
                                );
                              }

                              return MaterialButton(
                                elevation: 2,
                                color: AppColors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                onPressed: () async {
                                  _loadCards();
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppIcon.card,
                                    AppDimens.width8,
                                    Text(
                                      card.maskedCardNumber,
                                      style: AppTextStyle.inter400Green2,
                                    ),
                                    AppDimens.width8,
                                    Text(
                                      card.expiryDate,
                                      style: AppTextStyle.inter400Green2
                                          .copyWith(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            AppDimens.height20,

                            _promoCode.isNotEmpty
                                ? Container(
                                    padding: AppDimens.p8,
                                    decoration: BoxDecoration(
                                      color: AppColors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          ' Promocod aktiv: $_promoCode',
                                          style: AppTextStyle.inter400Green2,
                                        ),
                                        InkWell(
                                          onTap: () {
                                            setState(() => _promoCode = '');
                                          },
                                          child: const Icon(
                                            Icons.close,
                                            size: 16,
                                            color: AppColors.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: () async {
                                      final result = await Get.toNamed(
                                        RoutePath.addPromocod,
                                      );
                                      if (result is String &&
                                          result.isNotEmpty) {
                                        setState(() => _promoCode = result);
                                        log(' Promocod: $_promoCode');
                                      }
                                    },
                                    child: Text(
                                      context.l10n!.addPromocod,
                                      style: AppTextStyle.inter400Green2,
                                    ),
                                  ),

                            AppDimens.height30,

                            // Radio buttons
                            Column(
                              children: [
                                // RadioListTile ishlatish qulayroq
                                RadioListTile<bool>(
                                  title: const Text('💳 To\'lov kartadan'),
                                  value: true,
                                  groupValue: _isCard,
                                  activeColor: AppColors.green,
                                  onChanged: (value) =>
                                      setState(() => _isCard = value!),
                                  contentPadding: EdgeInsets.zero,
                                ),
                                RadioListTile<bool>(
                                  title: const Text(' To\'lov naqd'),
                                  value: false,
                                  groupValue: _isCard,
                                  activeColor: AppColors.green,
                                  onChanged: (value) =>
                                      setState(() => _isCard = value!),
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ],
                            ),

                            AppDimens.height40,

                            Center(
                              child: Button(
                                width: double.infinity,
                                txt: _isCreatingOrder
                                    ? context.l10n!.loading
                                    : context.l10n!.orderTaxi,
                                onTap: _isCreatingOrder ? () {} : _createOrder,
                              ),
                            ),
                            AppDimens.height20,
                          ],
                        ),
                      ),
                    ]),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }
}
