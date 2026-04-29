import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tetris_app/firebase_options.dart';
import '/config/router/app_router.dart';
import 'config/theme/app_theme.dart';
import 'features/game/block/game_bloc.dart';
import 'features/leaderboard/block/leaderboard_bloc.dart';
import 'core/services/audio_player_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await AudioPlayerService().init().then((_) {
    AudioPlayerService().playMenuBGM();
    runApp(const TetrisApp());
  });
}

/// Root widget for the Tetris application.
class TetrisApp extends StatelessWidget {
  const TetrisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<GameBloc>(create: (_) => GameBloc()),
        BlocProvider<LeaderboardBloc>(create: (_) => LeaderboardBloc()),
      ],
      child: MaterialApp.router(
        title: 'TetrisA',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        routerConfig: appRouter,
      ),
    );
  }
}
