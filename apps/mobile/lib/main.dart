import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/constants/r7_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/r7_theme.dart';
import 'features/auth/providers/auth_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Optional safe Supabase initialization — never crashes when keys are omitted locally.
  if (R7Config.hasSupabaseConfig) {
    try {
      await Supabase.initialize(
        url: R7Config.supabaseUrl,
        publishableKey: R7Config.supabaseAnonKey,
      );
    } catch (_) {
      // Continue in API / local-session mode if Supabase is unreachable or unconfigured.
    }
  }

  runApp(
    const ProviderScope(
      child: R7BurgerApp(),
    ),
  );
}

class R7BurgerApp extends ConsumerWidget {
  const R7BurgerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(authProvider.select((s) => s.themeMode));

    return MaterialApp.router(
      title: 'R7 Burger & Maxecani',
      debugShowCheckedModeBanner: false,
      theme: R7Theme.light(),
      darkTheme: R7Theme.dark(),
      themeMode: themeMode,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
