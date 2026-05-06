import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class AddCard extends StatefulWidget {
  const AddCard({super.key});

  @override
  State<AddCard> createState() => _AddCardState();
}

class _AddCardState extends State<AddCard> {
  final CardController cardC = Get.find<CardController>();
  final _cardUserName = TextEditingController();
  final _cardNumber = TextEditingController();
  final _mmyy = TextEditingController();
  final _cvvCode = TextEditingController();
  bool _validator = false;

  @override
  void initState() {
    super.initState();
    _cardUserName.text = cardC.userName.value;
    _cardNumber.text = cardC.cardNumber.value;
    _mmyy.text = cardC.year.value;
  }

  @override
  void dispose() {
    _cardNumber.dispose();
    _cardUserName.dispose();
    _mmyy.dispose();
    _cvvCode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
          context.l10n?.addCard ?? "Karta qo'shish",
          style: const TextStyle(color: AppColors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Obx(() => _buildModernCardPreview(context)),
            const SizedBox(height: 40),
            
            _buildInputField(
              label: context.l10n!.userName,
              controller: _cardUserName,
              hint: "ISM FAMILIYA",
              onChanged: (v) => cardC.userName.value = v,
            ),
            const SizedBox(height: 20),
            _buildInputField(
              label: context.l10n!.cardNumber,
              controller: _cardNumber,
              hint: "0000 0000 0000 0000",
              keyboardType: TextInputType.number,
              maxLength: 16,
              onChanged: (v) => cardC.cardNumber.value = v,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildInputField(
                    label: context.l10n!.mmYy,
                    controller: _mmyy,
                    hint: "00/00",
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    onChanged: (v) => cardC.year.value = v,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _buildInputField(
                    label: "CVV",
                    controller: _cvvCode,
                    hint: "000",
                    keyboardType: TextInputType.number,
                    maxLength: 3,
                    obscureText: true,
                    onChanged: (v) {},
                  ),
                ),
              ],
            ),
            const SizedBox(height: 60),
            Obx(() => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: cardC.isLoading.value ? null : _saveCard,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.black01,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text(
                      cardC.isLoading.value ? 'Saqlanmoqda...' : context.l10n!.send,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                )),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Future<void> _saveCard() async {
    _validator = Validator.cardValidator(
      userName: _cardUserName.text,
      cardNumber: _cardNumber.text,
      mmYY: _mmyy.text,
    );

    if (_validator) {
      final success = await cardC.saveCard();
      if (success) {
        EasyLoading.showSuccess(context.l10n!.successAddCard);
        Future.delayed(const Duration(seconds: 1), () => Get.back());
      } else {
        EasyLoading.showError('Kartani saqlashda xatolik');
      }
    } else {
      EasyLoading.showError(context.l10n!.requiredInput);
    }
  }

  Widget _buildModernCardPreview(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 210,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          colors: [Color(0xFF2C3E50), Color(0xFF000000)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("CARD", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
              Icon(Icons.wifi_rounded, color: Colors.white.withOpacity(0.5), size: 24),
            ],
          ),
          Text(
            cardC.cardNumber.value.isEmpty ? "•••• •••• •••• ••••" : cardC.formatCardNumber(cardC.cardNumber.value),
            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w500, letterSpacing: 2),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("HOLDER", style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    cardC.userName.value.isEmpty ? "FULL NAME" : cardC.userName.value.toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("EXPIRES", style: TextStyle(color: Colors.white60, fontSize: 10, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    cardC.year.value.isEmpty ? "00/00" : cardC.year.value,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    bool obscureText = false,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blueGrey[800])),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          onChanged: onChanged,
          keyboardType: keyboardType,
          maxLength: maxLength,
          obscureText: obscureText,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          decoration: InputDecoration(
            hintText: hint,
            counterText: "",
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.green, width: 2)),
          ),
        ),
      ],
    );
  }
}
