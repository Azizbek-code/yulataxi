import 'package:yula/core/all_file_path/all_file_path.dart';

const _taxiErrorImage = "assets/png/standard.png";

class LocationResultItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const LocationResultItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.map, color: Colors.green),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey.shade600)),
      onTap: onTap,
    );
  }
}

class TaxiCard extends StatelessWidget {
  const TaxiCard({
    super.key,
    required this.title,
    required this.imagePath,
    required this.price,
    required this.isSelected,
    required this.index,
  });
  final int index;
  final String title;
  final String imagePath;
  final String price;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimens.d120,
      margin: const EdgeInsets.only(right: 12, left: 5),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.green.withOpacity(0.1) : Colors.white,
        borderRadius: AppDimens.borderRadiusCircular12,
        border: Border.all(
          color: isSelected ? AppColors.green : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.network(
            "${AppAndpoint.baseUrl}/$imagePath",
            errorBuilder: (context, Object, error) {
              return Image.asset(_taxiErrorImage);
            },
          ),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.green : Colors.black,
            ),
          ),
          AppDimens.height4,
          Text(price, style: AppTextStyle.greyColor),
        ],
      ),
    );
  }
}

class PromoCard extends StatefulWidget {
  const PromoCard({super.key});

  @override
  State<PromoCard> createState() => _PromoCardState();
}

class _PromoCardState extends State<PromoCard> {
  @override
  Widget build(BuildContext context) {
    return const Card(
      color: AppColors.white,
      elevation: 8,
      child: Padding(
        padding: AppDimens.p12,
        child: SizedBox(
          height: AppDimens.d170,
          width: AppDimens.d303,
          child: Padding(
            padding: AppDimens.p16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Скидка 30%'),
                AppDimens.height10,
                Text("Светлана воспользовалась двумя поездками со скидкой 30%"),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileCard extends StatelessWidget {
  final String title;
  final Widget icon;
  const ProfileCard({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppDimens.d56,
      child: Card(
        elevation: 0,
        color: AppColors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            AppDimens.width20,
            icon,
            AppDimens.width20,
            Expanded(child: Text(title, overflow: TextOverflow.ellipsis)),
            AppDimens.width20,
          ],
        ),
      ),
    );
  }
}

class OptionCard extends StatelessWidget {
  const OptionCard({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.grey),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}

class FaqCards extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  const FaqCards({super.key, required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: AppDimens.p12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: AppDimens.d40,
            child: Row(
              children: [
                Text(text, style: AppTextStyle.inter400Black),
                AppDimens.spacer,
                AppIcon.arrowRight,
              ],
            ),
          ),
          CustomLine.divider1(),
        ],
      ),
    );
  }
}

class CircleTaxiCard extends StatelessWidget {
  final Widget widget;
  final VoidCallback onTap;
  const CircleTaxiCard({super.key, required this.widget, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: AppDimens.p16,
        child: SizedBox(
          width: AppDimens.d71,
          height: AppDimens.d71,
          child: Card(
            color: AppColors.white,
            elevation: 5,
            shape: AppShape.circle,
            child: Center(child: widget),
          ),
        ),
      ),
    );
  }
}
