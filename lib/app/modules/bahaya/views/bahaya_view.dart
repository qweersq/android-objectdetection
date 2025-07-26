import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utils/size.configs.dart';
import '../../emergency/views/emergency_view.dart';
import '../controllers/bahaya_controller.dart';
import 'package:objectdetection_apps/app/modules/home/controllers/home_controller.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

class BahayaView extends GetView<BahayaController> {
  BahayaView({super.key});
  final BahayaController bahayaController = Get.find<BahayaController>();

  void showEmergencyDialog(BuildContext context) {
    SizeConfig().init(context);
    double sizeH = SizeConfig.screenHeight!;
    double sizeW = SizeConfig.screenWidth!;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Permintaan Bantuan", style: textLargeBlackBold),
                SizedBox(height: sizeH * 0.01),
                Text("Telah Dikirim", style: textLargeBlack400),
                SizedBox(height: sizeH * 0.025),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).pop();
                  },
                  child: Container(
                    width: sizeW,
                    decoration: BoxDecoration(
                      color: BgWhite,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: DarkBlack, width: 2),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        "Tutup",
                        textAlign: TextAlign.center,
                        style: textLargeBlack700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void showHeningkanDialog(BuildContext context) async {
    SizeConfig().init(context);
    double sizeH = SizeConfig.screenHeight!;
    double sizeW = SizeConfig.screenWidth!;
    final TextEditingController descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: StatefulBuilder(
            builder: (context, setState) {
              return Obx(
                () => AlertDialog(
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header
                        Text("Keterangan", style: textLargeBlack700),
                        SizedBox(height: sizeH * 0.025),

                        // Textfield Keterangan
                        TextField(
                          controller: descriptionController,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 15,
                            ),
                            hintText: 'Masukkan keterangan...',
                          ),
                        ),
                        SizedBox(height: sizeH * 0.025),

                        // Upload Gambar
                        GestureDetector(
                          onTap: () async {
                            await bahayaController.pickImage();
                            setState(() {}); // refresh tampilan preview
                          },
                          child: Container(
                            width: sizeW,
                            height: sizeH * 0.25,
                            decoration: BoxDecoration(
                              color: BrightGray,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: SilverFoil, width: 1),
                            ),
                            child: bahayaController.selectedImage != null
                                ? Image.file(
                                    bahayaController.selectedImage!,
                                    fit: BoxFit.cover,
                                  )
                                : Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 75,
                                    ),
                                    child: Image.asset(
                                      'assets/images/BahayaHeningkanPhoto.png',
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                          ),
                        ),
                        SizedBox(height: sizeH * 0.025),

                        // Button Submit
                        GestureDetector(
                          onTap: () async {
                            // Simpan deskripsi ke controller
                            bahayaController.description =
                                descriptionController.text;

                            // Submit data
                            await bahayaController.submitHistory();
                          },
                          child: Container(
                            width: sizeW,
                            decoration: BoxDecoration(
                              color: CaribbeanGreen,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: bahayaController.isLoading.value
                                  ? const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(
                                      "Submit",
                                      textAlign: TextAlign.center,
                                      style: textLargeWhite700,
                                    ),
                            ),
                          ),
                        ),
                        SizedBox(height: sizeH * 0.025),

                        // Button Cancel
                        GestureDetector(
                          onTap: () {
                            bahayaController.handleHeningkan();
                            Navigator.of(context).pop();
                          },
                          child: Container(
                            width: sizeW,
                            decoration: BoxDecoration(
                              color: BgWhite,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: DarkBlack, width: 2),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                "Cancel",
                                textAlign: TextAlign.center,
                                style: textLargeBlack700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    double sizeH = SizeConfig.screenHeight!;
    double sizeW = SizeConfig.screenWidth!;
    final homeController = Get.find<HomeController>();

    return Scaffold(
      body: Stack(
        children: [
          // Flutter Map - Open Street Map
          FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(-7.939919, 112.681268),
              initialZoom: 17.0,
              minZoom: 16.4,
              maxZoom: 18.4,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                subdomains: ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.katsikat.app',
              ),
            ],
          ),

          // Button atau Tombol "Bahaya"
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EmergencyView()),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 25),
              child: Container(
                width: sizeW,
                decoration: BoxDecoration(
                  color: MediumVermilion,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(
                      color: SilverFoil,
                      spreadRadius: 2,
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/BahayaWarning.png',
                        height: sizeH * 0.03,
                      ),
                      SizedBox(width: sizeW * 0.025),
                      Text(
                        "Bahaya",
                        textAlign: TextAlign.center,
                        style: textExtraLargeWhite700,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Navigasi Bawah
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: sizeH * 0.45,
              width: sizeW,
              decoration: const BoxDecoration(
                color: BgWhite,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(25),
                  topRight: Radius.circular(25),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Text "Ada Yang Mendekat"
                  Text("Ada Yang Mendekat", style: textExtraLargeBlackBold),
                  SizedBox(height: sizeH * 0.025),

                  // Sensor, Emergency, dan Heningkan
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Column(
                      children: [
                        // Sensor
                        SingleChildScrollView(
                          child: SizedBox(
                            height: sizeH * 0.15,
                            child: Obx(() {
                              return ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                scrollDirection: Axis.vertical,
                                shrinkWrap: true,
                                itemCount: homeController
                                    .sensorDetectedList
                                    .length, // Menggunakan sensorDetectedList dari homeController
                                itemBuilder: (context, index) {
                                  final sensorData = homeController
                                      .sensorDetectedList[index]; // Ambil data dari sensorDetectedList
                                  return Container(
                                    width: sizeW,
                                    decoration: BoxDecoration(
                                      color: BrightGray,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                sensorData
                                                    .code, // Menampilkan nama sensor
                                                textAlign: TextAlign.start,
                                                style: textLargeBlack700,
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                DateFormat(
                                                  'dd/MM/yyyy HH:mm',
                                                ).format(
                                                  sensorData.updatedAt,
                                                ), // Format waktu deteksi
                                                textAlign: TextAlign.end,
                                                style: textLargeBlack700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                separatorBuilder:
                                    (BuildContext context, int index) =>
                                        const SizedBox(height: 10),
                              );
                            }),
                          ),
                        ),
                        SizedBox(height: sizeH * 0.025),

                        // Button atau Tombol "Emergency"
                        GestureDetector(
                          onTap: () {
                            showEmergencyDialog(context);
                          },
                          child: Container(
                            width: sizeW,
                            decoration: BoxDecoration(
                              color: MediumVermilion,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                "Emergency",
                                textAlign: TextAlign.center,
                                style: textLargeWhite700,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: sizeH * 0.025),

                        // Button atau Tombol "Heningkan"
                        GestureDetector(
                          onTap: () {
                            showHeningkanDialog(context);
                          },
                          child: Container(
                            width: sizeW,
                            decoration: BoxDecoration(
                              color: BgWhite,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: DarkBlack, width: 2),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                "Heningkan",
                                textAlign: TextAlign.center,
                                style: textLargeBlack700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
