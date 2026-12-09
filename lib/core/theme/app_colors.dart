import 'package:flutter/material.dart';

/// Centralized color palette for the Powerdrive Learning application.
/// Combines modern edtech (Duolingo, Khan Academy) clarity with automotive precision.
abstract class AppColors {
  // Primary brand colors
  static const Color primary = Color(0xFF2563EB); // Vibrant Electric Royal Blue
  static const Color primaryDark = Color(0xFF1D4ED8); // Deep Blue
  static const Color primaryNavy = Color(0xFF0F172A); // Sleek Automotive Slate Navy
  static const Color primaryLight = Color(0xFF3B82F6); // Lighter accent blue
  static const Color primarySubtle = Color(0xFFEFF6FF); // Soft blue tint for active pills
  static const Color primaryGradientStart = Color(0xFF0F172A); // Deep cockpit hero start
  static const Color primaryGradientMid = Color(0xFF1E3A8A); // Mid indigo glow
  static const Color primaryGradientEnd = Color(0xFF2563EB); // Electric blue hero end

  // Rich Study & Gamification Gradients
  static const LinearGradient heroDarkGradient = LinearGradient(
    colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF2563EB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryActionGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emeraldGradient = LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient streakAmberGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFEA580C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Accent Colors
  static const Color accentTeal = Color(0xFF0D9488);
  static const Color accentCyan = Color(0xFF0284C7);
  static const Color accentPurple = Color(0xFF7C3AED);
  static const Color accentIndigo = Color(0xFF4F46E5);

  // Background and surface colors
  static const Color background = Color(0xFFF4F7FC); // Crisp cool studio backdrop
  static const Color surface = Color(0xFFFFFFFF); // Pure white card surface
  static const Color surfaceVariant = Color(0xFFF1F5F9); // Light cool gray fill
  static const Color surfaceSubtle = Color(0xFFF8FAFC);

  // Border and divider colors
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderSubtle = Color(0xFFF1F5F9);
  static const Color borderFocused = Color(0xFF3B82F6);
  static const Color divider = Color(0xFFE2E8F0);

  // Text colors
  static const Color textPrimary = Color(0xFF0F172A); // Dark Slate / Near Black
  static const Color textSecondary = Color(0xFF475569); // Slate Muted
  static const Color textMuted = Color(0xFF94A3B8); // Light Slate
  static const Color textInverse = Color(0xFFFFFFFF);

  // Leitner Box / Learning status colors
  // Box 0: New or not correct
  static const Color box0 = Color(0xFF0284C7); // Cyan / Sky Blue
  static const Color box0Background = Color(0xFFF0F9FF);
  static const Color box0Border = Color(0xFFBAE6FD);

  // Box 1 (Subject 1): 1x correct
  static const Color box1 = Color(0xFFF59E0B); // Amber / Gold
  static const Color box1Background = Color(0xFFFFFBEB);
  static const Color box1Border = Color(0xFFFDE68A);

  // Box 2 (Subject 2): Correct twice in a row
  static const Color box2 = Color(0xFFEA580C); // Warm Orange
  static const Color box2Background = Color(0xFFFFF7ED);
  static const Color box2Border = Color(0xFFFED7AA);

  // Box 3 (Subject 3): Ready for exam
  static const Color box3 = Color(0xFF10B981); // Emerald Green
  static const Color box3Background = Color(0xFFECFDF5);
  static const Color box3Border = Color(0xFFA7F3D0);

  // Semantic feedback colors
  static const Color success = Color(0xFF10B981);
  static const Color successSubtle = Color(0xFFECFDF5);
  static const Color successBorder = Color(0xFFA7F3D0);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSubtle = Color(0xFFFFFBEB);
  static const Color warningBorder = Color(0xFFFDE68A);

  static const Color error = Color(0xFFEF4444);
  static const Color errorSubtle = Color(0xFFFEF2F2);
  static const Color errorBorder = Color(0xFFFECACA);

  static const Color info = Color(0xFF3B82F6);
  static const Color infoSubtle = Color(0xFFEFF6FF);

  // Logout / Destructive action
  static const Color logout = Color(0xFFEF4444);
  static const Color logoutBackground = Color(0xFFFEF2F2);
}
