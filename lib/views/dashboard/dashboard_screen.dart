import 'package:flutter/material.dart';
import 'package:life_boast_bd_admin/providers/admin_provider.dart';
import 'package:life_boast_bd_admin/providers/customize_secure_orders_provider.dart';
import 'package:life_boast_bd_admin/providers/deposit_provider.dart';
import 'package:life_boast_bd_admin/providers/secure_order_provider.dart';
import 'package:life_boast_bd_admin/providers/uddokta_order_provider.dart';
import 'package:life_boast_bd_admin/providers/withdraw_provider.dart';
import 'package:life_boast_bd_admin/utils/constant/app_config.dart';
import 'package:life_boast_bd_admin/views/customize_secure_orders/customize_secure_orders_screen.dart';
import 'package:life_boast_bd_admin/views/dashboard/widgets/build_state_card.dart';
import 'package:life_boast_bd_admin/views/deposit_request/deposit_request_screen.dart';
import 'package:life_boast_bd_admin/views/login/login_screen.dart';
import 'package:life_boast_bd_admin/views/secure_orders/secure_orders_screen.dart';
import 'package:life_boast_bd_admin/views/total_admin/total_admin_screen.dart';
import 'package:life_boast_bd_admin/views/total_user/total_user_screen.dart';
import 'package:life_boast_bd_admin/views/uddokta_order/uddokta_order.dart';
import 'package:life_boast_bd_admin/views/uddokta_zone/uddokta_zone_screen.dart';
import 'package:life_boast_bd_admin/views/withdraw_request/withdraw_request_screen.dart';
import 'package:provider/provider.dart';
import '../../data/services/local/storage_service.dart';
import '../../providers/uddokta_provider.dart';
import '../../providers/user_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _refreshData(BuildContext context) async {
    String? token = await StorageService.getToken();

    await Future.wait([
      context.read<AdminProvider>().getAllAdmins(context),
      context.read<UserProvider>().getAllUsers(token!),
      context.read<SecureOrderProvider>().getAllOrders(token),
      context.read<WithdrawProvider>().getAllWithdraws(),
      context.read<DepositProvider>().getAllDeposits(),
      context.read<UddoktaProvider>().getAllApplications(token),
      context.read<CustomizeSecureOrdersProvider>().fetchAllOrders(token),
      context.read<UddoktaOrderProvider>().fetchAllOrders(token),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final adminProv = context.watch<AdminProvider>();
    final userProv = context.watch<UserProvider>();
    final secureProv = context.watch<SecureOrderProvider>();
    final withProv = context.watch<WithdrawProvider>();
    final depProv = context.watch<DepositProvider>();
    final uddoktaProv = context.watch<UddoktaProvider>();
    final customizeOrder = context.watch<CustomizeSecureOrdersProvider>();
    final uddoktaOrder = context.watch<UddoktaOrderProvider>();
    bool isLoading =
        adminProv.isLoading || userProv.isLoading || depProv.isLoading;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final shouldPop = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("আপনি কি নিশ্চিত?"),
            content: const Text("আপনি কি অ্যাপ থেকে বের হয়ে যেতে চান?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("না"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("হ্যাঁ"),
              ),
            ],
          ),
        );

        if (shouldPop == true && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FD),
        appBar: AppBar(
          scrolledUnderElevation: 0,
          elevation: 0,
          title: const Text(
            "অ্যাডমিন প্যানেল",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          backgroundColor: Colors.white,

          actions: [
            IconButton(
              onPressed: () async {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("লগআউট"),
                    content: const Text("আপনি কি নিশ্চিতভাবে লগআউট করতে চান?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("না"),
                      ),
                      TextButton(
                        onPressed: () async {
                          await StorageService.removeToken();

                          if (context.mounted) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => LoginScreen()),
                            );
                          }
                        },
                        child: const Text(
                          "হ্যাঁ",
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
              },
              icon: Icon(Icons.logout, color: AppConfig.primaryColor, size: 28),
            ),
            const SizedBox(width: 10),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () => _refreshData(context),
          color: AppConfig.primaryColor,
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "একনজরে বর্তমান অবস্থা",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () => _refreshData(context),
                            icon: const Icon(
                              Icons.refresh,
                              color: AppConfig.primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.2,
                        children: [
                          BuildStateCard(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const DepositRequestScreen(),
                              ),
                            ),
                            title: "ডিপোজিট রিকোয়েস্ট",
                            value: depProv.deposits.length.toString(),
                            icon: Icons.monetization_on,
                            color: Colors.blue,
                          ),
                          BuildStateCard(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const WithdrawRequestScreen(),
                              ),
                            ),
                            title: "উইথড্র রিকোয়েস্ট",
                            value: withProv.withdraws.length.toString(),
                            icon: Icons.wallet,
                            color: Colors.red,
                          ),
                          BuildStateCard(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SecureOrdersScreen(),
                              ),
                            ),
                            title: "সুরক্ষিত অর্ডার",
                            value: secureProv.orders.length.toString(),
                            icon: Icons.shopping_cart,
                            color: Colors.green,
                          ),

                          BuildStateCard(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const CustomizeSecureOrdersScreen(),
                              ),
                            ),
                            title: "কাস্টমাইজ অর্ডার",
                            value: customizeOrder.ordersList.length.toString(),
                            icon: Icons.shopping_cart,
                            color: Colors.green,
                          ),

                          BuildStateCard(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const UddoktaZoneScreen(),
                              ),
                            ),
                            title: "উদ্যোক্তা জোন",
                            value: uddoktaProv.applications.length.toString(),
                            icon: Icons.business_center,
                            // আইকন পরিবর্তন করা হয়েছে
                            color: Colors.deepPurple,
                          ),

                          BuildStateCard(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const UddoktaOrder(),
                              ),
                            ),
                            title: "উদ্যোক্তা অর্ডার",
                            value: uddoktaOrder.allOrders.length.toString(),
                            icon: Icons.shopping_bag_outlined,
                            // আইকন পরিবর্তন করা হয়েছে
                            color: Colors.red,
                          ),

                          BuildStateCard(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const TotalUserScreen(),
                              ),
                            ),
                            title: "মোট ইউজার",
                            value: userProv.users.length.toString(),
                            icon: Icons.people,
                            color: Colors.deepOrange,
                          ),
                          BuildStateCard(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const TotalAdminScreen(),
                              ),
                            ),
                            title: "মোট অ্যাডমিন",
                            value: adminProv.admins.length.toString(),
                            icon: Icons.admin_panel_settings,
                            color: Colors.pink,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
