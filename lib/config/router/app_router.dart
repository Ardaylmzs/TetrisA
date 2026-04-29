import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/auth_screen.dart';
import '../../features/menu/presentation/main_menu_screen.dart';
import '../../features/game/presentation/game_screen.dart';
import '../../features/leaderboard/presentation/leaderboard_screen.dart';
import '../../features/game/presentation/settings_screen.dart';

/// Central route configuration for the Tetris app.
///
/// Uses [GoRouter] with three top-level routes:
///  • `/`            → [MainMenuScreen]
///  • `/game`        → [GameScreen]
///  • `/leaderboard` → [LeaderboardScreen]
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: 'menu',
      builder: (context, state) => const MainMenuScreen(),
    ),
    GoRoute(
  path: '/auth', // Bu ekrana gitmek için kullanacağımız şifre
  builder: (context, state) => const AuthScreen(),
),    
    GoRoute(
      path: '/game',
      name: 'game',
      builder: (context, state) => const GameScreen(),
    ),
    GoRoute(
      path: '/leaderboard',
      name: 'leaderboard',
      builder: (context, state) => const LeaderboardScreen(),
    ),
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);