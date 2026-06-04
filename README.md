# 🗑️ Waste Tracker IoT

Smart Bin Monitoring System built with Flutter + ThingSpeak

## 📱 Features
- Real-time bin fill level monitoring via IoT sensors
- Live ThingSpeak data integration
- Color-coded bin status (Full / Filling / Empty)
- Campus map with bin locations
- Analytics with weekly/monthly charts
- Push notification alerts
- Role-based login (Admin / Collector)

## 🛠️ Tech Stack
| Layer | Technology |
|-------|-----------|
| Frontend | Flutter (Dart) |
| State Management | Provider |
| IoT Data | ThingSpeak API |
| Hardware | ESP32 + HC-SR04 |
| Simulator | Wokwi |
| Charts | fl_chart |

## 📸 Screens
- Splash → Login → Dashboard → Bin Detail
- Map → Analytics → Notifications → Settings

## 🚀 Setup
1. Clone the repo
2. Run `flutter pub get`
3. Add your ThingSpeak API keys in `lib/services/thingspeak_service.dart`
4. Run `flutter run`

## 👨‍💻 Demo Credentials
- Admin: admin@waste.com / admin123
- Collector: collector@waste.com / collect123