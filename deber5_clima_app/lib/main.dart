import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/clima_provider.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ClimaProvider()..cargarFavoritos(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Deber 5 - Clima',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
