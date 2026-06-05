// lib/models/mental_state.dart
import 'package:flutter/material.dart';

/// Represents the user's current cognitive/mental state.
/// Drives UI adaptation per HCI principle of adaptive interfaces.
enum MentalState { overwhelmed, balanced, focused, energized }

extension MentalStateExt on MentalState {
  String get label {
    switch (this) {
      case MentalState.overwhelmed:
        return 'Overwhelmed';
      case MentalState.balanced:
        return 'Balanced';
      case MentalState.focused:
        return 'Focused';
      case MentalState.energized:
        return 'Energized';
    }
  }

  String get emoji {
    switch (this) {
      case MentalState.overwhelmed:
        return '😮‍💨';
      case MentalState.balanced:
        return '😌';
      case MentalState.focused:
        return '🎯';
      case MentalState.energized:
        return '⚡';
    }
  }

  String get hint {
    switch (this) {
      case MentalState.overwhelmed:
        return 'Showing only essentials. You\'ve got this.';
      case MentalState.balanced:
        return 'A steady pace. All tasks visible.';
      case MentalState.focused:
        return 'Deep work mode. Minimal distractions.';
      case MentalState.energized:
        return 'High capacity. Full detail unlocked.';
    }
  }

  /// HCI: Progressive disclosure — fewer elements when overwhelmed
  int get maxVisibleTasks {
    switch (this) {
      case MentalState.overwhelmed:
        return 3;
      case MentalState.balanced:
        return 7;
      case MentalState.focused:
        return 5;
      case MentalState.energized:
        return 20;
    }
  }

  /// HCI: Fitts's Law — larger targets when overwhelmed
  double get taskCardHeight {
    switch (this) {
      case MentalState.overwhelmed:
        return 92;
      case MentalState.balanced:
        return 100;
      case MentalState.focused:
        return 84;
      case MentalState.energized:
        return 96;
    }
  }

  /// HCI: Reduce information density when overwhelmed
  bool get showDescription {
    switch (this) {
      case MentalState.overwhelmed:
        return false;
      case MentalState.balanced:
        return true;
      case MentalState.focused:
        return false;
      case MentalState.energized:
        return true;
    }
  }

  bool get showTags {
    switch (this) {
      case MentalState.overwhelmed:
        return false;
      case MentalState.balanced:
        return true;
      case MentalState.focused:
        return true;
      case MentalState.energized:
        return true;
    }
  }

  Color get accentColor {
    switch (this) {
      case MentalState.overwhelmed:
        return const Color(0xFFF9A8D4); // soft rose
      case MentalState.balanced:
        return const Color(0xFF93C5FD); // sky blue
      case MentalState.focused:
        return const Color(0xFFA78BFA); // violet
      case MentalState.energized:
        return const Color(0xFF6EE7B7); // emerald
    }
  }

  Color get backgroundGradientStart {
    switch (this) {
      case MentalState.overwhelmed:
        return const Color(0xFF1A1025);
      case MentalState.balanced:
        return const Color(0xFF0F1729);
      case MentalState.focused:
        return const Color(0xFF12102A);
      case MentalState.energized:
        return const Color(0xFF0D1F1A);
    }
  }

  Color get backgroundGradientEnd {
    switch (this) {
      case MentalState.overwhelmed:
        return const Color(0xFF2D1832);
      case MentalState.balanced:
        return const Color(0xFF1A2340);
      case MentalState.focused:
        return const Color(0xFF1C1535);
      case MentalState.energized:
        return const Color(0xFF122B22);
    }
  }
}
