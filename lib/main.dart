import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/splash_screen.dart';
import 'services/game_sound_service.dart';
import 'services/rewarded_ad_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load AdMob IDs from `.env` (gitignored asset). Missing → demo ads.
  // AdConfig still forces Google sample units until useTestAds is flipped.
  try {
    await dotenv.load(fileName: '.env', isOptional: true);
  } catch (error) {
    debugPrint('No .env loaded ($error). Using AdMob demo IDs.');
  }
  await StorageService.ensureAudioDefaultsEnabled();
  await RewardedAdService.configure();
  await GameSoundService.init();
  // Start looping BGM (ON by default; Settings can turn it off).
  // ignore: unawaited_futures
  GameSoundService.startMusic(forceRestart: true);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Retry after first frame — some devices ignore audio until the UI is up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      GameSoundService.startMusic();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      GameSoundService.startMusic();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      // Keep Settings preference; stop playback when backgrounded / exiting.
      GameSoundService.stopMusic();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Memory Cards: Kids',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Light playground theme so dialogs/snackbars keep readable dark text
        // on cream panels (dark ColorScheme was washing out popup copy).
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF59E0B),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF8E1),
        dialogTheme: const DialogThemeData(
          backgroundColor: Color(0xFFFFF8E1),
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
          contentTextStyle: TextStyle(
            color: Color(0xFF4E342E),
            fontWeight: FontWeight.w700,
            fontSize: 16,
            height: 1.4,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            foregroundColor: const Color(0xFF422006),
            backgroundColor: const Color(0xFFFBBF24),
            elevation: 0,
            textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFF9A3412),
            side: const BorderSide(color: Color(0xFFFBBF24), width: 2),
            backgroundColor: const Color(0xFFFFFFF8),
            textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF9A3412),
            textStyle: const TextStyle(fontWeight: FontWeight.w900),
          ),
        ),
        useMaterial3: true,
        fontFamily: 'sans-serif',
      ),
      home: const SplashScreen(),
    );
  }
}
