AutoCare AI - Arabic / English language update

This update adds an app-wide Arabic/English selector. The selected language is saved on the device and restored the next time the app opens.

Included:
- App-wide Arabic and English text for the available screens.
- Right-to-left layout in Arabic and left-to-right layout in English.
- Language selector on Login / Sign up and in Profile settings.
- Localized maintenance reminder notifications.
- Arabic month names in the expenses chart.
- AI Assistant follows the app language.

IMPORTANT:
The uploaded source archive did not include the Android platform folder. Keep the existing android/ folder in your current project. Copy the lib/ folder and pubspec.yaml from this update into your existing project, allowing files to be replaced. Do not delete your existing android/ folder or google-services.json.

Then run in the existing project folder:

flutter clean
flutter pub get
flutter run

Note: The exported PDF report currently keeps its English labels because the project does not include an Arabic PDF font. The in-app screens and reminder notifications support both languages.
