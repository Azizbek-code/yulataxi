import 'dart:developer';

import 'package:yula/core/all_file_path/all_file_path.dart';

class CallServiceImpl extends CallService {
  @override
  Future<void> call({required String number}) async {
    final Uri launchUri = Uri(scheme: 'tel', path: number);
    log("CallServiceImpl start $number");

    if (!await launchUrl(launchUri)) {
      log("CallServiceImpl error $launchUri");
      throw 'Could not launch $launchUri';
    }
  }
}
