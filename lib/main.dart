import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/setup_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const HafizaOyunuApp());
}

class HafizaOyunuApp extends StatelessWidget {
  const HafizaOyunuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hafıza Düellosu',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const SetupScreen(),
    );
  }
}
