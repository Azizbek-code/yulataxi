import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/core/widgets/card/card.dart';

class Promocod extends StatefulWidget {
  const Promocod({super.key});

  @override
  State<Promocod> createState() => _PromocodState();
}

class _PromocodState extends State<Promocod> {
  final ScrollController _controller = ScrollController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        color: AppColors.white,
        leading: BackButtonAppBar(),
        title: Text(context.l10n!.promo, style: AppTextStyle.forAppBar),
      ),
      body: Padding(
        padding: AppDimens.p16,
        child: Column(
          mainAxisSize: MainAxisSize.max,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ListView.builder(
                controller: _controller,
                scrollDirection: Axis.vertical,
                shrinkWrap: true,
                itemCount: 10,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => Get.toNamed(RoutePath.addPromocod),
                    child: PromoCard(),
                  );
                },
              ),
            ),

            Button(
              width: double.infinity,
              txt: context.l10n!.addPromocod,
              onTap: () => Get.toNamed(RoutePath.addPromocod),
            ),
            AppDimens.height30,
          ],
        ),
      ),
    );
  }
}
