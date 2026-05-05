import 'package:yula/core/all_file_path/all_file_path.dart';

class Faqs extends StatefulWidget {
  const Faqs({super.key});

  @override
  State<Faqs> createState() => _FaqsState();
}

class _FaqsState extends State<Faqs> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.l10n?.faq ?? "Yordam",
          style: const TextStyle(color: AppColors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(context.l10n?.account1 ?? "Hisob"),
            _buildFaqItem(context.l10n?.unblockAccount ?? "Hisobni ochish"),
            _buildFaqItem(context.l10n?.changePhoneNumber ?? "Raqamni o'zgartirish"),
            _buildFaqItem(context.l10n?.confidentiality ?? "Maxfiylik"),
            
            const SizedBox(height: 32),
            _buildSectionHeader(context.l10n?.payment ?? "To'lov"),
            _buildFaqItem(context.l10n?.paymentAcceped ?? "Qabul qilingan to'lovlar"),
            _buildFaqItem(context.l10n?.tripRating ?? "Sayohatni baholash"),
            _buildFaqItem(context.l10n?.tripCancelTravel ?? "Bekor qilish narxi"),
            _buildFaqItem(context.l10n?.paymentForDamage ?? "Zarar uchun to'lov"),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 16),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey[400],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildFaqItem(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.black01),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
        onTap: () {},
      ),
    );
  }
}
