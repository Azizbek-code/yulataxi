import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/core/widgets/card/card.dart';

const _taxiImg = "assets/png/Group.png";

/// 3 - taxi bottom sheet
class TaxiBottomSheet extends StatefulWidget {
  const TaxiBottomSheet({super.key});

  @override
  State<TaxiBottomSheet> createState() => _TaxiBottomSheetState();
}

class _TaxiBottomSheetState extends State<TaxiBottomSheet> {
  final CallServiceImpl callService = CallServiceImpl();

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.5,
      minChildSize: 0.2,
      maxChildSize: 0.6,
      builder: (context, scrollController) {
        return Container(
          padding: AppDimens.p12,
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: AppDimens.r20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                _taxiImg,
                width: AppDimens.d71,
                height: AppDimens.d71,
                fit: BoxFit.cover,
              ),
              AppDimens.height20,
              Row(
                children: [
                  Text('Andrey', style: AppTextStyle.forAppBar),
                  AppDimens.spacer,
                  Container(
                    width: 95,
                    height: 22,
                    decoration: BoxDecoration(
                      borderRadius: AppDimens.borderRadiusCircular16,
                      color: AppColors.greey5,
                    ),
                    child: Center(
                      child: Text(
                        "00 A 000 AA",
                        style: AppTextStyle.drawerTextStyle,
                      ),
                    ),
                  ),
                  AppDimens.width5,
                ],
              ),
              AppDimens.height30,
              Row(
                children: [
                  const Icon(Icons.star, size: 27, color: AppColors.starColor),
                  AppDimens.width10,

                  const Text("4.8"),
                  AppDimens.spacer,
                  Text("Lacetti", style: AppTextStyle.inter400Black),

                  AppDimens.width5,
                ],
              ),
              AppDimens.height16,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleTaxiCard(
                    widget: AppIcon.call2,
                    onTap: () async {
                      debugPrint("tap tap ");
                      await callService.call(number: "+998901234567");
                    },
                  ),
                  CircleTaxiCard(widget: AppIcon.message, onTap: () {}),

                  CircleTaxiCard(widget: AppIcon.cancel, onTap: () {}),
                ],
              ),
              AppDimens.spacer,
              SizedBox(
                height: AppDimens.d60,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Button(
                      width: double.infinity,
                      txt: context.l10n!.writeDriver,
                      onTap: () {},
                    ),
                    AppDimens.spacer,
                    IconButton.filled(
                      iconSize: 40,
                      style: ButtonStyle(
                        shape: WidgetStatePropertyAll(AppShape.rectangle15),
                        backgroundColor: WidgetStatePropertyAll(
                          AppColors.greey4,
                        ),
                      ),
                      onPressed: () => Get.back(),
                      icon: AppIcon.cancel,
                    ),
                    AppDimens.width10,
                  ],
                ),
              ),
              AppDimens.height10,
            ],
          ),
        );
      },
    );
  }
}
