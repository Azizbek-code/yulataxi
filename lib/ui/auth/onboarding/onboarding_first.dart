import 'dart:developer';

import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class OnboardingFirst extends StatefulWidget {
  const OnboardingFirst({super.key});

  @override
  State<OnboardingFirst> createState() => _OnboardingFirstState();
}

class _OnboardingFirstState extends State<OnboardingFirst> {
  @override
  void initState() {
    super.initState();
  }

  Future<void> _initLocation() async {
    final locationService = Get.find<LocationService>();

    EasyLoading.show(status: context.l10n!.loadLocation);
    final Position? position = await locationService.getCurrentLocation();
    EasyLoading.dismiss();

    if (position != null) {
      log('User location: ${position.latitude}, ${position.longitude}');
      if (mounted) {
        Get.offAllNamed(RoutePath.signInWithPhone);
      }
    } else {
      log('Location permission not granted.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: SizedBox(
              height: AppDimens.d249,
              width: AppDimens.d249,
              child: Card(
                elevation: 0,
                color: AppColors.greyCircle,
                shape: AppShape.circle,
              ),
            ),
          ),
          AppDimens.height20,
          SizedBox(
            height: AppDimens.d56,
            width: AppDimens.d217,
            child: Text(
              context.l10n!.permissionLocation,
              style: AppTextStyle.heading2,
              textAlign: TextAlign.center,
            ),
          ),
          AppDimens.height10,
          SizedBox(
            height: AppDimens.d82,
            width: AppDimens.d217,
            child: Text(
              context.l10n!.dostup,
              style: AppTextStyle.heading3,
              textAlign: TextAlign.center,
            ),
          ),
          AppDimens.height40,
          Button(txt: context.l10n!.next, onTap: _initLocation),
        ],
      ),
    );
  }
}
