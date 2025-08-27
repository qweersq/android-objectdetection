import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:objectdetection_apps/core/theme/colors.dart';
import 'package:objectdetection_apps/core/theme/text_theme.dart';
import '../../../../core/utils/size.configs.dart';
import '../controllers/login_controller.dart';
import 'package:objectdetection_apps/app/modules/home/controllers/home_controller.dart';

class LoginView extends GetView<LoginController> {
  LoginView({Key? key}) : super(key: key);

  @override
  final LoginController controller = Get.put(LoginController());
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController ipController = TextEditingController();
  final HomeController homeController = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    double sizeH = SizeConfig.screenHeight!;
    double sizeW = SizeConfig.screenWidth!;

    return Scaffold(
      backgroundColor: BgWhite,
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 30,
                ),
                margin: const EdgeInsets.only(left: 45, right: 45),
                decoration: BoxDecoration(
                  color: BgWhite,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: SilverFoil,
                      spreadRadius: 2,
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/SplashLogo.png',
                          height: sizeH * 0.06,
                        ),
                        SizedBox(width: 10),
                        Text("Object Detection", style: textLargeBlack700),
                      ],
                    ),
                    SizedBox(height: 20),
                    // Textfield untuk Email
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: "Email",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Textfield untuk Password
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: "Password",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Textfield untuk IP Server
                    TextField(
                      controller: ipController,
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(
                        hintText: "IP Server (opsional)",
                        labelText: "Contoh: 192.168.1.100",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    // Button Login
                    Obx(() {
                      return controller.isLoading.value
                          ? CircularProgressIndicator()
                          : SizedBox(
                              width: sizeW,
                              child: ElevatedButton(
                                onPressed: () {
                                  controller.loginUser(
                                    emailController.text,
                                    passwordController.text,
                                    serverIp: ipController.text.trim(),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  backgroundColor: CaribbeanGreen,
                                ),
                                child: Text("Login", style: textLargeWhite700),
                              ),
                            );
                    }),
                  ],
                ),
              ),
            ),
          ),
          // Pesan Error
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Obx(
              () => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 45),
                child: Text(
                  controller.errorMessage.value,
                  style: textErrorMessageBold,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
