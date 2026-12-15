import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/swap_provider.dart';
import 'about_screen.dart';
import 'explore_screen.dart';
import 'help_screen.dart';
import 'manage_requests_screen.dart';
import 'profile_screen.dart';
import 'wishlist_screen.dart';

/// ---------------------------------------------------------------------------
/// Main Navigation Shell Screen
/// Demonstrates Student Handout Programs 4, 5, and 7:
/// - Program 4: Bottom Navigation Page Indexing & setState
/// - Program 5: BottomAppBar with CircularNotchedRectangle & docked FloatingActionButton
/// - Program 7: Side Drawer Navigation with UserAccountsDrawerHeader & ListView
/// ---------------------------------------------------------------------------
class MainNavigationScreen extends StatefulWidget {
  final int initialIndex; // Initial active tab index

  const MainNavigationScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  /// Helper method from Handout Program 7: Closes drawer and pushes destination page
  void _openPage(Widget page) {
    Navigator.pop(context); // Close the drawer
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authProvider = Provider.of<AuthProvider>(context);
    final swapProvider = Provider.of<SwapProvider>(context);
    final user = authProvider.currentUser;
    final pendingCount = swapProvider.incomingRequests.where((r) => r.status == 'Pending').length;

    // Tab pages held in memory via IndexedStack
    final pages = [
      const ExploreScreen(),
      const WishlistScreen(),
      const ManageRequestsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      // Student Handout Program 7: Side Drawer with ListView & UserAccountsDrawerHeader
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primary),
              accountName: Text(
                user.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              accountEmail: Text(user.email),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: ClipOval(
                  child: Image.network(
                    user.avatarUrl,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.person, size: 40, color: AppColors.primary),
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.explore_rounded, color: AppColors.primary),
              title: const Text('Explore Books'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 0);
              },
            ),
            ListTile(
              leading: const Icon(Icons.favorite_rounded, color: AppColors.primary),
              title: const Text('Saved Wishlist'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 1);
              },
            ),
            ListTile(
              leading: const Icon(Icons.swap_horizontal_circle_rounded, color: AppColors.primary),
              title: const Text('Swap Requests'),
              trailing: pendingCount > 0
                  ? Badge(label: Text('$pendingCount'))
                  : null,
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 2);
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_rounded, color: AppColors.primary),
              title: const Text('My Profile'),
              onTap: () {
                Navigator.pop(context);
                setState(() => _currentIndex = 3);
              },
            ),
            ListTile(
              leading: const Icon(Icons.notifications_rounded, color: AppColors.primary),
              title: const Text('Notifications'),
              onTap: () {
                Navigator.pop(context);
                context.push('/notifications');
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.admin_panel_settings_rounded, color: AppColors.primary),
              title: const Text('Admin Panel Monitor'),
              onTap: () {
                Navigator.pop(context);
                context.push('/admin-panel');
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded, color: AppColors.primary),
              title: const Text('About BookSwap'),
              onTap: () => _openPage(const AboutScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.help_outline_rounded, color: AppColors.primary),
              title: const Text('Help & Support'),
              onTap: () => _openPage(const HelpScreen()),
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      // Student Handout Program 5: Centered Docked FloatingActionButton
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        onPressed: () {
          // Handout Program 5: Displays temporary SnackBar notification
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Opening Add New Book Screen...'),
              duration: Duration(seconds: 1),
            ),
          );
          context.push('/add-book');
        },
      ),
      // Student Handout Program 5: BottomAppBar with CircularNotchedRectangle
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: isDark ? AppColors.darkSurface : Colors.white,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(0, Icons.explore_rounded, 'Explore'),
              _buildNavItem(1, Icons.favorite_border_rounded, 'Wishlist'),
              const SizedBox(width: 40), // Gap reserved for FloatingActionButton
              _buildNavItem(
                2,
                Icons.swap_horizontal_circle_outlined,
                'Requests',
                badgeCount: pendingCount,
              ),
              _buildNavItem(3, Icons.person_outline_rounded, 'Profile'),
            ],
          ),
        ),
      ),
    );
  }

  /// Helper builder for bottom navigation icons with notification badges
  Widget _buildNavItem(int index, IconData icon, String label, {int badgeCount = 0}) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? AppColors.primary : Colors.grey;

    return InkWell(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, color: color, size: 24),
              if (badgeCount > 0)
                Positioned(
                  top: -4,
                  right: -6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$badgeCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
