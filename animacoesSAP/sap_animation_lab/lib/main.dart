import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';

import 'lab/lab_home.dart';

void main() => runApp(const SapAnimationLabApp());

/// Permite arrastar listas/pageviews com o mouse (útil na web e desktop).
class LabScrollBehavior extends MaterialScrollBehavior {
  const LabScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.unknown,
      };
}

class SapAnimationLabApp extends StatelessWidget {
  const SapAnimationLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAP Animation Lab',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const LabScrollBehavior(),
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'SpaceGrotesk',
        scaffoldBackgroundColor: const Color(0xFF0B0B10),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF4D6D),
          secondary: Color(0xFF00F5D4),
        ),
        useMaterial3: true,
      ),
      home: const LabHome(),
    );
  }
}
