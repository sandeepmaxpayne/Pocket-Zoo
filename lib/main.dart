import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';
import 'services/local_storage.dart';
import 'services/voice_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Cap Flutter decoded bitmap cache to stay well under Play P90 memory limits
  PaintingBinding.instance.imageCache.maximumSize = 48;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 16 << 20; // 16 MB
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const PocketZooApp());
}

class PocketZooApp extends StatefulWidget {
  const PocketZooApp({super.key});

  @override
  State<PocketZooApp> createState() => _PocketZooAppState();
}

class _PocketZooAppState extends State<PocketZooApp>
    with WidgetsBindingObserver {
  bool _largeText = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadTextScale();
  }

  Future<void> _loadTextScale() async {
    final settings = await LocalStorageService.instance.getSettings();
    if (!mounted) return;
    setState(() => _largeText = settings.largeText);
  }

  @override
  void dispose() {
    VoiceService.instance.stop();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didHaveMemoryPressure() {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden || state == AppLifecycleState.paused) {
      VoiceService.instance.stop();
      PaintingBinding.instance.imageCache.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2EC4B6),
      brightness: Brightness.dark,
      surface: const Color(0xFF081F1C),
      primary: const Color(0xFFF4B942),
      secondary: const Color(0xFF2EC4B6),
      tertiary: const Color(0xFFE76F51),
    );

    return MaterialApp(
      title: 'Pocket Zoo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFF081F1C),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          foregroundColor: Colors.white,
        ),
      ),
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final scaler = _largeText ? const TextScaler.linear(1.14) : mq.textScaler;
        return MediaQuery(
          data: mq.copyWith(textScaler: scaler),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HomeScreen(
        largeText: _largeText,
        onLargeTextChanged: (v) => setState(() => _largeText = v),
      ),
    );
  }
}
