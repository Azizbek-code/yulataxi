import 'dart:convert';
import 'dart:developer';
import 'package:yula/core/all_file_path/all_file_path.dart';

/// 💳 Card Repository - Kartalarni boshqarish
class CardRepository {
  final SecureStorageService _secureStorage;

  // Storage keys
  static const String _cardsKey = 'saved_cards';
  static const String _defaultCardKey = 'default_card_id';

  CardRepository({required SecureStorageService secureStorage})
      : _secureStorage = secureStorage;

  /// 💾 Kartani saqlash
  Future<void> saveCard(SavedCardModel card) async {
    try {
      final cards = await getAllCards();

      // Agar birinchi karta bo'lsa, default qilib belgilash
      if (cards.isEmpty) {
        card = card.copyWith(isDefault: true);
        await _setDefaultCardId(card.id);
      }

      // Agar karta allaqachon mavjud bo'lsa, yangilash
      final existingIndex = cards.indexWhere((c) => c.id == card.id);
      if (existingIndex != -1) {
        cards[existingIndex] = card;
      } else {
        cards.add(card);
      }

      // Saqlash
      final cardsJson = cards.map((c) => c.toJson()).toList();
      await _secureStorage.write(_cardsKey, jsonEncode(cardsJson));

      log('✅ Karta saqlandi: ${card.maskedCardNumber}');
    } catch (e) {
      log('❌ Karta saqlashda xato: $e');
      rethrow;
    }
  }

  /// 📋 Barcha kartalarni olish
  Future<List<SavedCardModel>> getAllCards() async {
    try {
      final cardsString = await _secureStorage.read(_cardsKey);

      if (cardsString == null || cardsString.isEmpty) {
        return [];
      }

      final List<dynamic> cardsJson = jsonDecode(cardsString);
      final cards =
          cardsJson.map((json) => SavedCardModel.fromJson(json)).toList();

      log('📋 ${cards.length} ta karta topildi');
      return cards;
    } catch (e) {
      log('❌ Kartalarni olishda xato: $e');
      return [];
    }
  }

  /// 💳 Default kartani olish
  Future<SavedCardModel?> getDefaultCard() async {
    try {
      final cards = await getAllCards();

      if (cards.isEmpty) {
        log('⚠️ Hech qanday karta mavjud emas');
        return null;
      }

      // Default card ID'ni tekshirish
      final defaultCardId = await _secureStorage.read(_defaultCardKey);

      if (defaultCardId != null) {
        final defaultCard = cards.firstWhere(
          (c) => c.id == defaultCardId,
          orElse: () => cards.first,
        );
        log('💳 Default karta: ${defaultCard.maskedCardNumber}');
        return defaultCard;
      }

      // Agar default yo'q bo'lsa, birinchisini qaytarish
      log('💳 Birinchi karta qaytarildi: ${cards.first.maskedCardNumber}');
      return cards.first;
    } catch (e) {
      log('❌ Default kartani olishda xato: $e');
      return null;
    }
  }

  /// 🎯 Kartani ID bo'yicha olish
  Future<SavedCardModel?> getCardById(String id) async {
    try {
      final cards = await getAllCards();
      return cards.firstWhere(
        (c) => c.id == id,
        orElse: () => throw Exception('Karta topilmadi: $id'),
      );
    } catch (e) {
      log('❌ Kartani olishda xato: $e');
      return null;
    }
  }

  /// ⭐ Default kartani o'rnatish
  Future<void> setDefaultCard(String cardId) async {
    try {
      final cards = await getAllCards();
      
      // Barcha kartalarni default'dan chiqarish
      final updatedCards = cards.map((c) {
        return c.copyWith(isDefault: c.id == cardId);
      }).toList();

      // Saqlash
      final cardsJson = updatedCards.map((c) => c.toJson()).toList();
      await _secureStorage.write(_cardsKey, jsonEncode(cardsJson));
      await _setDefaultCardId(cardId);

      log('⭐ Default karta o\'rnatildi: $cardId');
    } catch (e) {
      log('❌ Default kartani o\'rnatishda xato: $e');
      rethrow;
    }
  }

  /// 🗑️ Kartani o'chirish
  Future<void> deleteCard(String cardId) async {
    try {
      final cards = await getAllCards();
      final cardToDelete = cards.firstWhere((c) => c.id == cardId);
      
      cards.removeWhere((c) => c.id == cardId);

      // Agar o'chirilgan karta default bo'lsa, yangisini default qilish
      if (cardToDelete.isDefault && cards.isNotEmpty) {
        cards.first = cards.first.copyWith(isDefault: true);
        await _setDefaultCardId(cards.first.id);
      } else if (cards.isEmpty) {
        await _secureStorage.delete(_defaultCardKey);
      }

      // Saqlash
      final cardsJson = cards.map((c) => c.toJson()).toList();
      await _secureStorage.write(_cardsKey, jsonEncode(cardsJson));

      log('🗑️ Karta o\'chirildi: $cardId');
    } catch (e) {
      log('❌ Kartani o\'chirishda xato: $e');
      rethrow;
    }
  }

  /// 🧹 Barcha kartalarni o'chirish
  Future<void> deleteAllCards() async {
    try {
      await _secureStorage.delete(_cardsKey);
      await _secureStorage.delete(_defaultCardKey);
      log('🧹 Barcha kartalar o\'chirildi');
    } catch (e) {
      log('❌ Kartalarni o\'chirishda xato: $e');
      rethrow;
    }
  }

  /// 📊 Kartalar sonini olish
  Future<int> getCardsCount() async {
    final cards = await getAllCards();
    return cards.length;
  }

  /// 🔒 Private: Default card ID'ni saqlash
  Future<void> _setDefaultCardId(String cardId) async {
    await _secureStorage.write(_defaultCardKey, cardId);
  }
}






