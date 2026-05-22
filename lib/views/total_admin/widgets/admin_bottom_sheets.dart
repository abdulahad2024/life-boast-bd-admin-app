import 'package:flutter/material.dart';
import 'package:life_boast_bd_admin/widgets/common/custom_text_field.dart';
import 'package:provider/provider.dart';

import '../../../providers/admin_provider.dart';
import '../../../widgets/common/custom_button.dart';

class AdminBottomSheets extends StatelessWidget {
  const AdminBottomSheets({
    super.key,
    required this.nameCtrl,
    required this.emailCtrl,
    required this.passCtrl,
  });

  final TextEditingController nameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController passCtrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            Container(
              width: 60,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(20),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "নতুন অ্যাডমিন যোগ করুন",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 25),

            CustomTextField(
              controller: nameCtrl,
              hintText: "নাম লিখুন",
              prefixIcon: Icons.person,
            ),

            const SizedBox(height: 16),

            CustomTextField(
              controller: emailCtrl,
              hintText: "ইমেইল লিখুন",
              prefixIcon: Icons.email,
            ),

            const SizedBox(height: 16),

            CustomTextField(
              controller: passCtrl,
              hintText: "পাসওয়ার্ড লিখুন",
              prefixIcon: Icons.lock,
            ),

            const SizedBox(height: 25),

            Consumer<AdminProvider>(
              builder: (_, prov, _) {
                return CustomButton(
                  text: prov.isCreating
                      ? "অপেক্ষা করুন..."
                      : "যোগ করুন",
                  onPressed: () async {

                    final name = nameCtrl.text.trim();
                    final email = emailCtrl.text.trim();
                    final pass = passCtrl.text.trim();

                    await prov.createAdmin(
                      context,
                      name,
                      email,
                      pass,
                    );
                  },
                );
              },
            ),




            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}