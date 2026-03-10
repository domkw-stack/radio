import 'package:flutter/material.dart';
import 'package:audio_service/audio_service.dart';
import 'package:provider/provider.dart';
import 'package:home_widget/home_widget.dart';

import 'services/audio_handler.dart';
import 'providers/radio_provider.dart';
import 'screens/home_screen.dart';

late RadioAudioHandler _audioHandler;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  _audioHandler = await AudioService.init(
    builder: () => RadioAudioHandler(),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.example.radio_app.channel.audio',
      androidNotificationChannelName: 'Radio Playback',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: false,
      androidNotificationIcon: 'drawable/ic_radio_notification',
    ),
  );

  HomeWidget.setAppGroupId('group.com.example.radio_app');
  HomeWidget.registerBackgroundCallback(backgroundCallback);

  runApp(
    ChangeNotifierProvider(
      create: (_) => RadioProvider(_audioHandler),
      child: const RadioApp(),
    ),
  );
}

@pragma('vm:entry-point')
Future<void> backgroundCallback(Uri? uri) async {
  if (uri?.host == 'play') {
    await _audioHandler.play();
  } else if (uri?.host == 'pause') {
    await _audioHandler.pause();
  } else if (uri?.host == 'stop') {
    await _audioHandler.stop();
  }
}

class RadioApp extends StatelessWidget {
  const RadioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Radio Live',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
