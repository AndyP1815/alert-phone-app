
import 'package:flutter/material.dart';
import 'dart:ui' show FontVariation;

class AppTypography {
  AppTypography._();

  // Headlines: Newsreader
  static const String headlineFont = 'Newsreader';

  // Body and UI: Plus Jakarta Sans
  static const String bodyFont = 'PlusJakartaSans';

  static const TextTheme textTheme = TextTheme(

    // Main article headlines
    headlineLarge: TextStyle(
      fontFamily: headlineFont,
      fontSize: 32,
      fontWeight: FontWeight.w600,
      height: 1.2,
      letterSpacing: -0.2,
      fontVariations: [
        FontVariation('wght', 600),
        FontVariation('opsz', 32),
      ],
    ),

    headlineMedium: TextStyle(
      fontFamily: headlineFont,
      fontSize: 28,
      fontWeight: FontWeight.w600,
      height: 1.21,
      letterSpacing: -0.2,
      fontVariations: [
        FontVariation('wght', 600),
        FontVariation('opsz', 28),
      ],
    ),

    // Feed card headlines
    titleLarge: TextStyle(
      fontFamily: headlineFont,
      fontSize: 22,
      fontWeight: FontWeight.w600,
      height: 1.25,
      fontVariations: [
        FontVariation('wght', 600),
        FontVariation('opsz', 22),
      ],
    ),

    titleMedium: TextStyle(
      fontFamily: headlineFont,
      fontSize: 20,
      fontWeight: FontWeight.w500,
      height: 1.3,
      fontVariations: [
        FontVariation('wght', 500),
        FontVariation('opsz', 20),
      ],
    ),

    // Article body
    bodyLarge: TextStyle(
      fontFamily: bodyFont,
      fontSize: 17,
      fontWeight: FontWeight.w400,
      height: 1.58,
      fontVariations: [
        FontVariation('wght', 400),
      ],
    ),

    bodyMedium: TextStyle(
      fontFamily: bodyFont,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.5,
      fontVariations: [
        FontVariation('wght', 400),
      ],
    ),

    // Metadata and timestamps
    bodySmall: TextStyle(
      fontFamily: bodyFont,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.4,
      fontVariations: [
        FontVariation('wght', 400),
      ],
    ),

    // Categories and labels
    labelSmall: TextStyle(
      fontFamily: bodyFont,
      fontSize: 11,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.8,
      height: 1.45,
      fontVariations: [
        FontVariation('wght', 600),
      ],
    ),
  );
}

