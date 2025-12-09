import 'package:chatgpt_app_ui/screens/splash_screen.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import 'package:chatgpt_app_ui/providers/chat_provider.dart';
import 'package:chatgpt_app_ui/providers/voice_provider.dart';
import 'package:chatgpt_app_ui/providers/gesture_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Hive.initFlutter();
  await Hive.openBox('chat_history');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => VoiceProvider()),
        ChangeNotifierProvider(create: (_) => GestureProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const SafeArea(child: SplashScreen()),
    );
  }
}
