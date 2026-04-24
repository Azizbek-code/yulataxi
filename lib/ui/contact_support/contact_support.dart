import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:get/get.dart';
import 'package:yula/core/widgets/chat/chat_companent.dart';
import 'package:yula/infrastructure/controller/chat/chat_controller.dart';

class ContactSupport extends StatefulWidget {
  const ContactSupport({super.key});

  @override
  State<ContactSupport> createState() => _ContactSupportState();
}

class _ContactSupportState extends State<ContactSupport> {
  final ChatController chatController = Get.put(
    ChatController(
      chatService: ChatService(dio: Dio(), storage: SecureStorageService()),
      localeController: LocaleController(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.greey4,
      appBar: CustomAppBar(
        color: AppColors.white,
        leading: BackButtonAppBar(),
        title: Text(context.l10n!.support, style: AppTextStyle.forAppBar),
      ),
      body: Column(
        children: [
          Expanded(
            child: Obx(
              () => ListView.builder(
                padding: AppDimens.p8,
                itemCount: 2,
                itemBuilder: (context, index) {
                  final messageIndex = index ~/ 2;
                  if (index.isEven) {
                    return ChatMessageWidget(message: '', isSentByUser: true);
                  } else if (chatController.totalPages > messageIndex) {
                    return const ChatMessageWidget(
                      image: null,
                      isSentByUser: !true,
                      message: 'taxi',
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
          ChatInputWidget(),
        ],
      ),
    );
  }
}
