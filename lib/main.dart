import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme.dart';
import 'core/ads_service.dart';
import 'features/game/presentation/screens/game_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  await AdsService.init();

  runApp(const AhahahimiaApp());
}

class AhahahimiaApp extends StatelessWidget {
  const AhahahimiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ахахахимия',
      theme: AppTheme.darkTheme,
      debugShowCheckedModeBanner: false,
      home: const GameScreen(),
    );
  }
}