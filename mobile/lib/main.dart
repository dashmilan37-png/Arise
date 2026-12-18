import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/play/presentation/play_screen.dart';
import 'features/live/presentation/live_screen.dart';
import 'features/system/presentation/routes.dart';
import 'features/system/presentation/session.dart';
import 'features/system/presentation/system_screen.dart';
import 'features/system/presentation/warrior.dart';

void main() => runApp(const ProviderScope(child: MonarchApp()));

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/play',
    routes: [
      GoRoute(path: '/play', builder: (context, state) => const PlayScreen()),
      GoRoute(path: '/live', builder: (context, state) => const LiveScreen()),
      GoRoute(path: '/live/workout', builder: (context, state) => const LiveCameraScreen(mode: LiveCameraMode.workout)),
      GoRoute(path: '/live/food', builder: (context, state) => const LiveCameraScreen(mode: LiveCameraMode.food)),
      GoRoute(path: '/live/body', builder: (context, state) => const LiveCameraScreen(mode: LiveCameraMode.body)),
      GoRoute(path: '/live/motion', builder: (context, state) => const MotionScreen()),
      GoRoute(path: '/live/health', builder: (context, state) => const HealthRecordsScreen()),
      for (final screen in Screen.values)
        GoRoute(
          path: screen.path,
          pageBuilder: (context, state) =>
              NoTransitionPage(key: state.pageKey, child: SystemScreen(screen)),
        ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class MonarchApp extends ConsumerWidget {
  const MonarchApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reduced = ref.watch(
      session.select((s) => s.flags.contains(Flag.reduced)),
    );
    return MaterialApp.router(
      title: 'Monarch Protocol',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: night,
        colorScheme: const ColorScheme.dark(
          primary: ice,
          secondary: violet,
          surface: Color(0xff101830),
          onPrimary: night,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(64, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            disableAnimations: reduced || media.disableAnimations,
          ),
          child: child!,
        );
      },
      routerConfig: ref.watch(routerProvider),
    );
  }
}
