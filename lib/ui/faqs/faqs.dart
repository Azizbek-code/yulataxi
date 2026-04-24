import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/core/widgets/card/card.dart';

class Faqs extends StatefulWidget {
  const Faqs({super.key});

  @override
  State<Faqs> createState() => _FaqsState();
}

class _FaqsState extends State<Faqs> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        leading: BackButtonAppBar(),
        title: Text(context.l10n!.faq),
      ),
      body: Padding(
        padding: AppDimens.p16,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppDimens.height30,
              Padding(
                padding: AppDimens.pOL12,
                child: Text(
                  context.l10n!.account1,
                  style: AppTextStyle.forAppBar,
                ),
              ),
              FaqCards(text: context.l10n!.unblockAccount),
              FaqCards(text: context.l10n!.changePhoneNumber),
              FaqCards(text: context.l10n!.confidentiality),
              AppDimens.height30,
              Padding(
                padding: AppDimens.pOL12,
                child: Text(
                  context.l10n!.payment,
                  style: AppTextStyle.forAppBar,
                ),
              ),

              FaqCards(text: context.l10n!.paymentAcceped),
              FaqCards(text: context.l10n!.tripRating),

              FaqCards(text: context.l10n!.tripCancelTravel),

              FaqCards(text: context.l10n!.paymentForDamage),
            ],
          ),
        ),
      ),
    );
  }
}
