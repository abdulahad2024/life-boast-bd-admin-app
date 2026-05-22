import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:life_boast_bd_admin/providers/uddokta_order_provider.dart';
import 'package:provider/provider.dart';
import '../../data/services/local/storage_service.dart' show StorageService;
import '../../widgets/common/custom_search_bar.dart';

class UddoktaOrder extends StatefulWidget {
  const UddoktaOrder({super.key});

  @override
  State<UddoktaOrder> createState() => _UddoktaOrderState();
}

class _UddoktaOrderState extends State<UddoktaOrder> {
  @override
  void initState() {
    super.initState();
    _loadAdminOrders();
  }

  Future<void> _loadAdminOrders() async {
    try {
      final String? savedToken = await StorageService.getToken();

      if (savedToken != null && mounted) {
        Provider.of<UddoktaOrderProvider>(context, listen: false)
            .fetchAllOrders(savedToken);
      } else {
        debugPrint("অ্যাডমিন টোকেন খুঁজে পাওয়া যায়নি!");
      }
    } catch (e) {
      debugPrint("টোকেন লোড করতে ত্রুটি: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        scrolledUnderElevation: 0,
        title: const Text(
          "উদ্যোক্তা অর্ডার লিস্ট",
          style: TextStyle( fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Column(
        children: [
          // সার্চ বার সেকশন
          Padding(
            padding: const EdgeInsets.only(left: 14, right: 14, top: 14, bottom: 8),
            child: CustomSearchBar(
              hintText: "আইডি, নাম, ফোন বা জেলা দিয়ে সার্চ করুন...",
              onChanged: (value) {
                Provider.of<UddoktaOrderProvider>(context, listen: false).searchOrders(value);
              },
            ),
          ),

          // ডাটা শো করার লিস্ট সেকশন
          Expanded(
            child: Consumer<UddoktaOrderProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.filteredOrders.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.assignment_late_outlined, size: 50, color: Colors.grey),
                        SizedBox(height: 10),
                        Text(
                          "কোনো অর্ডার খুঁজে পাওয়া যায়নি!",
                          style: TextStyle(color: Colors.grey, fontSize: 15),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  physics: const BouncingScrollPhysics(),
                  itemCount: provider.filteredOrders.length,
                  itemBuilder: (context, index) {
                    final order = provider.filteredOrders[index];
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
                            backgroundColor: Colors.deepPurple.withOpacity(0.1),
                            child: const Icon(Icons.shopping_bag_outlined, color: Colors.deepPurple),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  order['name'] ?? 'No Name',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              'আইডি: #${order['id']}  •  ৳${order['amount']}',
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

// ২. অর্ডারের বিবরণ সেকশন (uddokta_orders টেবিল থেকে)
                            _buildSectionHeader('অর্ডার ও ডেলিভারি বিবরণ', Colors.indigo.shade700, Icons.local_shipping_outlined),
                            const SizedBox(height: 8),
                            _buildInfoCard([
                              _buildInfoRow(context, Icons.phone_android, 'ডেলিভারি ফোন', order['phone'] ?? 'N/A', isCopyable: true), // ক্লিক করলে কপি হবে
                              _buildInfoRow(context, Icons.map_outlined, 'জেলা ও উপজেলা', '${order['upazila'] ?? 'N/A'}, ${order['district'] ?? 'N/A'}'),
                              _buildInfoRow(context, Icons.home_outlined, 'সম্পূর্ণ ঠিকানা', order['address'] ?? 'N/A'),
                              _buildInfoRow(context, Icons.shopping_basket_outlined, 'প্রয়োজনীয় মালামাল', order['requirements'] ?? 'N/A', isMultiLine: true),
                              _buildInfoRow(context, Icons.description_outlined, 'विशेष নির্দেশনাবলী', order['instruction'] ?? 'নেই', isMultiLine: true),
                              _buildInfoRow(context, Icons.payments_outlined, 'কাস্টম অ্যামাউন্ট', '৳${order['amount'] ?? '0.00'}', valueColor: Colors.deepPurple),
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
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }


  Widget _buildInfoRow(
      BuildContext context, // স্নাকবার দেখানোর জন্য context প্যারামিটার যুক্ত করা হয়েছে
      IconData icon,
      String label,
      String value, {
        Color? valueColor,
        bool isMultiLine = false,
        bool isCopyable = false, // কপি অপশন অন/অফ করার জন্য নতুন প্যারামিটার
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: isMultiLine ? CrossAxisAlignment.start : CustomCardAlignment(isMultiLine),
        children: [
          Icon(icon, size: 15, color: Colors.grey[500]),
          const SizedBox(width: 8),
          Text('$label: ', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          Expanded(
            child: InkWell(
              // যদি কপি করা এনাবল থাকে এবং ভ্যালু N/A না হয়, তবেই ক্লিক কাজ করবে
              onTap: isCopyable && value != 'N/A'
                  ? () async {
                await Clipboard.setData(ClipboardData(text: value));

                if (context.mounted) {
                  // আগের কোনো স্নাকবার ঝুলে থাকলে তা দ্রুত রিমুভ করবে
                  ScaffoldMessenger.of(context).clearSnackBars();

                  // নিচে একটি মডার্ন ফ্লোটিং নোটিফিকেশন দেখাবে
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$label সফলভাবে কপি হয়েছে!'),
                      backgroundColor: Colors.indigo.shade600,
                      duration: const Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }
              }
                  : null,
              splashColor: Colors.grey.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: isMultiLine ? CrossAxisAlignment.start : CrossAxisAlignment.center,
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
                  // কপি অপশন ট্রু থাকলে টেক্সটের ডানপাশে একটি ছোট মডার্ন কপি আইকন শো করবে
                  if (isCopyable && value != 'N/A') ...[
                    const SizedBox(width: 6),
                    Icon(
                        Icons.copy_all_rounded,
                        size: 13,
                        color: Colors.indigo.shade400
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

// crossAxisAlignment ঠিক রাখার জন্য একটি হেল্পার কন্ডিশন
  CrossAxisAlignment CustomCardAlignment(bool isMultiLine) {
    return isMultiLine ? CrossAxisAlignment.start : CrossAxisAlignment.center;
  }



  String _getUddoktaVerifyText(String? verifyStatus) {
    switch (verifyStatus) {
      case 'none': return 'আবেদন করা হয়নি';
      case 'pending': return 'আবেদন পেন্ডিং';
      case 'verified': return 'ভেরিফাইড উদ্যোক্তা';
      case 'rejected': return 'আবেদন প্রত্যাখ্যাত';
      default: return 'কোনোটিই নয়';
    }
  }
}