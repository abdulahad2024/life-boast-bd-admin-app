import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:life_boast_bd_admin/utils/constant/app_config.dart';
import 'package:provider/provider.dart';
import 'package:life_boast_bd_admin/widgets/common/custom_search_bar.dart';
import '../../providers/withdraw_provider.dart';

class WithdrawRequestScreen extends StatefulWidget {
  const WithdrawRequestScreen({super.key});

  @override
  State<WithdrawRequestScreen> createState() => _WithdrawRequestScreenState();
}

class _WithdrawRequestScreenState extends State<WithdrawRequestScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<WithdrawProvider>().getAllWithdraws();
      }
    });
  }

  Future<void> _loadData() async {
    await context.read<WithdrawProvider>().getAllWithdraws();
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  String _statusText(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return "অনুমোদিত";
      case 'rejected':
        return "বাতিল";
      default:
        return "অপেক্ষমান";
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WithdrawProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text(
          "উইথড্র রিকোয়েস্ট",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // ================= SEARCH =================
          Padding(
            padding: const EdgeInsets.all(14.0),
            child: CustomSearchBar(
              hintText: "উইথড্র খুঁজুন...",
              onChanged: (value) {
                provider.searchWithdraws(value);
              },
            ),
          ),

          // ================= LIST =================
          Expanded(
            child: RefreshIndicator(
              color: Colors.indigo,
              onRefresh: _loadData,
              child: provider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : provider.withdraws.isEmpty
                  ? const Center(
                      child: Text(
                        "কোনো উইথড্র পাওয়া যায়নি",
                        style: TextStyle(fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      itemCount: provider.withdraws.length,
                      itemBuilder: (context, index) {
                        final w = provider.withdraws[index];
                        final user = w['user'];
                        final status = w['status']?.toString() ?? 'pending';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "নাম: ${user?['name'] ?? 'অজানা'}",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          "ফোন: ${user?['phone'] ?? 'নেই'}",
                                          style: TextStyle(
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Status Badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _statusColor(
                                        status,
                                      ).withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      _statusText(status),
                                      style: TextStyle(
                                        color: _statusColor(status),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const Divider(height: 24),

                              Text(
                                "টাকার পরিমাণ: ৳${w['amount'] ?? 0}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text("পেমেন্ট মাধ্যম: ${w['method'] ?? 'N/A'}"),
                              const SizedBox(height: 4),

                              Row(
                                children: [
                                  Text("অ্যাকাউন্ট নাম্বার: "),
                                  SelectableText(
                                    "${w['account_number'] ?? 'N/A'}",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: AppConfig.primaryColor,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  InkWell(
                                    onTap: () {
                                      if (w['account_number'] != null) {
                                        Clipboard.setData(
                                          ClipboardData(
                                            text: w['account_number']
                                                .toString(),
                                          ),
                                        );
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "নাম্বারটি কপি করা হয়েছে",
                                            ),
                                            duration: Duration(seconds: 1),
                                          ),
                                        );
                                      }
                                    },
                                    child: const Icon(
                                      Icons.copy,
                                      size: 18,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              // ================= ACTION BUTTON =================
                              if (status.toLowerCase() == 'pending')
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: PopupMenuButton<String>(
                                    onSelected: (value) {
                                      provider.updateWithdrawStatus(
                                        w['id'],
                                        value,
                                      );
                                    },
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    itemBuilder: (context) => const [
                                      PopupMenuItem(
                                        value: 'approved',
                                        child: Text(
                                          "অনুমোদন করুন",
                                          style: TextStyle(color: Colors.green),
                                        ),
                                      ),
                                      PopupMenuItem(
                                        value: 'rejected',
                                        child: Text(
                                          "বাতিল করুন",
                                          style: TextStyle(color: Colors.red),
                                        ),
                                      ),
                                    ],
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.indigo,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Text(
                                        "অ্যাকশন নিন",
                                        style: TextStyle(
                                          color: Colors.indigo,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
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
}
