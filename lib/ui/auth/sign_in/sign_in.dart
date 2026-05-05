import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  @override
  void initState() {
    super.initState();
    // Redirect to phone login as per new API documentation
    Future.microtask(() => Get.offNamed(RoutePath.signInWithPhone));
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
