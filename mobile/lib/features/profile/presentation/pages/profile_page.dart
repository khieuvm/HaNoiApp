import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/widgets/app_cached_image.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _profile;
  bool _loading = true;
  bool _loggedIn = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token == null || token.isEmpty) {
      if (mounted) setState(() { _loading = false; _loggedIn = false; });
      return;
    }
    try {
      final res = await ApiClient.instance.get('/auth/me');
      if (mounted) {
        setState(() {
          _profile = res.data;
          _loggedIn = true;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() { _loading = false; _loggedIn = false; });
    }
  }

  Future<void> _logout() async {
    try {
      await ApiClient.instance.post('/auth/logout');
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hồ sơ')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (!_loggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hồ sơ')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.person_outline, size: 80, color: Colors.grey[400]),
              const SizedBox(height: 16),
              const Text('Đăng nhập để xem hồ sơ'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/login'),
                child: const Text('Đăng nhập'),
              ),
            ],
          ),
        ),
      );
    }

    final savedCount = _profile?['_count'] ?? {};
    final eventsCount = savedCount['savedEvents'] ?? 0;
    final offersCount = savedCount['savedOffers'] ?? 0;
    final directoryCount = savedCount['savedDirectory'] ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ')),
      body: RefreshIndicator(
        onRefresh: _loadProfile,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Avatar + Name
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: _profile?['avatar'] != null
                        ? ClipOval(
                            child: AppCachedImage(
                              imageUrl: _profile!['avatar'],
                              width: 96,
                              height: 96,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Icon(Icons.person, size: 48, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _profile?['name'] ?? 'Người dùng',
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _profile?['email'] ?? '',
                    style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                  ),
                  if (_profile?['role'] == 'ADMIN') ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange.withAlpha(40),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text('Admin', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Saved stats
            Row(
              children: [
                _StatCard(count: eventsCount, label: 'Sự kiện', icon: Icons.event, color: Colors.orange),
                const SizedBox(width: 8),
                _StatCard(count: offersCount, label: 'Ưu đãi', icon: Icons.local_offer, color: Colors.pink),
                const SizedBox(width: 8),
                _StatCard(count: directoryCount, label: 'Địa điểm', icon: Icons.place, color: Colors.teal),
              ],
            ),
            const SizedBox(height: 24),

            // Menu
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.bookmark),
                    title: const Text('Đã lưu'),
                    subtitle: const Text('Sự kiện, ưu đãi, địa điểm'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/saved'),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.settings),
                    title: const Text('Cài đặt'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/settings'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Logout
            OutlinedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout, color: Colors.red),
              label: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final int count;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.count,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 6),
              Text('$count',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
          ),
        ),
      ),
    );
  }
}
