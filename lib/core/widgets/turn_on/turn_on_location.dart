import 'package:yula/core/all_file_path/all_file_path.dart';

class TurnOnLocation extends StatelessWidget {
  const TurnOnLocation({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_off, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          const Text("Iltimos, joylashuvni yoqing"),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => Geolocator.openLocationSettings(),
            child: const Text("Joylashuvni yoqish"),
          ),
        ],
      ),
    );
  }
}
