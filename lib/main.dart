import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/repository.dart';
import 'theme/theme.dart';
import 'theme/tokens.dart';
import 'screens/onboarding_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const ProviderScope(child: BookieApp()));
}

/// Single swap point between mock and live data. When the FastAPI backend
/// lands, this returns an HttpBookieRepository and nothing else changes.
final repositoryProvider = Provider<BookieRepository>(
  (ref) => MockBookieRepository(),
);

final darkModeProvider = StateProvider<bool>((ref) => false);

class BookieApp extends ConsumerWidget {
  const BookieApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(darkModeProvider);
    final colors = dark ? BkColors.dark : BkColors.light;

    // Keep the status bar readable against whichever surface is behind it.
    SystemChrome.setSystemUIOverlayStyle(
      dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    );

    return BkTheme(
      colors: colors,
      child: MaterialApp(
        title: 'Bookie',
        debugShowCheckedModeBanner: false,
        theme: buildBkTheme(colors, dark ? Brightness.dark : Brightness.light),
        builder: (context, child) {
          // Honour the user's font-size preference, but cap it. Beyond ~1.15
          // the fixed-height fare rows and meta strings break their layout.
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(
              textScaler: mq.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 1.15,
              ),
            ),
            child: child!,
          );
        },
        home: const OnboardingScreen(),
      ),
    );
  }
}
