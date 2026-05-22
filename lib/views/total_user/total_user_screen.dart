// ============================ TOTAL USER SCREEN ============================

import 'package:flutter/material.dart';
import 'package:life_boast_bd_admin/widgets/common/custom_search_bar.dart';
import 'package:provider/provider.dart';

import '../../data/services/local/storage_service.dart';
import '../../providers/user_provider.dart';
import '../../utils/constant/app_config.dart';

class TotalUserScreen extends StatefulWidget {
  const TotalUserScreen({super.key});

  @override
  State<TotalUserScreen> createState() => _TotalUserScreenState();
}

class _TotalUserScreenState extends State<TotalUserScreen> {

  String token = "";

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {

      final savedToken = await StorageService.getToken();

      if (savedToken != null) {

        token = savedToken;

        await context
            .read<UserProvider>()
            .getAllUsers(token);
      }



    });
  }

  @override
  Widget build(BuildContext context) {




    return Scaffold(

      backgroundColor: const Color(0xFFF4F7FA),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        scrolledUnderElevation: 0,
        foregroundColor: Colors.black,
        title: const Text(
          "ইউজার ম্যানেজমেন্ট",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Consumer<UserProvider>(
        builder: (context, provider, child) {

          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return Column(
            children: [

              Padding(
                padding: const EdgeInsets.only(right: 14,left: 14,top: 14),
                child: CustomSearchBar(
                  hintText: "ইউজার খুঁজুন...",
                  onChanged: (value) {
                    provider.searchUsers(value);
                  },
                ),
              ),

              Expanded(
                child: provider.users.isEmpty
                    ? const Center(
                  child: Text(
                    "কোন ইউজার পাওয়া যায়নি",
                  ),
                )
                    : RefreshIndicator(
                  onRefresh: () async {
                    await provider.getAllUsers(token);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(14),
                    itemCount: provider.users.length,
                    itemBuilder: (context, index) {

                      final user = provider.users[index];

                      return _buildUserCard(
                        user,
                        provider,
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),




    );
  }

  // ============================ USER CARD ============================

  Widget _buildUserCard(
      dynamic user,
      UserProvider provider,
      ) {

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),

      child: Column(
        children: [

          // ================= TOP ROW =================
          Row(
            children: [

              CircleAvatar(
                radius: 28,

                backgroundImage: user['profile_image'] != null &&
                    user['profile_image'].toString().isNotEmpty
                    ? NetworkImage(
                  "${AppConfig.appBaseUrl}/${user['profile_image']}",
                )
                    : null,

                child: user['profile_image'] == null ||
                    user['profile_image'].toString().isEmpty
                    ? const Icon(Icons.person)
                    : null,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      user['name'] ?? "No Name",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    Text("📞 ${user['phone'] ?? ''}"),
                    Text("📧 ${user['email'] ?? ''}"),
                  ],
                ),
              ),

              _buildStatusBadge(
                user['status'] ?? "inactive",
                    () {
                  _showStatusDialog(user);
                },
              ),



            ],
          ),

          const Divider(height: 20),

          // ================= PROFILE INFO =================
          Align(
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text("🏠 Address: ${user['address'] ?? 'N/A'}"),
                Text("🌍 Country: ${user['country'] ?? 'N/A'}"),
                Text("⚧ Gender: ${user['gender'] ?? 'N/A'}"),

                const SizedBox(height: 6),

                Text("🔐 Refer Code: ${user['refer_code'] ?? ''}"),

                const SizedBox(height: 6),

                Text(
                  "🧑‍💼 Uddokta Verify: ${user['uddokta_verify'] ?? 'none'}",
                ),
              ],
            ),
          ),

          const Divider(height: 20),

          // ================= BALANCE =================
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              _balanceInfo("Balance", user['main_balance']),
              _balanceInfo("Deposit", user['deposit_balance']),

              Row(
                children: [

                  IconButton(
                    icon: const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: Colors.blue,
                    ),
                    onPressed: () => _showBalanceDialog(user),
                  ),

                  Visibility(
                    visible: false,
                    child: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                      ),
                      onPressed: () => _confirmDelete(user, provider),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),    );
  }

  // ============================ STATUS BADGE ============================

  Widget _buildStatusBadge(
      String status,
      VoidCallback onTap,
      ) {
    bool isActive = status == 'active';

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 4,
        ),
        decoration: BoxDecoration(
          color: isActive
              ? Colors.green.withOpacity(0.1)
              : Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          isActive ? "Active" : "Inactive",
          style: TextStyle(
            color: isActive ? Colors.green : Colors.red,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showStatusDialog(dynamic user) {

    showDialog(
      context: context,
      builder: (dialogContext) {

        bool isActive = user['status'] == 'active';

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: const Text("স্ট্যাটাস পরিবর্তন"),

          content: Text(
            isActive
                ? "আপনি কি এই ইউজারকে Inactive করতে চান?"
                : "আপনি কি এই ইউজারকে Active করতে চান?",
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text("না"),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                isActive ? Colors.red : Colors.green,
              ),

              onPressed: () async {

                Navigator.pop(dialogContext);

                await context
                    .read<UserProvider>()
                    .toggleUserStatus(
                  token,
                  user['id'],
                  user['status'],
                );

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isActive
                          ? "User Inactive করা হয়েছে"
                          : "User Active করা হয়েছে",
                    ),
                  ),
                );
              },

              child: const Text(
                "হ্যাঁ",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }



  // ============================ BALANCE INFO ============================

  Widget _balanceInfo(
      String title,
      dynamic amount,
      ) {

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,

      children: [

        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),

        Text(
          "৳ ${amount ?? 0}",

          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  // ============================ ADD BALANCE ============================

  void _showBalanceDialog(dynamic user) {

    final amountController =
    TextEditingController();

    String selectedType = 'main';

    showDialog(
      context: context,

      builder: (context) {

        return StatefulBuilder(

          builder: (context, setState) {

            return AlertDialog(

              shape: RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(20),
              ),

              title: Text(
                "${user['name']} ব্যালেন্স",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              content: Column(
                mainAxisSize: MainAxisSize.min,

                children: [

                  DropdownButtonFormField<String>(

                    value: selectedType,

                    decoration: InputDecoration(
                      labelText:
                      "ব্যালেন্স টাইপ",

                      border: OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(12),
                      ),
                    ),

                    items: const [

                      DropdownMenuItem(
                        value: 'main',
                        child: Text(
                          "Main Balance",
                        ),
                      ),

                      DropdownMenuItem(
                        value: 'deposit',
                        child: Text(
                          "Deposit Balance",
                        ),
                      ),
                    ],

                    onChanged: (value) {

                      setState(() {
                        selectedType = value!;
                      });
                    },
                  ),

                  const SizedBox(height: 15),

                  TextField(

                    controller: amountController,

                    keyboardType:
                    TextInputType.number,

                    decoration: InputDecoration(
                      hintText:
                      "টাকার পরিমাণ লিখুন",

                      prefixIcon:
                      const Icon(Icons.money),

                      border: OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),

              actions: [

                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("বাতিল"),
                ),

                ElevatedButton(

                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    Colors.blueAccent,
                  ),

                  onPressed: () async {

                    if (amountController
                        .text
                        .isEmpty) {
                      return;
                    }

                    final amount =
                        double.tryParse(
                          amountController.text,
                        ) ??
                            0;

                    await context
                        .read<UserProvider>()
                        .updateBalance(
                      token,
                      user['id'],
                      selectedType,
                      amount,
                    );

                    Navigator.pop(context);

                    ScaffoldMessenger.of(context)
                        .showSnackBar(

                      const SnackBar(
                        content: Text(
                          "ব্যালেন্স আপডেট হয়েছে",
                        ),
                      ),
                    );
                  },

                  child: const Text(
                    "আপডেট করুন",
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ============================ DELETE USER ============================

  void _confirmDelete(
      dynamic user,
      UserProvider provider,
      ) {

    showDialog(
      context: context,

      builder: (context) {

        return AlertDialog(

          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(20),
          ),

          title: const Row(
            children: [

              Icon(
                Icons.warning_amber_rounded,
                color: Colors.red,
              ),

              SizedBox(width: 10),

              Text("ইউজার ডিলিট"),
            ],
          ),

          content: Text(
            "${user['name']} কে ডিলিট করতে চান?",
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("না"),
            ),

            ElevatedButton(

              style: ElevatedButton.styleFrom(
                backgroundColor:
                Colors.redAccent,
              ),

              onPressed: () async {

                await provider.removeUser(
                  token,
                  user['id'],
                );

                Navigator.pop(context);

                ScaffoldMessenger.of(context)
                    .showSnackBar(

                  SnackBar(
                    backgroundColor: Colors.red,
                    content: Text(
                      "${user['name']} ডিলিট হয়েছে",
                    ),
                  ),
                );
              },

              child: const Text(
                "ডিলিট",
                style: TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}