import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:life_boast_bd_admin/providers/login_provider.dart';
import 'package:life_boast_bd_admin/utils/constant/app_config.dart';
import 'package:life_boast_bd_admin/widgets/common/custom_button.dart';
import 'package:life_boast_bd_admin/widgets/common/custom_text_field.dart';
import 'package:life_boast_bd_admin/views/dashboard/dashboard_screen.dart';

class LoginScreen extends StatelessWidget {
   LoginScreen({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {

    final authProvider = Provider.of<LoginProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 100, width: 100,
                decoration: BoxDecoration(
                  color: AppConfig.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_person_rounded, size: 50, color: AppConfig.primaryColor),
              ),
              const SizedBox(height: 30),
              const Text("স্বাগতম অ্যাডমিন!", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text("আপনার একাউন্টে লগইন করুন", style: TextStyle(color: Colors.grey.shade600)),
              const SizedBox(height: 40),

              Form(
                key: _formKey,
                child: Column(
                  children: [
                    CustomTextField(
                      controller: authProvider.emailController,
                      hintText: "ইমেইল অ্যাড্রেস",
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) => value!.isEmpty ? 'ইমেইল লিখুন' : null,
                    ),
                    const SizedBox(height: 20),
                    CustomTextField(
                      controller: authProvider.passwordController,
                      hintText: "পাসওয়ার্ড",
                      prefixIcon: Icons.lock_outline,
                      isPassword: true,
                      obscureText: authProvider.isObscure,
                      onSuffixTap: () => authProvider.toggleObscure(),
                      validator: (value) => value!.isEmpty ? 'পাসওয়ার্ড দিন' : null,
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},
                        child: const Text("পাসওয়ার্ড ভুলে গেছেন?", style: TextStyle(color: AppConfig.primaryColor)),
                      ),
                    ),
                    const SizedBox(height: 30),
                    CustomButton(
                      text: "লগইন করুন",
                      isLoading: authProvider.isLoading,
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          bool success = await authProvider.loginAdmin(context);
                          if (success) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const DashboardScreen()),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}