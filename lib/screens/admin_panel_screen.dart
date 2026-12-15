import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/database/database_service.dart';
import '../core/theme/app_colors.dart';
import '../providers/book_provider.dart';
import '../providers/swap_provider.dart';
import '../models/app_user.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  int totalUsers = 0;
  List<AppUser> allUsers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAdminData();
  }

  Future<void> _loadAdminData() async {
    final db = await DatabaseService.instance;
    final users = await db.getAllRegisteredUsers();
    
    // Add default mock users for visualization if database has none
    if (users.isEmpty) {
      users.add(const AppUser(
        id: 'u_xyz',
        name: 'XYZ',
        email: 'xyz@example.com',
        avatarUrl: 'https://i.pravatar.cc/300?img=11',
        city: 'Islamabad',
        ratingAvg: 4.9,
        swapCount: 25,
        listingCount: 4,
      ));
    }
    
    if (mounted) {
      setState(() {
        allUsers = users;
        totalUsers = users.length;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bookProvider = Provider.of<BookProvider>(context);
    final swapProvider = Provider.of<SwapProvider>(context);

    if (isLoading) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
        appBar: AppBar(title: const Text('Admin Panel Activity Monitor')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Admin Panel Activity Monitor'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Platform Statistics',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildStatCard('Total Users', '$totalUsers', Icons.group_rounded, isDark)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('Active Books', '${bookProvider.allBooks.length}', Icons.library_books_rounded, isDark)),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('Total Swaps', '${swapProvider.allRequests.length}', Icons.swap_horiz_rounded, isDark)),
              ],
            ),
            const SizedBox(height: 32),
            const Text(
              'Registered Users Activity',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: allUsers.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final u = allUsers[index];
                  return ListTile(
                    leading: CircleAvatar(backgroundImage: NetworkImage(u.avatarUrl)),
                    title: Text(u.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${u.email} • ${u.city}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.star, color: Colors.orange, size: 16),
                        Text('${u.ratingAvg}'),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Recent Book Listings Activity',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: bookProvider.allBooks.take(5).length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final b = bookProvider.allBooks[index];
                  return ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(b.imageUrl, width: 45, height: 65, fit: BoxFit.cover),
                    ),
                    title: Text(b.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('By ${b.ownerName} • ${b.category}'),
                    trailing: Text(b.status, style: TextStyle(
                      color: b.status == 'Available' ? Colors.green : Colors.grey,
                      fontWeight: FontWeight.bold,
                    )),
                  );
                },
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Recent Swap Requests Activity',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: swapProvider.allRequests.take(5).length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final r = swapProvider.allRequests[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primaryLight,
                      child: const Icon(Icons.swap_calls_rounded, color: AppColors.primary),
                    ),
                    title: Text('${r.requesterName} wants ${r.targetBookTitle}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Status: ${r.status}'),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 32),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
