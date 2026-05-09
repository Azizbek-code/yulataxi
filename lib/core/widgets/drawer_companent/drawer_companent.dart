import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';
import 'package:yula/di/get_injection.dart';

class UserDrawer extends StatelessWidget {
  final SecureStorageService _secureStorage;

  const UserDrawer({
    super.key,
    required SecureStorageService secureStorage,
    required this.mounted,
  }) : _secureStorage = secureStorage;

  final bool mounted;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.white,
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const UserDrawerHeader(),
            CustomDrawerButton(
              text: context.l10n!.travelHistory,
              onTap: () => Get.toNamed(RoutePath.orderHistory),
            ),
            CustomDrawerButton(
              text: context.l10n!.paymentMethod,
              onTap: () {
                debugPrint("go to add card");
                Get.toNamed(RouteName.addCard);
              },
            ),
            CustomDrawerButton(
              text: context.l10n!.promocod,
              onTap: () => Get.toNamed(RoutePath.promocod),
              promocod: true,
              countPromocod: 2,
            ),
            CustomDrawerButton(
              text: context.l10n!.support,
              onTap: () => Get.toNamed(RoutePath.support),
            ),
            CustomDrawerButton(
              text: context.l10n!.editAccount,
              onTap: () => Get.toNamed(RoutePath.profile),
            ),
            CustomDrawerButton(
              text: "Yozishmalar test",
              onTap: () => Get.toNamed(RoutePath.chatList),
            ),
            if (Get.find<AuthController>().isDriver)
              CustomDrawerButton(
                text: "Haydovchi Paneli",
                onTap: () => Get.toNamed(RoutePath.driver),
              ),

            AppDimens.spacer,
            GestureDetector(
              onTap: () async {
                final authController = Get.find<AuthController>();
                await authController.logout(context: context);

                Get.delete<LocationController>();

                DependencyInjection.init();
                Get.offAllNamed(RoutePath.signInWithPhone);
              },
              child: Center(
                child: Text(
                  context.l10n!.logOut,
                  style: AppTextStyle.inter400Green,
                ),
              ),
            ),
            AppDimens.height56,
          ],
        ),
      ),
    );
  }
}

class CustomDrawerButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final bool? promocod;
  final int? countPromocod;
  const CustomDrawerButton({
    super.key,
    required this.text,
    required this.onTap,
    this.promocod,
    this.countPromocod,
  });

  @override
  Widget build(BuildContext context) {
    return promocod == null
        ? SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ButtonStyle(
                backgroundColor: const WidgetStatePropertyAll(AppColors.white),
                alignment: Alignment.centerLeft,
                elevation: const WidgetStatePropertyAll(0),
                shape: WidgetStatePropertyAll(AppShape.rectangle),
              ),
              onPressed: onTap,
              child: Text(
                textAlign: TextAlign.start,
                text,
                style: AppTextStyle.drawerTextStyle,
              ),
            ),
          )
        : ElevatedButton(
            style: ButtonStyle(
              backgroundColor: const WidgetStatePropertyAll(AppColors.white),
              alignment: Alignment.centerLeft,
              elevation: const WidgetStatePropertyAll(0),
              shape: WidgetStatePropertyAll(AppShape.rectangle),
            ),
            onPressed: onTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  textAlign: TextAlign.start,
                  text,
                  style: AppTextStyle.drawerTextStyle,
                ),
                SizedBox(
                  width: AppDimens.d30,
                  height: AppDimens.d30,
                  child: Card(
                    elevation: 5,
                    shape: AppShape.circle,
                    color: AppColors.white,
                    child: Center(child: Text("$countPromocod")),
                  ),
                ),
              ],
            ),
          );
  }
}

class UserDrawerHeader extends StatelessWidget {
  const UserDrawerHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final userController = Get.find<UserController>();

    return Obx(() {
      if (userController.isLoading.value) {
        return DrawerHeader(
          decoration: BoxDecoration(color: AppColors.green),
          child: const Center(
            child: CircularProgressIndicator(color: AppColors.white),
          ),
        );
      }

      final avatarUrl = userController.avatar.value;
      final name = userController.name.value;
      final email = userController.email.value;

      return DrawerHeader(
        decoration: BoxDecoration(color: AppColors.green),
        child: Padding(
          padding: AppDimens.oR55,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
                child: ClipOval(
                  child: avatarUrl.isNotEmpty
                      ? Image.network(
                          '${AppAndpoint.baseUrl}/$avatarUrl',
                          fit: BoxFit.cover,
                          width: 60,
                          height: 60,
                          errorBuilder: (context, error, stackTrace) {
                            return AppIcon.user;
                          },
                        )
                      : AppIcon.user,
                ),
              ),
              AppDimens.height20,

              Row(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isNotEmpty ? name : "",
                        style: AppTextStyle.heading2White,
                      ),
                      Text(
                        email.isNotEmpty ? email : "",
                        style: AppTextStyle.white14,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }
}
