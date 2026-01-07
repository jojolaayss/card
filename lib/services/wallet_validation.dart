import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:saees_cards/screens/main_screens/tabs_screen.dart';
import 'api.dart';

class WalletValidation extends StatefulWidget {
  final String? initialUuid;
  const WalletValidation({super.key, this.initialUuid});

  @override
  State<WalletValidation> createState() => _WalletValidationState();
}

class _WalletValidationState extends State<WalletValidation> {
  final double requiredAmount = 200000000000.0;

  @override
  void initState() {
    super.initState();
    if (widget.initialUuid != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          startValidation(widget.initialUuid!);
        }
      });
    }
  }

  Future<void> startValidation(String uuid) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final response = await Api().post('/vendor/wallets/validate', {
        "uuid": uuid,
        "amount": requiredAmount,
      });

      if (!mounted) return;
      Navigator.of(context).pop();

      if (response.statusCode == 200) {
        final vData = jsonDecode(response.body);

        double cardBalance =
            double.tryParse(vData['data']['balance'].toString()) ?? 0.0;

        bool canTransaction = vData['data']['can_transaction'] == true;

        if (canTransaction && cardBalance >= requiredAmount) {
          resultDialog(
            true,
            "عملية مقبولة",
            "رصيد البطاقة ($cardBalance) يغطي المبلغ المطلوب ($requiredAmount).\nيمكنك إتمام العملية.",
          );
        }
      } else {
        if (response.statusCode == 422) {
          resultDialog(
            false,
            "  الرصيد غير كافي ",
            "لا يمكنك شراء رصيدك غير كافي ",
          );
        }
      }
    } catch (e) {
      if (mounted) {
        if (Navigator.canPop(context)) Navigator.pop(context);
        resultDialog(false, "خطأ تقني", "حدث خطأ أثناء معالجة البيانات: $e");
      }
    }
  }

  void resultDialog(bool success, String title, String msg) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(
          title,
          style: TextStyle(
            color: success ? Colors.green : Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const TabsScreen()),
                (route) => false,
              );
            },
            child: const Text("موافق"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("تحقق من رصيد البطاقة")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.qr_code_scanner, size: 80, color: Colors.blueGrey),
            const SizedBox(height: 20),

            const SizedBox(height: 10),
            const Text("جاري فحص صلاحية البطاقة ورصيدها..."),
          ],
        ),
      ),
    );
  }
}
