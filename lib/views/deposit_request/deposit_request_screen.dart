import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // কপি করার জন্য প্রয়োজন
import 'package:provider/provider.dart';
import '../../providers/deposit_provider.dart';
import 'package:life_boast_bd_admin/widgets/common/custom_search_bar.dart';

class DepositRequestScreen extends StatefulWidget {
  const DepositRequestScreen({super.key});

  @override
  State<DepositRequestScreen> createState() => _DepositRequestScreenState();
}

class _DepositRequestScreenState extends State<DepositRequestScreen> {
  Future<void> _load() async {
    await context.read<DepositProvider>().getAllDeposits();
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<DepositProvider>().getAllDeposits();
      }
    });
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved': return Colors.green;
      case 'rejected': return Colors.red;
      default: return Colors.orange;
    }
  }

  String _statusText(String status) {
    switch (status.toLowerCase()) {
      case 'approved': return "অনুমোদিত";
      case 'rejected': return "বাতিল";
      default: return "অপেক্ষমান";
    }
  }

  // কপি করার কমন ফাংশন
  void _copyToClipboard(String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DepositProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text("ডিপোজিট রিকোয়েস্ট", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          // ================= SEARCH =================
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: CustomSearchBar(
              hintText: "ডিপোজিট খুঁজুন...",
              onChanged: (v) => provider.searchDeposits(v),
            ),
          ),

          // ================= LIST =================
          Expanded(
            child: RefreshIndicator(
              color: Colors.indigo,
              onRefresh: _load,
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : provider.deposits.isEmpty
                  ? const Center(child: Text("কোনো ডিপোজিট পাওয়া যায়নি"))
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: provider.deposits.length,
                itemBuilder: (context, index) {
                  final d = provider.deposits[index];
                  final user = d['user'];
                  final status = d['status'] ?? 'pending';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- Header: Name & Status ---
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                user?['name'] ?? 'অজানা ইউজার',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: _statusColor(status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _statusText(status),
                                style: TextStyle(color: _statusColor(status), fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20),

                        // --- Details: Amount & Method ---
                        Text("টাকার পরিমাণ: ৳${d['amount']}", style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text("পেমেন্ট মাধ্যম: ${d['method']}"),

                        const SizedBox(height: 8),

                        // --- Sender Number (Copyable) ---
                        _infoRow("প্রেরক নম্বর: ", d['sender_number'] ?? 'N/A', "নম্বর কপি হয়েছে"),

                        const SizedBox(height: 4),

                        // --- Transaction ID (Copyable) ---
                        _infoRow("ট্রানজেকশন আইডি: ", d['transaction_id'] ?? 'N/A', "আইডি কপি হয়েছে"),

                        const SizedBox(height: 12),

                        // --- Action Button (If Pending) ---
                        if (status == 'pending')
                          Align(
                            alignment: Alignment.centerRight,
                            child: PopupMenuButton<String>(
                              onSelected: (value) => provider.updateDepositStatus(d['id'], value),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              itemBuilder: (context) => const [
                                PopupMenuItem(value: 'approved', child: Text("অনুমোদন করুন", style: TextStyle(color: Colors.green))),
                                PopupMenuItem(value: 'rejected', child: Text("বাতিল করুন", style: TextStyle(color: Colors.red))),
                              ],
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.indigo),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text("অ্যাকশন নিন", style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // হেল্পার উইজেট কপি করার সুবিধার জন্য
  Widget _infoRow(String label, String value, String copyMsg) {
    return Row(
      children: [
        Text(label),
        SelectableText(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: () => _copyToClipboard(value, copyMsg),
          child: const Icon(Icons.copy, size: 16, color: Colors.grey),
        ),
      ],
    );
  }
}