import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:saees_cards/helpers/consts.dart';
import 'package:saees_cards/helpers/functions_helper.dart';
import 'package:saees_cards/providers/auth_provider.dart';
import 'package:saees_cards/screens/handling_screens/qr_scanner.dart';
import 'package:saees_cards/screens/main_screens/tabs_content/invoices_content.dart';
import 'package:saees_cards/screens/main_screens/tabs_content/wallet_content.dart';
import 'package:saees_cards/services/api.dart';
import 'package:saees_cards/widgets/dialogs/custom_drawer.dart';

class TabsScreen extends StatefulWidget {
  const TabsScreen({super.key});

  @override
  State<TabsScreen> createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen> {
  int currentIndex = 0;
  final ImagePicker picker = ImagePicker();

  Future<void> handleImageAction(ImageSource source) async {
    final XFile? pickedFile = await picker.pickImage(source: source);
    if (!mounted) return;

    if (pickedFile != null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      File file = File(pickedFile.path);
      final response = await Api.upload(file, '/vendor/uploader');

      if (!mounted) return;
      Navigator.pop(context);

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("تم الرفع بنجاح")));
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("فشل الرفع")));
      }
    }
  }

  void showActionMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "اختر إجراءً",
                style: labelMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.qr_code_scanner, color: primaryColor),
                title: const Text("مسح QR Code"),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const QRViewExample(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: primaryColor),
                title: const Text("التقاط صورة بالكاميرا"),
                onTap: () {
                  Navigator.pop(context);
                  handleImageAction(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: primaryColor),
                title: const Text("اختيار من المعرض"),
                onTap: () {
                  Navigator.pop(context);
                  handleImageAction(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authConsumer, _) {
        return Scaffold(
          drawer: CustomDrawer(),
          appBar: AppBar(
            centerTitle: true,
            title: Image.asset(
              "assets/logoOnly.png",
              width: getSize(context).width * 0.2,
            ),
          ),
          body: AnimatedSwitcher(
            duration: 300.ms,
            child: currentIndex == 0 ? WalletContent() : InvoicesContent(),
          ),
          bottomNavigationBar: BottomNavigationBar(
            selectedItemColor: primaryColor,
            unselectedItemColor: Colors.grey,
            selectedLabelStyle: labelSmall.copyWith(color: primaryColor),
            unselectedLabelStyle: labelSmall.copyWith(color: primaryColor),

            currentIndex: currentIndex,

            onTap: (value) {
              setState(() {
                currentIndex = value;
              });
            },
            items: [
              BottomNavigationBarItem(
                label: "Wallet",
                icon: Icon(Icons.wallet),
              ),
              BottomNavigationBarItem(
                label: "Invoices",
                icon: Icon(Icons.receipt),
              ),
            ],
          ),
          // did QR Functionality
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          floatingActionButton: FloatingActionButton(
            backgroundColor: primaryColor,
            child: Icon(Icons.add, color: whiteColor),
            onPressed: () {
              showActionMenu(context);
            },
          ),
        );
      },
    );
  }
}
