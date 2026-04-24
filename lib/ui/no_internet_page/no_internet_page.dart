import 'package:yula/core/all_file_path/all_file_path.dart';

import 'package:get/get.dart';

class NoInternetPage extends StatefulWidget {
  const NoInternetPage({super.key});

  @override
  State<NoInternetPage> createState() => _NoInternetPageState();
}

class _NoInternetPageState extends State<NoInternetPage> {
  @override
  Widget build(BuildContext context) {
    final ConnectivityController connectivityController =
        Get.find<ConnectivityController>();
    final authController = Get.find<AuthController>();

    bool isLoggedIn = false;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.signal_wifi_off, size: 80, color: Colors.red),
              const SizedBox(height: 20),
              const Text(
                "Internet ulanishi mavjud emas",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                "Iltimos, Wi-Fi yoki mobil tarmog'ingizni tekshiring.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () async {
                  isLoggedIn = authController.isAuthenticated.value;

                  if (isLoggedIn) {
                    Get.back();
                  }

                  print("No internet page $isLoggedIn");
                  connectivityController.initConnectivity();
                },
                child: const Text("Qayta urinish"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
