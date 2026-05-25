import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/navigation_wrapper.dart';
import 'core/providers/data_providers.dart';

void main() {
  runApp(
    const ProviderScope(
      child: SidekickApp(),
    ),
  );
}

class SidekickApp extends ConsumerWidget {
  const SidekickApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demoState = ref.watch(demoStateProvider);
    final language = demoState.profile.preferences.language;

    return MaterialApp(
      title: 'Sidekick Buddy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      locale: Locale(language),
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const NavigationWrapper(),
    );
  }
}
