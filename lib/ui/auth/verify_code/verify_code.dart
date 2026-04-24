import 'dart:async';
import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class VerifyCode extends StatefulWidget {
  final String email;
  const VerifyCode({super.key, required this.email});

  @override
  State<VerifyCode> createState() => _VerifyCodeState();
}

class _VerifyCodeState extends State<VerifyCode> {
  final StreamController<String> _codeController = StreamController<String>();
  String _code = "";
  int _seconds = 60;
  Timer? _timer;
  bool _isLoading = false;

  final Dio _dio = Dio(
    BaseOptions(baseUrl: AppAndpoint.baseUrl),
  );

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _seconds = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_seconds > 0) {
        setState(() => _seconds--);
      } else {
        timer.cancel();
      }
    });
  }

  void _onNumberTap(String value) {
    if (_code.length < 6) {
      setState(() => _code += value);
      _codeController.add(_code);
    }
  }

  void _onBackspace() {
    if (_code.isNotEmpty) {
      setState(() => _code = _code.substring(0, _code.length - 1));
      _codeController.add(_code);
    }
  }

  Future<void> _verifyCode() async {
    if (_code.length != 6) return;

    setState(() => _isLoading = true);
    try {
      final response = await _dio.post(
        "/otp/verify",
        data: {"email": widget.email, "otp": _code, "lang": "uz"},
      );

      log("✅ Response: ${response.data}");

      if (response.statusCode == 201 && response.data["success"] == true) {
        if (!mounted) return;
        Get.offAllNamed(RouteName.profile);
      } else {
        if (!mounted) return;
        Get.offAllNamed(RouteName.profile);
        // AppDialog.error(
        //   context: context,
        //   title: "Xatolik",
        //   content: response.data["message"] ?? "Kod noto‘g‘ri",
        // );
      }
    } on DioException catch (e) {
      if (!mounted) return;
      final msg = e.response?.data["message"] ?? "Server xatosi";
      Get.offAllNamed(RouteName.profile);

      //   AppDialog.error(context: context, title: "Xatolik", content: msg);
      log("❌ Dio Error: ${e.response?.data}");
    } catch (e) {
      if (!mounted) return;
      AppDialog.error(
        context: context,
        title: "Xatolik",
        content: "Kutilmagan xato yuz berdi",
      );
      log("❌ Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        leading: const BackButton(),
        title: Text(context.l10n!.verifyCode),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                AppDimens.height20,
                Text(
                  "${context.l10n!.email} ${widget.email} ",
                  textAlign: TextAlign.center,
                  style: AppTextStyle.inter400,
                ),
                AppDimens.height40,

                // OTP UI
                StreamBuilder<String>(
                  stream: _codeController.stream,
                  initialData: "",
                  builder: (context, snapshot) {
                    final code = snapshot.data ?? "";
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(6, (index) {
                        return Container(
                          width: 40,
                          height: 55,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: AppColors.green,
                                width: 2,
                              ),
                            ),
                          ),
                          child: Text(
                            index < code.length ? code[index] : "",
                            style: TextStyle(
                              color: AppColors.green,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),

                AppDimens.height20,

                _seconds > 0
                    ? Text(
                        "${context.l10n!.input} ${_seconds.toString().padLeft(2, '0')}",
                        style: AppTextStyle.inter400Green,
                      )
                    : TextButton(
                        onPressed: () {
                          _startTimer();
                          setState(() {
                            _code = "";
                          });
                          _codeController.add(_code);
                        },
                        child: Text(
                          context.l10n!.resendCode,
                          style: AppTextStyle.interLine,
                        ),
                      ),

                AppDimens.height20,

                _isLoading
                    ? const CircularProgressIndicator()
                    : _code.length == 6
                    ? Button(txt: context.l10n!.sendCode, onTap: _verifyCode)
                    : const SizedBox(height: 56),

                AppDimens.height20,
                _buildKeypad(),
                AppDimens.height56,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    final buttons = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['✓', '0', '⌫'],
    ];

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: buttons.map((row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: row.map((label) {
              return GestureDetector(
                onTap: () {
                  if (label == '⌫') {
                    _onBackspace();
                  } else if (label == '✓') {
                    _verifyCode();
                  } else {
                    _onNumberTap(label);
                  }
                },
                child: Container(
                  width: 80,
                  height: 80,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: label == '✓' ? AppColors.green2 : Colors.transparent,
                    border: Border.all(color: AppColors.transparent),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 26,
                      color: label == '✓'
                          ? AppColors.green
                          : label == '⌫'
                          ? AppColors.greey
                          : AppColors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
