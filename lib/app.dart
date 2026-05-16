import 'package:flutter/material.dart';

import 'features/world_event/world_event_screen.dart';

class AetherApp extends StatelessWidget {
  const AetherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Project Aether',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF07111A),
        textTheme: Theme.of(context).textTheme.apply(
          bodyColor: const Color(0xFFF2F7FA),
          displayColor: const Color(0xFFF2F7FA),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF091923),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
        useMaterial3: true,
      ),
      home: const WorldEventScreen(),
    );
  }
}
