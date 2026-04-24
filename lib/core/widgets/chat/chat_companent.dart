import 'dart:io';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class ChatInputWidget extends GetView<ChatController> {
  const ChatInputWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: AppDimens.p12,
          color: AppColors.white,
          child: Row(
            children: [
              IconButton(
                icon: AppIcon.gallaery,
                onPressed: controller.pickAndSendImage,
              ),
              Expanded(
                child: TextField(
                  controller: TextEditingController(),
                  decoration: InputDecoration(
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.greey4),
                      borderRadius: AppDimens.borderRadiusCircular20,
                    ),
                    hintText: context.l10n!.message,
                    disabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.greey4),
                      borderRadius: AppDimens.borderRadiusCircular20,
                    ),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: AppColors.red),
                      borderRadius: AppDimens.borderRadiusCircular20,
                    ),
                    filled: true,
                    fillColor: AppColors.white,
                  ),
                ),
              ),

              IconButton(
                icon: Icon(Icons.send, color: AppColors.green),
                onPressed: () =>
                    controller.sendMessage(controller.messageController.text),
              ),
            ],
          ),
        ),

        AppDimens.height4,
      ],
    );
  }
}

class ChatMessageWidget extends StatelessWidget {
  final String message;
  final File? image;
  final bool isSentByUser;

  const ChatMessageWidget({
    super.key,
    required this.message,
    this.image,
    this.isSentByUser = true,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isSentByUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        padding: AppDimens.p8,
        decoration: BoxDecoration(
          color: isSentByUser ? AppColors.green : AppColors.grey2,
          borderRadius: AppDimens.borderRadiusCircular10,
        ),
        child: Column(
          crossAxisAlignment: isSentByUser
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (message.isNotEmpty)
              Text(
                message,
                style: isSentByUser
                    ? AppTextStyle.white
                    : AppTextStyle.inter400,
              ),
            if (image != null)
              GestureDetector(
                onTap: () {
                  Get.to(
                    () => ImagePreview(image: image!),
                    transition: Transition.fade,
                  );
                },
                child: Image.file(
                  image!,
                  width: AppDimens.d150,
                  height: AppDimens.d150,
                  fit: BoxFit.cover,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ImagePreview extends StatelessWidget {
  final File image;

  const ImagePreview({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black.withOpacity(0.9),
      appBar: const CustomAppBar(leading: BackButtonAppBar()),
      body: Center(
        child: InteractiveViewer(
          boundaryMargin: AppDimens.p20,
          minScale: 0.1,
          maxScale: 5.0,
          child: Image.file(image, fit: BoxFit.cover),
        ),
      ),
    );
  }
}
