import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:life_boast_bd_admin/data/services/local/storage_service.dart';
import 'package:life_boast_bd_admin/views/secure_orders/widgets/build_info_row.dart';
import 'package:life_boast_bd_admin/widgets/common/custom_search_bar.dart';
import 'package:provider/provider.dart';
import '../../providers/secure_order_provider.dart';
import '../../utils/api_url/api_url.dart';

class SecureOrdersScreen extends StatefulWidget {
  const SecureOrdersScreen({super.key});

  @override
  State<SecureOrdersScreen> createState() => _SecureOrdersScreenState();
}

class _SecureOrdersScreenState extends State<SecureOrdersScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    String? token = await StorageService.getToken();
    if (!mounted) return;
    if (token != null) {
      await context.read<SecureOrderProvider>().getAllOrders(token);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SecureOrderProvider>();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          "সিকিউর অর্ডারসমূহ",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),


      body: Column(
        children: [

          // ================= SEARCH BAR =================
          Padding(
            padding: const EdgeInsets.only(left: 14,right: 14,top: 14),
            child: CustomSearchBar(
              hintText: "সার্চ করুন...",
              onChanged: (value) {
                provider.searchOrders(value);
              },
            ),
          ),

          // ================= LIST =================
          Expanded(
            child: RefreshIndicator(
              color: Colors.indigo,
              onRefresh: _loadData,
              child: _buildBody(provider),
            ),
          ),
        ],
      ),


    );
  }

  Widget _buildBody(SecureOrderProvider provider) {
    if (provider.isLoading && provider.orders.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: Colors.indigo));
    }

    if (provider.orders.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.25),
          const Center(
            child: Column(
              children: [
                Icon(Icons.inventory_2_outlined, size: 60, color: Colors.grey),
                SizedBox(height: 10),
                Text("কোনো অর্ডার পাওয়া যায়নি", style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      itemCount: provider.orders.length,
      itemBuilder: (context, index) {
        final order = provider.orders[index];
        return _buildOrderCard(order, provider);
      },
    );
  }

  Widget _buildOrderCard(dynamic order, SecureOrderProvider provider) {


    List images = [];

    try {
      if (order['images'] != null) {

        // ================= DECODE =================
        if (order['images'] is String) {
          images = jsonDecode(order['images']);
        } else {
          images = order['images'];
        }

        // ================= DEBUG =================
        print("ORDER ID: ${order['id']}");
        print("IMAGES: $images");
        print("IMAGE COUNT: ${images.length}");

        // ================= FULL URL PRINT =================
        for (var img in images) {
          print("FULL IMAGE URL: ${ApiUrl.appBaseUrl}/$img");
        }
      }

    } catch (e) {
      images = [];

      print("IMAGE DECODE ERROR: $e");
    }


    final user = order['user'];

    String formattedDate = "";
    if (order['created_at'] != null) {
      try {
        DateTime dt = DateTime.parse(order['created_at']).toLocal();
        formattedDate = "${dt.day}/${dt.month}/${dt.year} - ${dt.hour % 12 == 0 ? 12 : dt.hour % 12}:${dt.minute.toString().padLeft(2, '0')} ${dt.hour >= 12 ? 'PM' : 'AM'}";
      } catch (e) { formattedDate = order['created_at']; }
    }

    Color statusColor;
    String statusText;
    switch (order['status']) {
      case 'delivered': statusColor = Colors.green; statusText = "ডেলিভারড"; break;
      case 'processing': statusColor = Colors.blue; statusText = "প্রসেসিং"; break;
      case 'cancelled': statusColor = Colors.red; statusText = "বাতিল"; break;
      default: statusColor = Colors.orange; statusText = "পেন্ডিং";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, spreadRadius: 1)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.indigo.withOpacity(0.1),
              child: const Icon(Icons.shopping_bag_outlined, color: Colors.indigo),
            ),
            title: Text(order['name'] ?? "নাম নেই", style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("আইডি: #${order['id']} | $formattedDate", style: const TextStyle(fontSize: 11)),
            trailing: PopupMenuButton<String>(
              icon: const Icon(Icons.edit_note, color: Colors.indigo),
              onSelected: (val) async {
                final token = await StorageService.getToken();
                if (token != null) provider.updateStatus(token, order['id'], val);
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: "pending", child: Text("পেন্ডিং")),
                PopupMenuItem(value: "processing", child: Text("প্রসেসিং")),
                PopupMenuItem(value: "delivered", child: Text("ডেলিভারড")),
                PopupMenuItem(value: "cancelled", child: Text("বাতিল")),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Divider(),

                // ================= HEADER + COPY =================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    const Text(
                      "অর্ডার ডিটেইল",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    IconButton(
                      icon: const Icon(Icons.copy, color: Colors.blue),
                      onPressed: () {

                        final text = """
📦 অর্ডার ডিটেইল

📞 ফোন: ${order['phone'] ?? 'নেই'}
📱 অর্ডার ফোন: ${order['order_phone'] ?? 'নেই'}

📍 ঠিকানা:
${order['address'] ?? ''}, ${order['upazila'] ?? ''}, ${order['district'] ?? ''}

📝 নির্দেশনা:
${order['instruction'] ?? 'নেই'}

🚚 ডেলিভারি চার্জ: ৳${order['delivery_charge'] ?? 0}
""";

                        Clipboard.setData(
                          ClipboardData(text: text),
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Order info কপি হয়েছে"),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // ================= BASIC INFO =================
                BuildInfoRow(
                  icon: Icons.phone,
                  label: "ফোন:",
                  value: order['phone'] ?? 'নেই',
                ),

                BuildInfoRow(
                  icon: Icons.call_outlined,
                  label: "অর্ডার ফোন:",
                  value: order['order_phone'] ?? 'নেই',
                ),

                BuildInfoRow(
                  icon: Icons.location_on_outlined,
                  label: "ঠিকানা:",
                  value:
                  "${order['address'] ?? ''}, ${order['upazila'] ?? ''}, ${order['district'] ?? ''}",
                ),

                if (order['instruction'] != null &&
                    order['instruction'].toString().isNotEmpty)
                  BuildInfoRow(
                    icon: Icons.info_outline,
                    label: "নির্দেশনা:",
                    value: order['instruction'],
                  ),

                const SizedBox(height: 12),

                // ================= IMAGES =================
                if (images.isNotEmpty) ...[
                  const Text(
                    "সংযুক্ত ছবি:",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),

                  SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: images.length,
                      itemBuilder: (context, i) {

                        final imageUrl =
                            "${ApiUrl.appBaseUrl}/${images[i]}";

                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 80,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.grey.shade200,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(9),
                            child: Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                              const Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 12),
                ],

                // ================= USER INFO =================
                if (user != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: Colors.indigo.withOpacity(0.1),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Row(
                          children: [

                            const Icon(
                              Icons.person_pin,
                              size: 18,
                              color: Colors.indigo,
                            ),

                            const SizedBox(width: 8),

                            const Text(
                              "অর্ডার দাতা (Uddokta) ইনফো:",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Colors.indigo,
                              ),
                            ),

                            const Spacer(),

                            if (user['uddokta_verify'] == 'verified')
                              const Icon(
                                Icons.verified,
                                size: 16,
                                color: Colors.blue,
                              ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Text(
                          "নাম: ${user['name']}",
                          style: const TextStyle(fontSize: 12),
                        ),

                        Text(
                          "ফোন: ${user['phone']}",
                          style: const TextStyle(fontSize: 12),
                        ),

                        Text(
                          "মেইন ব্যালেন্স: ৳${user['main_balance']}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 12),

                // ================= CHARGE + STATUS =================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    Text(
                      "ডেলিভারি চার্জ: ৳${order['delivery_charge']}",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),

                    // Container(
                    //   padding: const EdgeInsets.symmetric(
                    //     horizontal: 12,
                    //     vertical: 6,
                    //   ),
                    //   decoration: BoxDecoration(
                    //     color: statusColor.withOpacity(0.1),
                    //     borderRadius: BorderRadius.circular(20),
                    //   ),
                    //   child: Text(
                    //     statusText,
                    //     style: TextStyle(
                    //       color: statusColor,
                    //       fontWeight: FontWeight.bold,
                    //       fontSize: 12,
                    //     ),
                    //   ),
                    // ),


                  ],
                ),

                const SizedBox(height: 16),
              ],
            ),
          )



        ],
      ),
    );
  }
}

