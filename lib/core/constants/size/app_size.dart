import 'package:yula/core/all_file_path/all_file_path.dart';

sealed class AppDimens {
  //! height
  static const height4 = SizedBox(height: 4);

  static const height20 = SizedBox(height: 20);
  static const height30 = SizedBox(height: 30);

  static const height60 = SizedBox(height: 60);
  static const height40 = SizedBox(height: 40);
  static const height56 = SizedBox(height: 56);

  static const height80 = SizedBox(height: 80);

  static const height10 = SizedBox(height: 10);
  static const height8 = SizedBox(width: 8);
  static const height16 = SizedBox(width: 16);

  //! spacer
  static const spacer = Spacer();

  //! width
  static const width20 = SizedBox(width: 20);

  static const width10 = SizedBox(width: 10);
  static const width8 = SizedBox(width: 8);
  static const width5 = SizedBox(width: 5);

  //! size!
  static const d30 = 30.0;
  static const d26 = 26.0;

  static const d36 = 36.0;
  static const d170 = 170.0;

  static const d249 = 249.0;
  static const d82 = 82.0;
  static const d71 = 71.0;
  static const d120 = 120.0;
  static const d100 = 100.0;

  static const d130 = 130.0;
  static const d150 = 150.0;

  static const d217 = 217.0;
  static const d200 = 200.0;

  static const d303 = 303.0;
  static const d245 = 245.0;

  static const d56 = 56.0;
  static const d60 = 60.0;

  static const d45 = 45.0;
  static const d40 = 40.0;

  //! Padding
  static const p12 = EdgeInsets.all(12);
  static const p8 = EdgeInsets.all(8);

  //p= padding ,   o = only , L=Left
  static const pOL12 = EdgeInsets.only(left: 12);

  static const p16 = EdgeInsets.all(16);
  static const symetricVertical8 = EdgeInsets.symmetric(vertical: 8);
  static const p20 = EdgeInsets.all(20);
  static const oR55 = const EdgeInsets.only(right: 55.0);
  static const symmetricHorizontal20Vertical16 = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 16,
  );
  static const oLR = EdgeInsets.only(left: 74, right: 34);

  static const oLeftP12 = EdgeInsets.only(left: 12.0);
  static const oLeftTopP12 = EdgeInsets.only(left: 12.0, top: 32);

  static const pOnlyLeft12 = EdgeInsets.only(left: 12, bottom: 8);
  //! radius
  static const r15 = Radius.circular(15);
  static final r4 = BorderRadius.circular(4);

  static const r30 = Radius.circular(30);
  static const r20 = Radius.circular(20);
  //! border radius
  static const borderRVertical24 = BorderRadius.vertical(
    top: Radius.circular(24),
  );
  static final borderRadiusCircular10 = BorderRadius.circular(10);
  static final borderRadiusCircular12 = BorderRadius.circular(12);
  static final borderRadiusCircular16 = BorderRadius.circular(16);

  static final borderRadiusCircular20 = BorderRadius.circular(20);
}

sealed class AppShape {
  static final circle = CircleBorder();
  static final borderRadiusCircular12 = BorderRadius.circular(12);
  static final rectangle = RoundedRectangleBorder();
  static final rectangle15 = RoundedRectangleBorder(
    borderRadius: BorderRadiusGeometry.circular(15),
  );
}
