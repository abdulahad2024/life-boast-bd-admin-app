import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:life_boast_bd_admin/data/services/local/storage_service.dart';
import 'package:life_boast_bd_admin/providers/customize_secure_orders_provider.dart';
import 'package:provider/provider.dart';
import '../../widgets/common/custom_search_bar.dart';

class CustomizeSecureOrdersScreen extends StatefulWidget {
  const CustomizeSecureOrdersScreen({super.key});

  @override
  State<CustomizeSecureOrdersScreen> createState() => _CustomizeSecureOrdersScreenState();
}

class _CustomizeSecureOrdersScreenState extends State<CustomizeSecureOrdersScreen> {
  String? token;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initData();
    });
  }

  Future<void> _initData() async {
    final savedToken = await StorageService.getToken();

    if (savedToken != null && mounted) {
      setState(() {
        token = savedToken;
      });
      await context.read<CustomizeSecureOrdersProvider>().fetchAllOrders(savedToken);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB), // প্রিমিয়াম ক্লিন ব্যাকগ্রাউন্ড
      appBar: AppBar(
        elevation: 0
        ,
        scrolledUnderElevation: 0,
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text(
          'কাস্টমাইজড সিকিউর অর্ডারস',
          style: TextStyle(fontWeight: FontWeight.bold),

        ),
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Consumer<CustomizeSecureOrdersProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 14, right: 14, top: 14, bottom: 8),
                child: CustomSearchBar(
                  hintText: "আইডি, নাম, ফোন বা জেলা দিয়ে সার্চ করুন...",
                  onChanged: (value) {
                    provider.searchOrders(value);
                  },
                ),
              ),

              Expanded(
                child: Builder(
                  builder: (context) {
                    if (provider.isLoading) {
                      return Center(child: CircularProgressIndicator(),);
                    }

                    // ২. এরর স্টেট
                    if (provider.errorMessage != null) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, size: 40, color: Colors.redAccent),
                            const SizedBox(height: 8),
                            Text(
                              provider.errorMessage!,
                              style: const TextStyle(color: Colors.redAccent, fontSize: 15),
                            ),
                          ],
                        ),
                      );
                    }

                    // ৩. ডাটা খালি থাকলে
                    if (provider.ordersList.isEmpty) {
                      return const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.assignment_late_outlined, size: 50, color: Colors.grey),
                            SizedBox(height: 10),
                            Text(
                              'কোনো অর্ডার খুঁজে পাওয়া যায়নি।',
                              style: TextStyle(color: Colors.grey, fontSize: 15),
                            ),
                          ],
                        ),
                      );
                    }

                    // ৪. ফিল্টারড ডেটা লিস্ট (লারাভেল স্কিমা ভিত্তিক)
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      physics: const BouncingScrollPhysics(),
                      itemCount: provider.ordersList.length,
                      itemBuilder: (context, index) {
                        final order = provider.ordersList[index];
                        final user = order['user'] ?? {};

                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.08),
                                blurRadius: 15,
                                offset: const Offset(0, 6),
                              )
                            ],
                          ),
                          child: Theme(
                            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                              leading: CircleAvatar(
                                backgroundColor: Colors.indigo.withOpacity(0.1),
                                child: const Icon(Icons.security, color: Colors.indigo),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      order['name'] ?? user['name'] ?? 'No Name', // অর্ডারের নাম না থাকলে ইউজারের নাম দেখাবে
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  'অর্ডার আইডি: #${order['id']}  •  ৳${order['payment_amount']}',
                                  style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w500),
                                ),
                              ),
                              children: [
                                const Divider(height: 10, thickness: 0.6),
                                const SizedBox(height: 8),

                                _buildSectionHeader('ইউজারের প্রোফাইল অ্যাকাউন্ট', Colors.blue.shade700, Icons.account_circle_outlined),
                                const SizedBox(height: 8),
                                _buildInfoCard([
                                  _buildInfoRow(context, Icons.badge_outlined, 'অ্যাকাউন্ট নাম', user['name'] ?? 'N/A'),
                                  _buildInfoRow(context, Icons.phone_iphone, 'অ্যাকাউন্ট ফোন', user['phone'] ?? 'N/A', isCopyable: true), // ক্লিক করলে কপি হবে
                                  _buildInfoRow(context, Icons.mail_outline, 'ইমেইল', user['email'] ?? 'N/A'),
                                  _buildInfoRow(context, Icons.account_balance_wallet_outlined, 'ইনকাম ব্যালেন্স', '৳${user['main_balance'] ?? '0.00'}'),
                                  _buildInfoRow(context, Icons.savings_outlined, 'ডিপোজিট ব্যালেন্স', '৳${user['deposit_balance'] ?? '0.00'}'),
                                  _buildInfoRow(context, Icons.card_giftcard_outlined, 'ইউজার রেফার কোড', user['refer_code'] ?? 'N/A', isCopyable: true), // ক্লিক করলে কপি হবে
                                ]),

                                const SizedBox(height: 16),

// কাস্টমাইজড সিকিউর অর্ডারের বিবরণ (customize_secure_orders টেবিল থেকে)
                                _buildSectionHeader('সিকিউর অর্ডার ও ডেলিভারি বিবরণ', Colors.indigo.shade700, Icons.local_shipping_outlined),
                                const SizedBox(height: 8),
                                _buildInfoCard([
                                  _buildInfoRow(context, Icons.phone_android, 'ডেলিভারি ফোন', order['phone'] ?? 'N/A', isCopyable: true), // ক্লিক করলে কপি হবে
                                  _buildInfoRow(context, Icons.map_outlined, 'জেলা ও উপজেলা', '${order['upazila'] ?? 'N/A'}, ${order['district'] ?? 'N/A'}'),
                                  _buildInfoRow(context, Icons.home_outlined, 'সম্পূর্ণ ঠিকানা', order['full_address'] ?? 'N/A', isMultiLine: true),
                                  _buildInfoRow(context, Icons.shopping_basket_outlined, 'প্রয়োজনীয় মালামাল', order['required_items'] ?? 'N/A', isMultiLine: true),
                                  _buildInfoRow(context, Icons.description_outlined, 'বিশেষ নির্দেশনাবলী', order['additional_instructions'] ?? 'নেই', isMultiLine: true),
                                  _buildInfoRow(context, Icons.payments_outlined, 'পেমেন্ট অ্যামাউন্ট', '৳${order['payment_amount'] ?? '0.00'}', valueColor: Colors.indigo),
                                  _buildInfoRow(context, Icons.receipt_long_outlined, 'সার্ভিস চার্জ', '৳${order['service_charge'] ?? '10.00'}'),
                                ]),

                                const SizedBox(height: 12),

                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(fontWeight: FontWeight.bold, color: color, fontSize: 13, letterSpacing: 0.3),
        ),
      ],
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }


  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value, {Color? valueColor, bool isMultiLine = false, bool isCopyable = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: isMultiLine ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: Colors.grey[500]),
          const SizedBox(width: 8),
          Text('$label: ', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          Expanded(
            child: InkWell(
              onTap: isCopyable && value != 'N/A'
                  ? () async {
                // ক্লিপবোর্ডে ডাটা কপি করার মেইন লজিক
                await Clipboard.setData(ClipboardData(text: value));

                // কপি হওয়ার পর স্ক্রিনের নিচে একটি প্রিমিয়াম স্নাকবার দেখাবে
                if (context.mounted) {
                  ScaffoldMessenger.of(context).clearSnackBars(); // আগের স্নাকবার থাকলে তা রিমুভ করবে
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$label কপি হয়েছে!'),
                      backgroundColor: Colors.green.shade700,
                      duration: const Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  );
                }
              }
                  : null, // কপি করার যোগ্য না হলে ক্লিক কাজ করবে না
              splashColor: Colors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: valueColor ?? Colors.black87,
                          fontSize: 13
                      ),
                      maxLines: isMultiLine ? 5 : 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // যদি কপি করার অপশন অন থাকে, তবে পাশে একটি ছোট কপি আইকন দেখাবে
                  if (isCopyable && value != 'N/A') ...[
                    const SizedBox(width: 6),
                    Icon(Icons.copy_rounded, size: 13, color: Colors.indigo.shade400),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildShimmerLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 3,
      itemBuilder: (context, index) => Container(
        height: 110,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Opacity(
          opacity: 0.25,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(radius: 20, backgroundColor: Colors.grey),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(height: 15, width: 140, color: Colors.grey[400]),
                      const SizedBox(height: 8),
                      Container(height: 12, width: 200, color: Colors.grey[300]),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}