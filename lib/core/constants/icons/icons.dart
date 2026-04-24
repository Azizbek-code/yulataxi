import 'package:yula/core/all_file_path/all_file_path.dart';

sealed class AppIcon {
  static final facebook = SvgPicture.asset("assets/svg/facebook.svg");
  static final gmail = SvgPicture.asset("assets/svg/gmail.svg");
  static final call = SvgPicture.asset(
    "assets/svg/call.svg",
    colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.dstIn),
    height: AppDimens.d60,
    width: AppDimens.d60,
  );
  static const message = Icon(Icons.message);
  static const edit2 = Icon(Icons.edit, color: AppColors.white);
  static const locationGreen = Icon(Icons.location_on, color: AppColors.green);
  static const call2 = Icon(Icons.call);
  static const arrowRight = Icon(
    Icons.keyboard_arrow_right_outlined,
    color: AppColors.greey,
  );
  static final uzb = SvgPicture.asset(
    "assets/svg/uzb.svg",
    height: AppDimens.d60,
    width: AppDimens.d60,
  );
  static final gallaery = SvgPicture.asset(
    "assets/svg/gallery.svg",
    height: AppDimens.d40,
    width: AppDimens.d40,
  );
  static final finish = SvgPicture.asset(
    "assets/svg/flag.svg",
    height: AppDimens.d60,
    width: AppDimens.d60,
  );

  static final carTop = SvgPicture.asset(
    "assets/svg/car.svg",
    fit: BoxFit.cover,
  );
  static final taxiStandart = SvgPicture.asset(
    "assets/svg/standardcopy.svg",
    height: AppDimens.d60,
    width: AppDimens.d60,
  );
  static final en = SvgPicture.asset(
    "assets/svg/en.svg",
    height: AppDimens.d60,
    width: AppDimens.d60,
  );
  static final ru = SvgPicture.asset(
    "assets/svg/ru.svg",
    height: AppDimens.d60,
    width: AppDimens.d60,
  );

  static const back = Icon(Icons.arrow_back_ios_new_rounded);
  static const refresh = Icon(Icons.refresh, color: AppColors.green);

  static const edit = Icon(Icons.edit);

  static const cancel = Icon(Icons.cancel);
  static const searchGreen = Icon(Icons.search, color: AppColors.green);
  static final user = SvgPicture.asset("assets/svg/user.svg");
  static final openDrawer = SvgPicture.asset(
    "assets/svg/drawer.svg",
    height: AppDimens.d56,
    width: AppDimens.d56,
  );
  static const locationBlack = Icon(Icons.my_location, color: AppColors.black);
  static final loaction = SvgPicture.asset(
    "assets/svg/location.svg",
    height: AppDimens.d30,
    width: AppDimens.d30,
  );
  static const card = Icon(Icons.credit_card, color: AppColors.green);
  static const profile = Icon(Icons.person, color: AppColors.green);

  static final start = SvgPicture.asset(
    "assets/svg/ic_dest.svg",
    height: AppDimens.d30,
    width: AppDimens.d30,
  );
  static final mail = SvgPicture.asset("assets/svg/mail.svg");
  static final phone = SvgPicture.asset("assets/svg/phone.svg");
  static final facebook2 = SvgPicture.asset(
    "assets/svg/facebook.svg",
    height: 30,
    width: 30,
  );

  static final x = SvgPicture.asset("assets/svg/twitter.svg");
  static const backButton = Icon(Icons.arrow_back);
}
