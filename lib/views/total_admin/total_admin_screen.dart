import 'package:flutter/material.dart';
import 'package:life_boast_bd_admin/views/total_admin/widgets/admin_bottom_sheets.dart';
import 'package:life_boast_bd_admin/widgets/common/custom_search_bar.dart';
import 'package:provider/provider.dart';
import 'package:life_boast_bd_admin/providers/admin_provider.dart';
import 'package:life_boast_bd_admin/utils/constant/app_config.dart';

class TotalAdminScreen extends StatefulWidget {
  const TotalAdminScreen({super.key});

  @override
  State<TotalAdminScreen> createState() => _TotalAdminScreenState();
}

class _TotalAdminScreenState extends State<TotalAdminScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<AdminProvider>().getAllAdmins(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    final adminProv = context.watch<AdminProvider>();

    return Scaffold(
      backgroundColor: const Color(0xffF4F7FA),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        scrolledUnderElevation: 0,
        title: const Text(
          "সকল অ্যাডমিন",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 16, right: 16, left: 16),
            child: CustomSearchBar(
              hintText: "অ্যাডমিন খুঁজুন...",
              onChanged: (value) {
                adminProv.searchAdmins(value);
              },
            ),
          ),

          Expanded(
            child: adminProv.isLoading
                ? const Center(child: CircularProgressIndicator())
                : adminProv.admins.isEmpty
                ? const Center(
                    child: Text(
                      "কোন অ্যাডমিন পাওয়া যায়নি",
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () async {
                      await adminProv.getAllAdmins(context);
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: adminProv.admins.length,
                      itemBuilder: (context, index) {
                        final admin = adminProv.admins[index];

                        return _buildAdminCard(context, admin, adminProv);
                      },
                    ),
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppConfig.primaryColor,
        onPressed: () => _showAddAdminSheet(context),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "নতুন অ্যাডমিন",
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildAdminCard(
    BuildContext context,
    dynamic admin,
    AdminProvider prov,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            offset: const Offset(0, 4),
            color: Colors.black.withValues(alpha: 0.05),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppConfig.primaryColor.withValues(alpha: 0.12),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              color: AppConfig.primaryColor,
              size: 28,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  admin['name'] ?? "No Name",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  admin['email'] ?? "",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () {
              _showDeleteDialog(context, admin['id'], prov);
            },
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.redAccent,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, int id, AdminProvider prov) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("ডিলিট করুন"),
          content: const Text(
            "আপনি কি নিশ্চিতভাবে এই অ্যাডমিন মুছে ফেলতে চান?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("না"),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(context);

                await prov.removeAdmin(context, id);
              },
              child: const Text("হ্যাঁ", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _showAddAdminSheet(BuildContext context) {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) {
        return AdminBottomSheets(
          nameCtrl: nameCtrl,
          emailCtrl: emailCtrl,
          passCtrl: passCtrl,
        );
      },
    );
  }
}
