import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/constants/feature_flags.dart';
import 'core/l10n/app_localizations.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/session_manager.dart';
import 'core/widgets/splash_screen.dart';
import 'features/grid/presentation/pages/grid_page.dart';
import 'features/onboarding/data/user_providers.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configurar orientação (Portrait apenas)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configurar barra de status
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppTheme.backgroundColor,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Iniciar sessão (se logging habilitado)
  if (FeatureFlags.enableAccessLogging) {
    await SessionManager.instance.startSession();
  }

  if (FeatureFlags.debugMode) {
    debugPrint('[DEBUG] App iniciado em modo debug');
    debugPrint('[DEBUG] Session ID: ${SessionManager.instance.currentSessionId}');
  }

  runApp(
    const ProviderScope(
      child: MensureOTempoApp(),
    ),
  );
}

class MensureOTempoApp extends ConsumerWidget {
  const MensureOTempoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,

      // Configuração de Localização
      locale: const Locale('pt', 'BR'), // Padrão PT-BR
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Tela inicial: Splash Screen
      home: const SplashScreen(),

      // Rotas nomeadas
      routes: {
        '/startup': (context) => const AppStartup(),
      },
    );
  }
}

/// Widget que verifica se usuário já fez onboarding
class AppStartup extends ConsumerWidget {
  const AppStartup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userNotifierProvider);

    return userAsync.when(
      data: (user) {
        // Se já tem usuário, vai direto pro grid
        if (user != null) {
          return const GridPage();
        }
        // Se não tem, vai pro onboarding
        return const OnboardingPage();
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (_, __) => const OnboardingPage(),
    );
  }
}
