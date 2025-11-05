# 🚀 ForeSight Weather App

ForeSight is a modern, cross-platform mobile weather application built using Flutter. It provides real-time, personalized weather forecasts with dynamic theme options and uses Firebase for secure user management and authentication.

## ✨ Features

* **Secure Authentication:** User sign-up, login, and password reset/update secured via **Firebase Authentication**.
* **Persistent Data:** User preferences (last selected city, theme, units) and profile data are permanently saved locally and via Firebase.
* **Dynamic Weather Data:** Real-time current conditions, hourly, and 7-day forecast data fetched from the **WeatherAPI**.
* **Customizable Theming:** Seamless switching between Dark Mode (deep blue/gray) and Light Mode (vibrant blue/white) with persistent user selection.
* **Dynamic Units:** Users can select their preferred units for Temperature (°C/°F/K), Wind speed, and Pressure, with automatic conversion applied to all displayed data.
* **Local Search & Favorites:** Users can search for cities and mark favorites, with the last selected city persisting across sessions.

## 🛠️ Technologies Used

* **Framework:** Flutter
* **Language:** Dart
* **Backend & Services:** Firebase Authentication (for Auth), SharedPreferences (for Local Storage), **WeatherAPI** (for Forecast Data)
* **Styling:** Custom theme management, Google Fonts (Montserrat).

## 📥 Getting Started

### Prerequisites

* Flutter SDK (Stable Channel)
* Android Studio / VS Code
* A Firebase Project with **Email/Password** Authentication enabled.
* A **WeatherAPI Key**.

### Installation

1.  **Clone the Repository:**
    ```bash
    git clone [Your Repository URL]
    cd foresight_app
    ```
2.  **Install Dependencies:**
    ```bash
    flutter pub get
    ```
3.  **Configure Firebase:**
    * Place your **`google-services.json`** file in `android/app/`.
    * Run `flutterfire configure`. (Make sure your Android package name matches the one registered in Firebase.)
4.  **Set API Key:**
    * Open `lib/services/weather_service.dart` and update the `_apiKey` variable with your **WeatherAPI Key**.

### Run the App

### 📦 Building an APK (Android)
To create a release-ready APK file:

Bash

flutter build apk --release
The final file will be located at build/app/outputs/flutter-apk/app-release.apk.

### 📞 Contact
Developed by Uğur Yalın.

Email: yalinugur00@gmail.com

GitHub: https://github.com/uguryalin

LinkedIn: Uğur Yalın Profile
```bash
flutter run
