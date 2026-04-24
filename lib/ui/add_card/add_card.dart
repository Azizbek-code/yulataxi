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
    // Controller'dan mavjud qiymatlarni yuklash
    _cardUserName.text = cardC.userName.value;
    _cardNumber.text = cardC.cardNumber.value;
    _mmyy.text = cardC.year.value;
  }

  @override
  Widget build(BuildContext context) {

    @override
    void dispose() {
      super.dispose();
      _cardNumber.dispose();
      _cardUserName.dispose();
      _mmyy.dispose();
      _cvvCode.dispose();
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: CustomAppBar(title: Text(context.l10n!.addCard)),
      body: Padding(
        padding: AppDimens.p16,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() => _cardPreview(context)),

              AppDimens.height20,

              inputField(
                _cardUserName,
                maxLength: 27,
                context.l10n!.userName,

                onChanged: (v) => cardC.userName.value = v,
              ),

              inputField(
                _cardNumber,
                context.l10n!.cardNumber,
                isNumber: true,
                maxLength: 16,
                keyboardType: TextInputType.number,
                onChanged: (v) => cardC.cardNumber.value = v,
              ),
              SizedBox(
                width: AppDimens.d82,
                child: inputField(
                  _mmyy,
                  context.l10n!.mmYy,
                  maxLength: 4,
                  keyboardType: TextInputType.number,
                  onChanged: (v) => cardC.year.value = v,
                ),
              ),

              // AppDimens.spacer,
              Obx(() => Button(
                    txt: cardC.isLoading.value 
                        ? 'Saqlanmoqda...' 
                        : context.l10n!.send,
                    onTap: cardC.isLoading.value ? () {} : () async {
                  _validator = Validator.cardValidator(
                    userName: _cardUserName.text,
                    cardNumber: _cardNumber.text,
                    mmYY: _mmyy.text,
                  );
                      
                  if (_validator) {
                        // Kartani saqlash
                        final success = await cardC.saveCard();
                        
                        if (success) {
                    EasyLoading.showSuccess(context.l10n!.successAddCard);
                          Future.delayed(const Duration(seconds: 1), () {
                      Get.back();
                    });
                        } else {
                          EasyLoading.showError('Kartani saqlashda xatolik');
                        }
                  } else {
                    EasyLoading.showError(context.l10n!.requiredInput);
                  }
                },
                width: double.infinity,
                  )),
              AppDimens.height40,
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardPreview(BuildContext context) {
    return Container(
      height: AppDimens.d200,
      width: double.infinity,
      padding: AppDimens.p20,
      decoration: BoxDecoration(
        borderRadius: AppDimens.borderRadiusCircular20,
        gradient: const LinearGradient(
          colors: [Color(0xFF512DA8), Color(0xFF673AB7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.borderColor,
            blurRadius: 1,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("BANK CARD", style: AppTextStyle.white14),
          AppDimens.spacer,
          Text(
            cardC.cardNumber.value.isEmpty
                ? "•••• •••• •••• ••••"
                : cardC.formatCardNumber(cardC.cardNumber.value),
            style: AppTextStyle.white22,
          ),
          AppDimens.height16,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                cardC.userName.value.isEmpty
                    ? context.l10n!.userName
                    : cardC.userName.value.toUpperCase(),
                style: AppTextStyle.white,
              ),
              Text(
                cardC.year.value.isEmpty
                    ? context.l10n!.mmYy
                    : cardC.year.value,
                style: AppTextStyle.white,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
