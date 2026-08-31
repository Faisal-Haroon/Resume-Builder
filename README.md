# AI Resume Builder

An intelligent, cross-platform resume builder application developed using Flutter, integrating Google's Gemini AI to assist users in creating professional and impactful resumes effortlessly.

## 🚀 Features

- **AI-Powered Content Generation:** Leverage Google Gemini API to generate professional summaries, experience descriptions, and skill suggestions.
- **Firebase Authentication:** Secure user sign-up and login utilizing Firebase Auth.
- **Cloud Storage (Firestore):** Seamlessly save, edit, and retrieve user profiles and resume data in real-time.
- **PDF Export:** Generate high-quality PDF versions of your resume using the `pdf` and `printing` packages.
- **Secure Configuration:** API keys and sensitive data are managed securely via `.env` files.
- **Cross-Platform Support:** Fully optimized for Android, iOS, and Web.

## 🛠️ Technology Stack

- **Frontend:** [Flutter](https://flutter.dev/) & Dart
- **Backend/Database:** [Firebase](https://firebase.google.com/) (Auth, Firestore)
- **AI Integration:** [Google Generative AI](https://pub.dev/packages/google_generative_ai) (Gemini API)
- **PDF Generation:** [pdf](https://pub.dev/packages/pdf), [printing](https://pub.dev/packages/printing)
- **Environment Management:** [flutter_dotenv](https://pub.dev/packages/flutter_dotenv)

## 📋 Prerequisites

Before running the project, ensure you have the following installed:

- Flutter SDK (v3.11.4 or higher)
- Dart SDK
- Firebase CLI (for backend setup)
- A valid Google Gemini API Key

## ⚙️ Setup & Installation

1. **Clone the repository:**
   ```bash
   git clone <repository_url>
   cd resume_builder
   ```

2. **Install Dependencies:**
   ```bash
   flutter pub get
   ```

3. **Environment Configuration:**
   Create a `.env` file in the root directory and add your Gemini API key:
   ```env
   GEMINI_API_KEY=your_gemini_api_key_here
   ```

4. **Firebase Setup:**
   Ensure you have configured Firebase for the project. Run the `flutterfire configure` command and follow the prompts to generate `firebase_options.dart`.

5. **Run the Application:**
   ```bash
   flutter run
   ```

## 📂 Project Structure

- `lib/models/` - Data models for Resume, User, etc.
- `lib/screens/` - UI screens (Home, Builder, Profile, etc.)
- `lib/services/` - External integrations (Firebase, Gemini API, PDF generation)
- `lib/widgets/` - Reusable UI components

## 🛡️ Security

Sensitive keys are kept out of source control. The `.env` file is included in `.gitignore` to prevent accidental exposure of your API credentials.

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the issues page.

---