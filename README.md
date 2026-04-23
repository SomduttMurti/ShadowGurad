# Shadow Guard 🛡️

Shadow Guard is an intelligent, proactive anti-theft mobile application built with Flutter. Unlike conventional security measures that only block access, Shadow Guard collects forensic evidence—including intruder photos and GPS coordinates—during failed login attempts and immediately alerts the device owner via email.

## 🚀 Features

*   **Intelligent Login Monitoring**: Detects failed password attempts in real-time.
*   **Intruder Capture**: Automatically triggers the front camera to photograph the unauthorized user.
*   **GPS Tracking**: Retrieves precise latitude and longitude coordinates during the security breach.
*   **Instant Email Alerts**: Dispatches an email containing the timestamp, location, and intruder photo to the registered owner.
*   **Incident Logging**: Maintains a local history of all suspicious access attempts for later review.
*   **Permission-Aware Design**: Handles camera and location permissions securely.

## 🛠️ Technology Stack

*   **Framework**: [Flutter](https://flutter.dev/) (Dart)
*   **Geolocation**: `geolocator` plugin
*   **Camera**: `camera` plugin
*   **Email Services**: SMTP-based integration
*   **Local Storage**: Shared Preferences / File System

## 📸 How it Works

1.  **Detection**: The app monitors the login interface for incorrect credentials.
2.  **Evidence Collection**: Upon failure, the app silently captures a photo and fetches the GPS location.
3.  **Notification**: An alert is generated and sent to the owner's pre-configured email.
4.  **Logging**: The event is saved to the local database for forensic review.

## 📦 Installation & Setup

### Prerequisites
*   Flutter SDK installed
*   Android Studio / VS Code
*   A physical Android device (for camera and GPS testing)

### Setup Steps
1.  **Clone the repository**:
    ```bash
    git clone https://github.com/your-username/shadowguard.git
    cd shadowguard
    ```
2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```
3.  **Configure Firebase/Services**:
    *   Add your `google-services.json` to `android/app/`.
    *   (Optional) Configure your SMTP settings for email alerts in the source code.
4.  **Run the app**:
    ```bash
    flutter run
    ```

## 🛡️ Security & Privacy
This project is designed for educational and personal security purposes. Users must grant Camera and Location permissions for the application to function correctly. Ensure you comply with local privacy laws regarding image capture.

## 📈 Future Scope
*   Biometric (Face/Fingerprint) authentication integration.
*   Cloud synchronization for logs.
*   Stealth mode and tamper resistance.
*   Remote device lock/wipe capabilities.

## 📄 License
This project is licensed under the MIT License - see the LICENSE file for details.
