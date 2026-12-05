import 'package:go_router/go_router.dart';
import '../../presentation/screens/screens.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
    GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
    GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
    GoRoute(path: '/servers', builder: (context, state) => const ServersScreen()),
    GoRoute(
      path: '/server-detail',
      builder: (context, state) => const ServerDetailScreen(),
    ),
    GoRoute(path: '/splash', builder: (context, state) => const SplashViewScreen()),
  ],
);