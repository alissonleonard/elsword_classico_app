// coverage:ignore-start
import 'package:elsword_classico_app/themes/app_radius.dart';
import 'package:elsword_classico_app/themes/theme_color.dart';
import 'package:flutter/material.dart';

ThemeData defaultTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.fromSeed(
    seedColor: ThemeColor.dourado,
    brightness: Brightness.dark,
    primary: ThemeColor.dourado,
    surface: ThemeColor.superficie,
  ),
  scaffoldBackgroundColor: ThemeColor.fundo,
  appBarTheme: const AppBarTheme(
    backgroundColor: ThemeColor.fundo,
    foregroundColor: ThemeColor.texto,
    scrolledUnderElevation: 0,
    elevation: 0,
  ),
  cardTheme: CardTheme(
    elevation: 4,
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
  ),
  tabBarTheme: const TabBarTheme(
    labelColor: ThemeColor.dourado,
    unselectedLabelColor: ThemeColor.textoSecundario,
    indicatorColor: ThemeColor.dourado,
    dividerColor: Colors.white12,
    tabAlignment: TabAlignment.start,
  ),
  textTheme: const TextTheme(
    headlineMedium: TextStyle(fontSize: 28.0, fontWeight: FontWeight.bold, letterSpacing: 0.5),
    titleMedium: TextStyle(fontSize: 18.0, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontSize: 16.0, fontWeight: FontWeight.w400),
    bodyMedium: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w400),
    labelLarge: TextStyle(fontSize: 14.0, fontWeight: FontWeight.w600, letterSpacing: 1.2),
    labelSmall: TextStyle(fontSize: 11.0, fontWeight: FontWeight.w600, letterSpacing: 0.5),
  ),
);
// coverage:ignore-end
