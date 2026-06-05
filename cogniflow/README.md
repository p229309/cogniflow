# CogniFlow 🧠

> **An HCI-forward Flutter app that adapts its UI to your cognitive state in real time.**

CogniFlow is a task manager built around Human-Computer Interaction research principles. Instead of a static interface, it dynamically adjusts every visual and interaction detail based on how you're feeling — reducing cognitive load when you're overwhelmed and unlocking full power when you're energized.

---

## ✨ HCI Principles in Action

| Principle | Implementation |
|---|---|
| **Progressive Disclosure** | Overwhelmed mode shows only 3 tasks; Energized shows all 20+ |
| **Fitts's Law** | FAB and tap targets grow larger when cognitive load is high |
| **Information Density Adaptation** | Descriptions and tags hide/show based on mental state |
| **Affective Computing** | UI color palette shifts with emotional tone |
| **Mental Model Alignment** | Cognitive weight (Light/Medium/Heavy) maps to real mental effort |
| **Momentum & Flow** | Overwhelmed mode surfaces light tasks first to build confidence |
| **Haptic Feedback** | Distinct haptic patterns for completing, adding, and selecting |
| **Gestural Shortcuts** | Swipe-to-delete follows standard mental models |

---

## 📱 Screenshots

```
┌─────────────────────────────┐
│  Good morning               │
│  CogniFlow              😮‍💨  │
│                             │
│  [😮‍💨] [😌] [🎯] [⚡]         │
│  ✨ Showing only essentials │
│                             │
│  ━━━━━━━━━░░░░ Moderate     │
│  ● 2 Light  ● 1 Medium      │
│                             │
│  YOUR TASKS     3 of 5      │
│  ┌─────────────────────┐   │
│  │ ○ │ Buy groceries   │   │
│  └─────────────────────┘   │
│  ┌─────────────────────┐   │
│  │ ○ │ Reply to emails │   │
│  └─────────────────────┘   │
│                             │
│  2 more tasks hidden        │
│                         (+) │
└─────────────────────────────┘
```

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK ≥ 3.0.0
- Dart ≥ 3.0.0
- Android Studio / Xcode for device simulation

### Installation

```bash
git clone https://github.com/YOUR_USERNAME/cogniflow.git
cd cogniflow
flutter pub get
flutter run
```

### Build for production

```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

---

## 🏗️ Architecture

```
lib/
├── main.dart                    # App entry point
├── models/
│   ├── task.dart                # Task entity with cognitive weight
│   └── mental_state.dart        # MentalState enum + UI adaptation logic
├── providers/
│   └── app_provider.dart        # ChangeNotifier state management
├── screens/
│   ├── home_screen.dart         # Main adaptive task view
│   └── insights_screen.dart     # Cognitive load analytics
├── widgets/
│   ├── adaptive_task_card.dart  # Task card that adapts to mental state
│   ├── mental_state_selector.dart # 4-state emotional picker
│   ├── cognitive_load_bar.dart  # Real-time load visualization
│   └── add_task_sheet.dart      # Bottom sheet to create tasks
└── theme/
    └── app_theme.dart           # Dark theme with Space Grotesk
```

**State Management:** Provider (lightweight, appropriate for this scope)  
**Persistence:** SharedPreferences (local JSON storage)  
**Design System:** Custom dark theme with semantic color tokens

---

## 🎨 Design Language

CogniFlow uses a deep-space dark palette with adaptive accent colors:

| Mental State | Accent | Meaning |
|---|---|---|
| Overwhelmed 😮‍💨 | Rose Pink `#F9A8D4` | Warmth, care, gentleness |
| Balanced 😌 | Sky Blue `#93C5FD` | Calm clarity |
| Focused 🎯 | Violet `#A78BFA` | Deep concentration |
| Energized ⚡ | Emerald `#6EE7B7` | Growth, momentum |

Typography: **Space Grotesk** — geometric, modern, highly legible at small sizes.

---

## 📦 Dependencies

```yaml
flutter_animate: ^4.5.0     # Declarative micro-animations
provider: ^6.1.1             # State management
fl_chart: ^0.66.2            # Cognitive load pie chart
google_fonts: ^6.1.0         # Space Grotesk typography
shared_preferences: ^2.2.2   # Local persistence
uuid: ^4.3.3                 # Task ID generation
haptic_feedback: ^0.5.1+1    # Tactile interaction
```

---

## 🔬 Research References

- **Sweller, J. (1988).** Cognitive load during problem solving. *Cognitive Science*.
- **Fitts, P. M. (1954).** The information capacity of the human motor system. *Journal of Experimental Psychology*.
- **Miller, G. A. (1956).** The magical number seven. *Psychological Review*. (Informs task-count limits)
- **Picard, R. W. (1997).** *Affective Computing.* MIT Press. (Emotional UI adaptation)
- **Nielsen, J. (1994).** Progressive disclosure. *Nielsen Norman Group*.

---

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch: `git checkout -b feature/your-feature`
3. Commit your changes: `git commit -m 'Add some feature'`
4. Push to the branch: `git push origin feature/your-feature`
5. Open a Pull Request

---

## 📄 License

MIT License — see [LICENSE](LICENSE) for details.

---

<p align="center">Built with ♥ and HCI research · Flutter × Dart</p>
