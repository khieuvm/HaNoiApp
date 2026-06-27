import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/general/presentation/pages/general_page.dart';
import '../../features/events/presentation/pages/events_page.dart';
import '../../features/offers/presentation/pages/offers_page.dart';
import '../../features/directory/presentation/pages/directory_page.dart';
import '../../features/profile/presentation/pages/settings_page.dart';
import '../../features/profile/presentation/pages/saved_page.dart';
import '../../shared/widgets/main_scaffold.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      ShellRoute(
        builder: (context, state, child) => MainScaffold(child: child),
        routes: [
          GoRoute(path: '/', builder: (_, __) => const GeneralPage()),
          GoRoute(path: '/events', builder: (_, __) => const EventsPage()),
          GoRoute(path: '/offers', builder: (_, __) => const OffersPage()),
          GoRoute(path: '/directory', builder: (_, __) => const DirectoryPage()),
          GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
          GoRoute(path: '/saved', builder: (_, __) => const SavedPage()),
        ],
      ),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
    ],
  );
}
