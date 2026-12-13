import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/navigation/app_router.dart';
import 'core/navigation/routes.dart';
import 'core/storage/database.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/presentation/providers/onboarding_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Pindahkan database lama (Documents) ke folder data aplikasi sebelum app
  // dibuka, supaya tidak bergantung pada query pertama.
  try {
    await prepareDatabaseLocation();
  } catch (error) {
    debugPrint('Gagal menyiapkan lokasi database: $error');
  }

  // Dibaca sebelum runApp agar redirect onboarding bisa diputuskan sinkron.
  final prefs = await SharedPreferences.getInstance();
  final onboardingSeen = prefs.getBool(onboardingSeenKey) ?? false;

  runApp(
    ProviderScope(
      overrides: [
        initialOnboardingSeenProvider.overrideWithValue(onboardingSeen),
      ],
      child: const PriVisApp(),
    ),
  );
}

class PriVisApp extends ConsumerWidget {
  const PriVisApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'PriVis Track',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
      // Ctrl+K / Cmd+K membuka pencarian global dari halaman mana pun.
      builder: (context, child) => CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyK, control: true): () =>
              context.pushNamed(AppRoutes.search),
          const SingleActivator(LogicalKeyboardKey.keyK, meta: true): () =>
              context.pushNamed(AppRoutes.search),
        },
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
