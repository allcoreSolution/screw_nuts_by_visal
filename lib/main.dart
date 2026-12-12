import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/sound_service.dart';
import 'state/game_store.dart';
import 'theme/app_theme.dart';
import 'theme/theme_pack.dart';
import 'ui/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final store = GameStore();
  // Pre-cache all 11 sound assets & configure multi-sound AudioContext before first tap
  await SoundService.instance.init();
  // Real ads / purchases plug in here, e.g.:
  //   AdService.instance = AdMobAdService();
  //   PurchaseService.instance = StorePurchaseService();
  runApp(OnScrewNutsApp(store: store));
}

class OnScrewNutsApp extends StatelessWidget {
  final GameStore store;

  const OnScrewNutsApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    // Rebuilds only when the theme changes, so the whole app re-colours live.
    return ValueListenableBuilder<ThemePack>(
      valueListenable: ThemeRegistry.notifier,
      builder: (context, _, _) {
        return MaterialApp(
          title: 'OnScrewNuts',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.buildTheme(),
          home: SplashScreen(store: store),
        );
      },
    );
  }
}
