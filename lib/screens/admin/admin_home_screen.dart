import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../config/routes.dart';

/// Admin home page.
/// - Only allows users with `user.role == 'Admin'`.
/// - For now, it shows placeholders for admin management sections.
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final role = authProvider.userProfile?.role;

    if (role != 'Admin') {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Admin'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock, size: 52, color: Colors.redAccent),
                const SizedBox(height: 12),
                const Text(
                  'Bạn không có quyền truy cập Admin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    // Keep user in app; go back.
                    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
                  },
                  child: const Text('Quay về trang chủ'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _adminCard(
            context: context,
            title: 'Quản lý Users',
            subtitle: 'Danh sách & phân quyền người dùng',
            icon: Icons.people_alt_outlined,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Chưa có màn quản lý Users')),
              );
            },
          ),
          const SizedBox(height: 12),
          _adminCard(
            context: context,
            title: 'Quản lý Guides',
            subtitle: 'Duyệt / cập nhật thông tin guide',
            icon: Icons.verified_outlined,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Chưa có màn quản lý Guides')),
              );
            },
          ),
          const SizedBox(height: 12),
          _adminCard(
            context: context,
            title: 'Quản lý Tours',
            subtitle: 'Tạo / sửa / xóa tour & bài viết',
            icon: Icons.place_outlined,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Chưa có màn quản lý Tours')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _adminCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: Colors.grey.shade100,
            border: Border.all(color: Colors.teal.withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.teal.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.teal.shade700),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

