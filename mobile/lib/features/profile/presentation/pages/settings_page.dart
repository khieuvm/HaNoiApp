import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/locale/app_localizations.dart';
import '../../../../core/locale/locale_provider.dart';
import '../../../../shared/widgets/app_cached_image.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notifications = true;

  // User state
  Map<String, dynamic>? _profile;
  bool _loadingProfile = true;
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
      if (mounted) setState(() { _loadingProfile = false; _loggedIn = false; });
      return;
    }
    try {
      final res = await ApiClient.instance.get('/auth/me');
      if (mounted) {
        setState(() {
          _profile = res.data;
          _loggedIn = true;
          _loadingProfile = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() { _loadingProfile = false; _loggedIn = false; });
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
      setState(() { _loggedIn = false; _profile = null; });
    }
  }

  Future<void> _changeLanguage(Locale newLocale) async {
    if (localeProvider.locale == newLocale) return;

    // Show loading dialog immediately
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Center(
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    newLocale.languageCode == 'vi'
                        ? 'Đang chuyển đổi ngôn ngữ...'
                        : 'Changing language...',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Brief delay so the dialog is visible, then switch locale
    await Future.delayed(const Duration(milliseconds: 400));
    await localeProvider.setLocale(newLocale);

    // Dismiss dialog and rebuild
    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(S.settings)),
      body: ListView(
        children: [
          // ── Account section ──────────────────────────
          _buildAccountSection(theme),
          const Divider(height: 1),

          // ── Language (available for all) ─────────────
          _SectionTitle(title: S.language),
          RadioListTile<String>(
            title: const Text('Tiếng Việt'),
            value: 'vi',
            groupValue: localeProvider.languageCode,
            secondary: const Text('🇻🇳', style: TextStyle(fontSize: 24)),
            onChanged: (v) => _changeLanguage(const Locale('vi')),
          ),
          RadioListTile<String>(
            title: const Text('English'),
            value: 'en',
            groupValue: localeProvider.languageCode,
            secondary: const Text('🇬🇧', style: TextStyle(fontSize: 24)),
            onChanged: (v) => _changeLanguage(const Locale('en')),
          ),
          const Divider(height: 1),

          // ── Appearance ──────────────────────────────
          _SectionTitle(title: S.appearance),
          SwitchListTile(
            title: Text(S.darkMode),
            subtitle: Text(S.darkModeDesc),
            value: themeNotifier.isDark,
            secondary: const Icon(Icons.dark_mode),
            onChanged: (v) {
              themeNotifier.toggle();
              setState(() {});
            },
          ),
          const Divider(height: 1),

          // ── Notifications ───────────────────────────
          _SectionTitle(title: S.notifications),
          SwitchListTile(
            title: Text(S.pushNotifications),
            subtitle: Text(S.pushNotificationsDesc),
            value: _notifications,
            secondary: const Icon(Icons.notifications),
            onChanged: (v) => setState(() => _notifications = v),
          ),
          const Divider(height: 1),

          // ── Saved items (only when logged in) ───────
          if (_loggedIn) ...[
            _SectionTitle(title: S.data),
            ListTile(
              leading: const Icon(Icons.bookmark),
              title: Text(S.saved),
              subtitle: Text(S.savedDesc),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/saved'),
            ),
            const Divider(height: 1),
          ],

          // ── About ──────────────────────────────────
          _SectionTitle(title: S.info),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(S.version),
            trailing: Text('1.0.0', style: TextStyle(color: Colors.grey[600])),
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: Text(S.aboutApp),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: "It's in Hà Nội",
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2026 HaNoiApp',
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(S.aboutDescription),
                  ),
                ],
              );
            },
          ),

          // ── Logout (only when logged in) ────────────
          if (_loggedIn) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: _logout,
                icon: const Icon(Icons.logout, color: Colors.red),
                label: Text(S.logout, style: const TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildAccountSection(ThemeData theme) {
    if (_loadingProfile) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_loggedIn) {
      // Guest view
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  child: Icon(Icons.person_outline, size: 30, color: Colors.grey[500]),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(S.guest, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(S.loginToSync,
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: () => context.go('/login'),
                  child: Text(S.login),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Logged-in user card
    final savedCount = _profile?['_count'] ?? {};
    final totalSaved = (savedCount['savedEvents'] ?? 0) +
        (savedCount['savedOffers'] ?? 0) +
        (savedCount['savedDirectory'] ?? 0);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: _profile?['avatar'] != null
                    ? ClipOval(
                        child: AppCachedImage(imageUrl: _profile!['avatar'], width: 56, height: 56, fit: BoxFit.cover),
                      )
                    : Icon(Icons.person, size: 30, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            _profile?['name'] ?? S.user,
                            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (_profile?['role'] == 'ADMIN') ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.orange.withAlpha(40),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text('Admin',
                                style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 11)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(_profile?['email'] ?? '',
                        style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600])),
                    if (totalSaved > 0) ...[
                      const SizedBox(height: 4),
                      Text(S.savedCount(totalSaved),
                          style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary)),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  // TODO: edit profile page
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
