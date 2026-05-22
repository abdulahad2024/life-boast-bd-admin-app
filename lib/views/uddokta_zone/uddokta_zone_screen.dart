import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/services/local/storage_service.dart';
import '../../providers/uddokta_provider.dart';

class UddoktaZoneScreen extends StatefulWidget {
  const UddoktaZoneScreen({super.key});

  @override
  State<UddoktaZoneScreen> createState() => _UddoktaZoneScreenState();
}

class _UddoktaZoneScreenState extends State<UddoktaZoneScreen> {
  String token = "";

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final savedToken = await StorageService.getToken();
    if (savedToken != null && mounted) {
      setState(() {
        token = savedToken;
      });
      await context.read<UddoktaProvider>().getAllApplications(token);
    }
  }

  // স্ট্যাটাস অনুযায়ী টেক্সট এবং কালার
  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'approved': return "অনুমোদিত";
      case 'rejected': return "বাতিল";
      default: return "অপেক্ষমান";
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved': return Colors.green;
      case 'rejected': return Colors.red;
      default: return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text("উদ্যোক্তা আবেদনসমূহ", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<UddoktaProvider>().getAllApplications(token),
        child: Consumer<UddoktaProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.applications.isEmpty) {
              return const Center(child: Text("কোনো আবেদন পাওয়া যায়নি"));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: provider.applications.length,
              itemBuilder: (context, index) {
                final app = provider.applications[index];
                return _buildUddoktaCard(app, provider);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildUddoktaCard(dynamic app, UddoktaProvider provider) {
    final status = app['status'] ?? 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Name & Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  app['name'] ?? 'নাম নেই',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.indigo),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _getStatusText(status),
                  style: TextStyle(color: _getStatusColor(status), fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const Divider(height: 24),

          // Basic Info
          _infoRow(Icons.phone, "ফোন: ", app['phone'] ?? 'N/A'),
          _infoRow(Icons.settings, "মেশিন: ", app['machine_name'] ?? 'N/A'),
          _infoRow(Icons.location_on, "ঠিকানা: ", "${app['upazila']}, ${app['district']}"),
          _infoRow(Icons.map, "বিস্তারিত ঠিকানা: ", app['address'] ?? 'N/A'),

          if (app['instruction'] != null)
            _infoRow(Icons.info_outline, "নির্দেশনা: ", app['instruction']),

          const SizedBox(height: 16),

          // Images Section
          const Text("সংযুক্ত ছবিসমূহ:", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _imagePreviewButton("পাসপোর্ট ছবি", app['passport_image']),
                _imagePreviewButton("NID সম্মুখ", app['nid_front']),
                _imagePreviewButton("NID পিছন", app['nid_back']),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Action Buttons
          if (status == 'pending')
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => provider.updateStatus(token, app['id'], "approved"),
                    icon: const Icon(Icons.check_circle),
                    label: const Text("অনুমোদন"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade400,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => provider.updateStatus(token, app['id'], "rejected"),
                    icon: const Icon(Icons.cancel),
                    label: const Text("বাতিল"),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Expanded(child: Text(value, style: const TextStyle(color: Colors.black87))),
        ],
      ),
    );
  }

  Widget _imagePreviewButton(String label, String? imageUrl) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: const Icon(Icons.image, size: 16),
        label: Text(label, style: const TextStyle(fontSize: 12)),
        onPressed: () {
          // এখানে আপনি কোনো Image Viewer বা URL ওপেন করতে পারেন
          if (imageUrl != null) {
            _showImageDialog(imageUrl);
          }
        },
      ),
    );
  }

  void _showImageDialog(String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.network(
              url, // আপনার এপিআই থেকে যদি বেস ইউআরএল লাগে তবে তা যোগ করবেন
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                );
              },
              errorBuilder: (context, error, stackTrace) => const Padding(
                padding: EdgeInsets.all(20),
                child: Text("ছবি লোড করা সম্ভব হয়নি"),
              ),
            ),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("বন্ধ করুন"))
          ],
        ),
      ),
    );
  }
}