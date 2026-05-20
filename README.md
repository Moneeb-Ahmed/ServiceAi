<div align="center">
  <img src="assets/icon.png" alt="ServiceAI Logo" width="120" height="120">
  <h1>ServiceAI</h1>
  <p><strong>AI-Powered Home Services Booking App for Pakistan</strong></p>
</div>

---

## 📖 Overview

**ServiceAI** is a smart, fully-featured home services booking app built with **Flutter** and **Supabase**. It leverages AI to seamlessly parse user requests (both voice and text), match them with the best-ranked service providers (plumbers, electricians, cleaners, etc.), and manage the entire booking lifecycle. It features built-in support for Urdu voice commands with smart transliteration, making it highly accessible to the Pakistani market.

---

## ✨ Key Features

- 🎤 **Smart Voice & Text Booking:** Users can simply say *"Mujhe plumber chahiye abhi"* or type their request. The app supports Urdu-to-Roman English transliteration for high-accuracy local voice recognition.
- 🧠 **AI-Powered Parsing & Matching:** Edge functions intelligently parse user intent, identify the required service, and rank providers based on location, urgency, and past reviews.
- 📍 **Location-Aware Context:** Optimized for major Pakistani cities (Islamabad, Lahore, Karachi, Rawalpindi, Faisalabad, Multan).
- 📱 **WhatsApp Integration:** Instant booking confirmations and provider updates are sent seamlessly via WhatsApp.
- 🌓 **Adaptive Theming:** Beautiful, responsive UI with full Dark and Light mode support using custom theme providers.
- 🔐 **Robust Backend:** Powered by Supabase for secure authentication, real-time database updates, and serverless Edge Functions.

---

## 🛠 Tech Stack

**Frontend (App):**
- **Framework:** [Flutter](https://flutter.dev/) (SDK ^3.5.0)
- **State Management:** `provider`
- **UI & Animations:** `flutter_animate`, `lottie`, `google_fonts`, `cupertino_icons`
- **Device Integrations:** `speech_to_text`, `permission_handler`, `image_picker`

**Backend (BaaS):**
- **Platform:** [Supabase](https://supabase.com/) (`supabase_flutter`)
- **Services Used:** PostgreSQL Database, Authentication, Edge Functions (AI parsing, provider ranking, WhatsApp messaging).

---

## 📂 Project Structure

```text
lib/
├── config/        # Environment and API configurations
├── models/        # Data models (AgentLog, Booking, Provider, ParsedRequest, etc.)
├── providers/     # State management (BookingProvider)
├── screens/       # UI Screens (Home, Login, ProviderResults, AgentLogs, etc.)
├── services/      # Core logic (ApiService for Supabase Edge Functions, VoiceService)
├── theme/         # App styling, color palettes, and ThemeProvider
└── widgets/       # Reusable UI components (ProviderCard, VoiceInputButton, etc.)
```

---

## 🚀 Getting Started

Follow these steps to run the project locally.

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (^3.5.0 or higher)
- Android Studio / Xcode for emulators
- A Supabase project with configured Edge Functions

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/Moneeb-Ahmed/ServiceAi.git
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Environment:**
   Ensure your Supabase URL and Anon Key are correctly set up in `lib/main.dart` or your environment config file.

4. **Run the app:**
   ```bash
   flutter run
   ```

---

## 💡 How the AI Works

1. **Input:** The user taps the microphone and speaks in Urdu/English.
2. **Transliteration:** `VoiceService` processes the speech and converts Urdu script to Roman English for better API parsing.
3. **Intent Parsing:** `ApiService.parseRequest()` invokes the Supabase Edge Function to extract the `serviceType`, `location`, `urgency`, and specific user needs.
4. **Provider Ranking:** `ApiService.getProviders()` fetches and ranks top providers in the area based on the parsed data.
5. **Transparency:** All steps are logged and viewable in the `AgentLog` UI.

---

---
<div align="center">
  <i>Built with ❤️ using Flutter & Supabase</i>
</div>