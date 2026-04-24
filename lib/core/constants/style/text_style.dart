import 'package:yula/core/all_file_path/all_file_path.dart';

sealed class AppTextStyle {
  static final heading1 = GoogleFonts.ptSans(
    fontWeight: FontWeight.bold,
    fontSize: 15,
    letterSpacing: 0.0,
    color: AppColors.black01,
  );
  static const white = TextStyle(color: Colors.white);
  static final heading2 = GoogleFonts.inter(
    fontWeight: FontWeight.w700,
    fontSize: 18,
    letterSpacing: 0.2,
    color: AppColors.black01,
  );
  static final inter400 = GoogleFonts.inter(
    fontWeight: FontWeight.w400,
    fontSize: 15,
    color: AppColors.greey,
  );

  static final inter400Black = GoogleFonts.inter(
    fontWeight: FontWeight.w400,
    fontSize: 15,
    //letterSpacing: 0.3,
    color: AppColors.black,
  );

  static final drawerTextStyle = GoogleFonts.ptSans(
    fontWeight: FontWeight.w700,
    fontSize: 13,
    color: AppColors.black,
  );
  static final promocodStyle = TextStyle(
    letterSpacing: 4.06,
    fontWeight: FontWeight.w900,
    fontSize: 32,
    color: AppColors.green,
  );
  static final greyColor = GoogleFonts.ptSans(
    fontSize: 12,
    height: 1.5,
    color: AppColors.greey,
  );
  static final inter400Green = GoogleFonts.inter(
    fontWeight: FontWeight.w400,
    fontSize: 16,
    decoration: TextDecoration.underline,
    decorationColor: AppColors.green,
    color: AppColors.green,
  );

  static final inter400Green2 = GoogleFonts.inter(
    fontWeight: FontWeight.w400,
    fontSize: 16,

    decorationColor: AppColors.green,
    color: AppColors.green,
  );
  static const white22 = TextStyle(
    color: Colors.white,
    fontSize: 22,
    letterSpacing: 2,
  );

  static final white14 = TextStyle(color: AppColors.white, fontSize: 14);
  static final heading2White = GoogleFonts.inter(
    fontWeight: FontWeight.w700,
    fontSize: 18,
    letterSpacing: 0.2,
    color: AppColors.white,
  );
  static final interLine = GoogleFonts.inter(
    fontWeight: FontWeight.w400,
    fontSize: 15,
    color: AppColors.greey,
    decoration: TextDecoration.underline,
  );

  static final forAppBar = GoogleFonts.ptSans(
    fontWeight: FontWeight.w700,
    fontSize: 20,
    color: AppColors.black,
  );

  static final forAppBarWhite = GoogleFonts.ptSans(
    fontWeight: FontWeight.w700,
    fontSize: 20,
    color: AppColors.white,
  );

  static final heading3ptSans = GoogleFonts.ptSans(
    fontWeight: FontWeight.bold,
    fontSize: 15,
    color: AppColors.black,
  );
  static final headingw700 = GoogleFonts.ptSans(
    fontWeight: FontWeight.w600,
    fontSize: 16,
    color: AppColors.black,
  );

  static final heading3 = GoogleFonts.inter(
    fontWeight: FontWeight.w400,
    fontSize: 15,
    letterSpacing: 0.0,
    color: AppColors.black01,
  );
  static final textStyle16Black = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.black,
  );
}

/// todo style
sealed class Decorationstyle {
  static const bottomSheetStyle = BoxDecoration(
    color: AppColors.white,
    borderRadius: BorderRadius.vertical(top: AppDimens.r20),
  );
}
