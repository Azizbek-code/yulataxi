import 'package:yula/core/all_file_path/all_file_path.dart';

sealed class CustomLine {
  static Widget divider1() {
    return const Divider(height: 4, color: AppColors.greey);
  }

  static final profileLine = Padding(
    padding: AppDimens.oLR,
    child: CustomLine.divider1(),
  );
}

class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.green),
    );
  }
}
