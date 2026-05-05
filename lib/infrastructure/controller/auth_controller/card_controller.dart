import 'dart:developer';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class CardController extends GetxController {
  final CardRepository _cardRepository;

  CardController({required CardRepository cardRepository})
      : _cardRepository = cardRepository;

  // Form fields
  RxString cardNumber = ''.obs;
  RxString userName = ''.obs;
  RxString cardName = ''.obs;
  RxString year = ''.obs;
  RxString cvv = ''.obs;

  // Saqlangan kartalar
  final RxList<SavedCardModel> savedCards = <SavedCardModel>[].obs;
  final Rxn<SavedCardModel> defaultCard = Rxn<SavedCardModel>();
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadCards();
  }

  /// 📋 Kartalarni yuklash
  Future<void> loadCards() async {
    try {
      isLoading.value = true;
      savedCards.value = await _cardRepository.getAllCards();
      defaultCard.value = await _cardRepository.getDefaultCard();
      log('✅ ${savedCards.length} ta karta yuklandi');
      
      if (savedCards.isEmpty) {
        _addMockCards();
      }
    } catch (e) {
      log('❌ Kartalarni yuklashda xato: $e');
      _addMockCards();
    } finally {
      isLoading.value = false;
    }
  }

  void _addMockCards() {
    log("📝 Mock kartalar qo'shilmoqda...");
    final mockCard = SavedCardModel(
      id: "mock_card_1",
      cardNumber: "8600123456789012",
      cardholderName: "AZIZBEK",
      expiryDate: "12/26",
      isDefault: true,
    );
    savedCards.assignAll([mockCard]);
    defaultCard.value = mockCard;
  }

  /// 💾 Kartani saqlash
  Future<bool> saveCard() async {
    try {
      isLoading.value = true;

      final card = SavedCardModel(
        id: const Uuid().v4(),
        cardNumber: cardNumber.value.trim(),
        cardholderName: userName.value.trim(),
        expiryDate: year.value.trim(),
        isDefault: savedCards.isEmpty,
      );

      await _cardRepository.saveCard(card);
      await loadCards();

      // Form'ni tozalash
      clearForm();

      log('✅ Karta muvaffaqiyatli saqlandi');
      return true;
    } catch (e) {
      log('❌ Kartani saqlashda xato: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// ⭐ Default kartani o'rnatish
  Future<void> setDefaultCard(String cardId) async {
    try {
      await _cardRepository.setDefaultCard(cardId);
      await loadCards();
      log('⭐ Default karta o\'rnatildi');
    } catch (e) {
      log('❌ Default kartani o\'rnatishda xato: $e');
    }
  }

  /// 🗑️ Kartani o'chirish
  Future<void> deleteCard(String cardId) async {
    try {
      await _cardRepository.deleteCard(cardId);
      await loadCards();
      log('🗑️ Karta o\'chirildi');
    } catch (e) {
      log('❌ Kartani o\'chirishda xato: $e');
    }
  }

  /// 🧹 Form'ni tozalash
  void clearForm() {
    cardNumber.value = '';
    userName.value = '';
    cardName.value = '';
    year.value = '';
    cvv.value = '';
  }

  /// 🎭 Karta raqamini formatlash (1234 5678 9012 3456)
  String formatCardNumber(String value) {
    return value.replaceAllMapped(RegExp(r".{4}"), (m) => "${m.group(0)} ");
  }

  /// 🔒 Karta raqamini mask qilish (**** **** **** 1234)
  String maskCardNumber(String value) {
    if (value.length >= 4) {
      return '**** **** **** ${value.substring(value.length - 4)}';
    }
    return value;
  }
}
