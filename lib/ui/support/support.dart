import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class Support extends StatefulWidget {
  const Support({super.key});

  @override
  State<Support> createState() => _SupportState();
}

class _SupportState extends State<Support> {
  double _size = AppDimens.d303;
  final _call = CallServiceImpl();

  @override
  Widget build(BuildContext context) {
    _size = MediaQuery.of(context).size.height * 0.3;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        leading: const BackButtonAppBar(),
        title: Text(context.l10n!.support, style: AppTextStyle.forAppBarWhite),
        color: AppColors.green,
      ),
      body: Stack(
        alignment: Alignment.topCenter,
        children: [
          // 🔹 Yuqori yarmi — yashil fon
          FractionallySizedBox(
            alignment: Alignment.topCenter,
            heightFactor: 0.4, // ekranning 50% qismini oladi
            child: Container(color: AppColors.green),
          ),

          // 🔹 Pastki yarmi — oq fon
          FractionallySizedBox(
            alignment: Alignment.bottomCenter,
            heightFactor: 0.5, // qolgan 50%
            child: Container(color: AppColors.green),
          ),

          // 🔹 Yuqoridagi widgetlar (ustiga joylashgan)
          Column(
            children: [
              SizedBox(height: _size),

              Container(
                width: MediaQuery.of(context).size.width * 0.9,
                padding: AppDimens.p16,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: AppDimens.borderRadiusCircular16,
                  boxShadow: [
                    const BoxShadow(
                      color: AppColors.greey4,
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => Get.toNamed(RoutePath.faqs),
                      child: ListTile(
                        title: Text(context.l10n!.faq),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      ),
                    ),
                    CustomLine.divider1(),
                    GestureDetector(
                      onTap: () => Get.toNamed(RoutePath.chatList),
                      child: ListTile(
                        title: Text(context.l10n!.previus),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      ),
                    ),
                    CustomLine.divider1(),

                    GestureDetector(
                      onTap: () async {
                        _call.call(number: "+998901234567");
                      },
                      child: ListTile(
                        title: const Text("Admin"),
                        trailing: AppIcon.phone,
                      ),
                    ),
                  ],
                ),
              ),

              AppDimens.height40,
            ],
          ),
        ],
      ),
    );
  }
}
