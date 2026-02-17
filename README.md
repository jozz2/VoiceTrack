# 🏃 Sport Tracker – Flutter GPS App

Mobilná aplikácia pre iOS a Android s GPS trackingom a **hlasovými oznámeniami** v slovenčine.

---

## ✨ Funkcie

| Funkcia | Popis |
|---------|-------|
| 📍 GPS tracking | Presná poloha s filtrom šumu (min. 3 m pohyb) |
| 🔊 Hlasové oznámenia | Slovenský TTS (Text-to-Speech) |
| ⚡ Aktuálna rýchlosť | Real-time v km/h |
| 📈 Priemerná rýchlosť | Od štartu aktivity |
| 📏 Vzdialenosť | Automatické km/m prepínanie |
| ⏱ Tempo | min/km pre beh a cyklistiku |
| 🏔 Výška | Nadmorská výška v metroch |
| ⏰ Čas | Uplynulý čas aktivity |
| 🔔 Intervaly | Po X km alebo každých X minút |
| ⏸ Pauza / Pokračovanie | Pozastavenie bez straty dát |

---

## 📁 Štruktúra projektu

```
sport_tracker/
├── lib/
│   ├── main.dart                    # Entry point
│   ├── services/
│   │   ├── tracking_service.dart    # GPS logika, výpočty
│   │   ├── voice_service.dart       # TTS oznamovania
│   │   └── settings_service.dart    # Nastavenia (SharedPrefs)
│   ├── screens/
│   │   ├── home_screen.dart         # Hlavná obrazovka
│   │   └── settings_screen.dart     # Nastavenia
│   └── widgets/
│       ├── stat_card.dart           # Karta so štatistikou
│       └── control_buttons.dart     # Štart/Pauza/Stop
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml      # Android oprávnenia
└── pubspec.yaml                     # Závislosti
```

---

## 🚀 Inštalácia a spustenie

### Požiadavky

- [Flutter SDK](https://flutter.dev/docs/get-started/install) ≥ 3.10
- Android Studio alebo VS Code
- Android zariadenie alebo emulátor (API 21+)

### Kroky

```bash
# 1. Klonovanie / rozbalenie projektu
cd sport_tracker

# 2. Inštalácia závislostí
flutter pub get

# 3. Spustenie (potrebné fyzické zariadenie pre GPS)
flutter run

# Alebo pre konkrétne zariadenie:
flutter run -d <device-id>

# Zoznam zariadení:
flutter devices
```

### Build APK pre Android

```bash
# Debug APK (testovanie)
flutter build apk --debug

# Release APK (distribúcia)
flutter build apk --release

# APK sa nachádza:
# build/app/outputs/flutter-apk/app-release.apk
```

---

## 🔊 Nastavenie slovenského hlasu (TTS)

Aplikácia automaticky používa slovenský hlas ak je dostupný. Ak nie, prepne na angličtinu.

**Pre aktiváciu slovenského hlasu na Android:**
1. Nastavenia → Zjednodušenie prístupu → Text to Speech
2. Google TTS Engine → Nastavenia jazyka
3. Stiahnuť slovenský (sk-SK) hlasový balík

---

## ⚙️ Nastavenia aplikácie

### Čo oznamovať
- ✅ Vzdialenosť (default: zapnuté)
- ✅ Aktuálna rýchlosť (default: zapnuté)
- ✅ Priemerná rýchlosť (default: zapnuté)
- ☐ Tempo min/km (default: vypnuté)
- ☐ Výška nad morom (default: vypnuté)
- ✅ Čas (default: zapnuté)

### Intervaly
- **Vzdialenostný**: 0.5 – 10 km (kroky po 0.5 km), 0 = vypnuté
- **Časový**: 5 – 30 min (kroky po 5 min), 0 = vypnuté

---

## 🔋 GPS & Batéria

- GPS sa aktualizuje každých **5 metrov pohybu**
- Filtruje GPS šum pod 3 metre
- Presnosť: `LocationAccuracy.bestForNavigation`
- Pre dlhé aktivity odporúčame nabíjačku alebo power bank

---

## 🔧 Technológie

| Balík | Verzia | Účel |
|-------|--------|------|
| `geolocator` | ^12.0 | GPS poloha |
| `flutter_tts` | ^4.0 | Text-to-Speech |
| `provider` | ^6.1 | State management |
| `shared_preferences` | ^2.3 | Ukladanie nastavení |
| `permission_handler` | ^11.3 | Oprávnenia |
| `fl_chart` | ^0.68 | Grafy (budúce rozšírenie) |

---

## 📋 Android oprávnenia

```xml
ACCESS_FINE_LOCATION          – presná GPS poloha
ACCESS_COARSE_LOCATION        – hrubá poloha (záložná)
ACCESS_BACKGROUND_LOCATION    – tracking pri zhasnutej obrazovke
FOREGROUND_SERVICE            – notifikácia pri behu
FOREGROUND_SERVICE_LOCATION   – Android 14+ required
WAKE_LOCK                     – CPU aktívny počas behu
POST_NOTIFICATIONS             – Android 13+
```

---

## 🛠 Možné rozšírenia

- [ ] Mapa trasy (google_maps_flutter)
- [ ] Graf rýchlosti a výšky
- [ ] Export GPX/CSV
- [ ] Srdcový tep (Bluetooth HR)
- [ ] Histórica aktivít
- [ ] Widget pre hodinky (Wear OS)
- [ ] Intervalový tréning
- [ ] Kalorimeter

---

## 📝 Licencia

MIT – voľne použiteľné a upraviteľné
