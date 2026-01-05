import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodels/nback_viewmodel.dart';
import 'views/screens/home_screen.dart';
import 'views/screens/game_screen.dart';
import 'views/screens/settings_screen.dart';

void main() {
  runApp(const NBackApp());
}

class NBackApp extends StatelessWidget {
  const NBackApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue, // base theme = blue
        brightness: Brightness.light,
      ),
      useMaterial3: true,
    );

    return ChangeNotifierProvider(
      create: (_) => NBackViewModel(),
      child: MaterialApp(
        title: 'N-Back Trainer',
        debugShowCheckedModeBanner: false,
        theme: base.copyWith(
          // 🔹 Screen background light grey
          scaffoldBackgroundColor: Colors.grey[200],

          // 🔹 All normal text blue by default
          textTheme: base.textTheme.apply(
            bodyColor: Colors.blue,
            displayColor: Colors.blue,
          ),

          // 🔹 Elevated buttons blue, text white
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),

          // 🔹 Filled buttons blue, text white
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),

          // 🔹 Text buttons use blue text
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: Colors.blue,
            ),
          ),
        ),
        home: const HomeScreen(),
        routes: {
          GameScreen.routeName: (_) => const GameScreen(),
          SettingsScreen.routeName: (_) => const SettingsScreen(),
        },
      ),
    );
  }
}
