# 🪷 Lotusmind
<p align="center">
  <img src="logo.jpeg" alt="Logo">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-%2302569B.svg?style=for-the-badge&logo=Flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
  <img src="https://img.shields.io/badge/Material_3-7F52FF?style=for-the-badge&logo=material-design&logoColor=white" alt="Material 3" />
  <img src="https://img.shields.io/badge/NVIDIA_AI-76B900?style=for-the-badge&logo=nvidia&logoColor=white" alt="NVIDIA AI" />
  <img src="https://img.shields.io/badge/Privacy-First-008080?style=for-the-badge" alt="Privacy-First" />
</p>

> **Lotusmind** is an all-in-one, token-efficient AI study assistant and holistic student wellbeing platform built with Flutter. Designed for high school and university students, Lotusmind seamlessly combines intelligent study tools—such as PDF note analysis, automated quiz generation, interactive diagramming, and Pomodoro focus timers—with empathetic mental health journaling, mood tracking, distress detection, and 24/7 crisis support resources.

---

## 🌟 Key Features

### 🤖 1. AI-Powered Study Assistant (`ChatPage`)
* **Token-Efficient LLM Integration:** Powered by NVIDIA's high-speed MiniMax LLM API (`minimax-m3.1-flash`) tuned for concise, direct, and cost-effective study responses.
* **Document & PDF Analysis:** Upload and extract text directly from PDFs (via Syncfusion PDF Parser) or images for instant summaries and context-aware Q&A.
* **Dynamic Mermaid.js & Chart Diagrams:** Renders embedded visual flowcharts, graphs, and mindmaps directly within chat messages (`mermaid` and `chart` blocks).
* **Automated Interactive Quiz Generation:** Automatically parses AI response payloads into interactive, multiple-choice quizzes with instant scoring and question navigation.

### 📚 2. Smart Flashcard Decks (`FlashcardsPage`)
* Create, manage, and group custom flashcard decks by subject or topic.
* Flip-card review mode with persistent local storage.

### ⏱️ 3. Focus Suite, Audio & Progress (`TimerAudioPage`)
* **Study Timer & Stopwatch:** Built-in Pomodoro timer with customizable focus intervals.
* **Ambient Audio Record Player:** Built-in Lo-Fi and ambient focus sound player powered by `audioplayers` for immersive study environments.
* **Focus Analytics:** Track daily focus session durations, target achievements, and study habits visually.

### 🧘 4. Reflections & Emotional Wellbeing (`ReflectionsPage` & `WellbeingHubPage`)
* **Daily Mood Tracker:** Log daily emotional states on a 5-point scale with visual icons.
* **AI Reflection Coach:** Generates empathetic, supportive guidance tailored to your journal entries.
* **Safety & Crisis Support:** Built-in distress detection algorithms detect crisis patterns and automatically display immediate 24/7 helpline cards (e.g., Tele-MANAS, KIRAN).
* **Pattern Ledger:** Visual mood history and long-term wellbeing trend analysis.

### 📅 5. Study Calendar & Focus Blocker (`GlobalCalendarPage` & `AppBlockerPage`)
* **Global Calendar:** Schedule study sessions, set deadlines, and track subject progress.
* **App Blocker:** Toggle Focus Mode to block distracting apps (e.g., WhatsApp, Instagram, YouTube, Discord, TikTok) during study hours.

### 🔒 6. Local-First Privacy Center (`PrivacyCenterPage`)
* **Data Sovereignty:** All personal journals, study logs, and flashcards remain strictly stored on the user's local device via `SharedPreferences`.
* **Export & Purge:** Instant full-JSON export of all user data and one-click permanent data wipe capability.

---

## 🏗️ Tech Stack & Architecture

* **Framework:** [Flutter SDK](https://flutter.dev) (Dart `^3.13.5`)
* **Design System:** Material 3 with Dynamic Light/Dark Theme Support (`ThemeMode.system`)
* **AI Provider:** NVIDIA Integrated Inference API (`minimaxai/minimax-m3.1-flash`)
* **PDF & File Processing:** `syncfusion_flutter_pdf`, `file_picker`
* **Markdown & WebView:** `flutter_markdown`, `webview_flutter` (Cross-platform WebView renderer for Web, Android, iOS)
* **Audio Engine:** `audioplayers`
* **Local Persistence:** `shared_preferences`

---

## 📁 Project Structure

```text
lib/
├── main.dart                  # Application entry point, AI Chat Assistant & Home Navigation Shell
├── app_blocker.dart           # Focus mode app blocker configuration
├── flashcards.dart            # Flashcard deck manager and review interface
├── global_calendar.dart       # Task scheduling and study progress calendar
├── mermaid_view.dart          # Cross-platform Mermaid diagram renderer export
├── mermaid_view_mobile.dart   # Mobile (WebView) implementation for Mermaid diagrams
├── mermaid_view_stub.dart     # Stub implementation for non-supported targets
├── mermaid_view_web.dart      # Web-native implementation for Mermaid diagrams
├── pattern_ledger.dart        # Mood trend analysis & reflection analytics
├── privacy_center.dart        # Local data export & deletion settings
├── quiz_page.dart             # Dynamic multiple-choice quiz runner
├── reflections.dart           # Emotional journaling, AI coach & crisis detection algorithms
├── safety_banner.dart         # Contextual crisis safety banner widget
├── timer_audio.dart           # Pomodoro timer, study progress charts & ambient record player
└── wellbeing_hub.dart         # 24/7 mental health resources and helpline information hub
```

---

## 🚀 Getting Started

### Prerequisites

Ensure you have the following installed on your machine:
* [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.13.5 or higher)
* [Dart SDK](https://dart.dev/get-dart)
* Android Studio / VS Code with Flutter extensions
* An active NVIDIA API Key (for LLM chat functionality)

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/lotus_mind_app.git
   cd lotus_mind_app
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure API Keys (Optional / Required for AI Chat):**
   Open `lib/main.dart` and configure your NVIDIA API Key:
   ```dart
   const kNvidiaApiKey = 'YOUR_NVIDIA_API_KEY_HERE';
   ```

4. **Run the Application:**
   ```bash
   # Run on connected device or emulator
   flutter run
   ```

---

## 🛡️ Privacy & Safety Disclaimer

* **Mental Health Disclaimer:** Lotusmind provides emotional wellbeing tools and self-reflection prompts. It is **not** a substitute for professional mental health advice, diagnosis, or treatment.
* **Crisis Safety:** If you or someone you know is in distress, please use the in-app **Human Support & Safety Hub** or immediately contact national crisis helplines such as Tele-MANAS (14416) or KIRAN (1800-599-0019).
* **Data Privacy:** Your reflection notes, mood ratings, and flashcards are stored locally on your device. Lotusmind does not send your personal journal entries to external databases.

---

## 📄 License

This project is licensed under the [MIT License](LICENSE).
