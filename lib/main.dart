import 'package:flutter/material.dart';
import 'package:life_boast_bd_admin/providers/admin_provider.dart';
import 'package:life_boast_bd_admin/providers/customize_secure_orders_provider.dart' show CustomizeSecureOrdersProvider;
import 'package:life_boast_bd_admin/providers/deposit_provider.dart';
import 'package:life_boast_bd_admin/providers/secure_order_provider.dart';
import 'package:life_boast_bd_admin/providers/uddokta_order_provider.dart';
import 'package:life_boast_bd_admin/providers/uddokta_provider.dart';
import 'package:life_boast_bd_admin/providers/user_provider.dart';
import 'package:life_boast_bd_admin/providers/withdraw_provider.dart';
import 'package:life_boast_bd_admin/utils/constant/app_config.dart';
import 'package:provider/provider.dart';
import 'package:life_boast_bd_admin/providers/login_provider.dart';
import 'package:life_boast_bd_admin/views/splash/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => UddoktaProvider()),
        ChangeNotifierProvider(create: (_) => SecureOrderProvider()),
        ChangeNotifierProvider(create: (_) => WithdrawProvider()),
        ChangeNotifierProvider(create: (_) => DepositProvider()),
        ChangeNotifierProvider(create: (_) => CustomizeSecureOrdersProvider()),
        ChangeNotifierProvider(create: (_) => UddoktaOrderProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: true,
        title: AppConfig.appName,
        theme: ThemeData(fontFamily: "hind"),
        home: const SplashScreen(),
      ),
    );
  }
}
