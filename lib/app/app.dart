import 'package:dial_in/app/config/flavor.dart';
import 'package:dial_in/app/router.dart';
import 'package:dial_in/app/state/app_settings.dart';
import 'package:dial_in/app/style_settings.dart';
import 'package:dial_in/core/theme/dial_in_theme.dart';
import 'package:dial_in/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DialInApp extends ConsumerWidget {
  const DialInApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final depth = ref.watch(surfaceDepthSettingProvider);
    // Loads the saved switch so the wheel and the guide respect it.
    ref.watch(hapticsOnProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: DialInTheme.light(depth: depth),
      routerConfig: ref.watch(routerProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // English only for now (CLAUDE.md §17); the German strings stay in
      // app_de.arb for later.
      supportedLocales: const [Locale('en')],
      builder: (context, child) => Flavor.current.isDev
          ? Banner(
              message: 'DEV',
              location: BannerLocation.topEnd,
              color: const Color(0xFF1D1A17),
              child: child,
            )
          : child!,
    );
  }
}
