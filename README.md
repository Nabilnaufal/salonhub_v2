<p align="center">
  <img src="lib/assets/logo.png" alt="SalonHub logo" width="260">
</p>

<h1 align="center">SalonHub</h1>

<p align="center">
  A mobile app for finding barbershops, seeing nearby barbers, and getting directions to the location you choose.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Status-UI%20Prototype-34376B?style=for-the-badge" alt="Project status">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/GetX-Architecture-8A2BE2?style=for-the-badge" alt="GetX">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Map-flutter__map-2E7D32?style=for-the-badge" alt="flutter_map">
  <img src="https://img.shields.io/badge/Map%20Data-OpenStreetMap-7EBC6F?style=for-the-badge&logo=openstreetmap&logoColor=white" alt="OpenStreetMap">
  <img src="https://img.shields.io/badge/Routing-OSRM-444444?style=for-the-badge" alt="OSRM">
  <img src="https://img.shields.io/badge/Icons-SVG-FF6F00?style=for-the-badge" alt="SVG icons">
</p>

## About the Project

SalonHub is a Flutter project built to explore the barbershop booking experience with a modern look and a simple flow. Right now the main focus is on the UI implementation, navigation, state management, the map, and a prototype barber search.

Backend features and business logic can still be developed further.

## Key Features

- Intro screen and authentication flow: login, register, forgot password, and OTP.
- Home screen with promos, barbershop recommendations, and a preview map of nearby barbers.
- A **Find Barber** page with an interactive map based on OpenStreetMap.
- Barbershop markers that can be selected and change to the `primary900` color.
- A search bar you can type into, plus a list of recent searches.
- A draggable bottom sheet showing locations and barber recommendations.
- A user location button with an Indonesian-language success toast.
- A driving route from the user's location to the barbershop using OSRM.
- SVG icon assets and the Plus Jakarta Sans font to keep the visuals consistent.

## Tech Stack

<p align="center">
  <a href="https://flutter.dev/"><img src="https://img.shields.io/badge/Flutter-Framework-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"></a>
  <a href="https://dart.dev/"><img src="https://img.shields.io/badge/Dart-Language-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart"></a>
  <a href="https://github.com/jonataslaw/getx"><img src="https://img.shields.io/badge/GetX-State%20%26%20Routing-8A2BE2?style=for-the-badge" alt="GetX"></a>
  <a href="https://pub.dev/packages/flutter_map"><img src="https://img.shields.io/badge/flutter__map-Interactive%20Map-2E7D32?style=for-the-badge" alt="flutter_map"></a>
  <a href="https://www.openstreetmap.org/"><img src="https://img.shields.io/badge/OpenStreetMap-Tile%20Provider-7EBC6F?style=for-the-badge&logo=openstreetmap&logoColor=white" alt="OpenStreetMap"></a>
</p>

| Technology | Role |
| --- | --- |
| Flutter | Multiplatform app framework |
| Dart | Programming language |
| GetX | State management, dependency injection, and routing |
| flutter_map | Displays the map and polylines |
| latlong2 | Geographic coordinate representation |
| flutter_svg | Renders SVG icons and assets |
| OpenStreetMap | Map tile source |
| OSRM | Generates driving routes from start point to destination |
| Plus Jakarta Sans | Main app font |

## Packages Used

| Package | Version | Purpose |
| --- | --- | --- |
| [`get`](https://pub.dev/packages/get) | `^4.7.3` | GetX architecture, reactive state, bindings, and navigation |
| [`introduction_screen`](https://pub.dev/packages/introduction_screen) | `^4.0.0` | Intro/onboarding page |
| [`flutter_svg`](https://pub.dev/packages/flutter_svg) | `^2.3.0` | Renders SVG icons from design assets |
| [`flutter_map`](https://pub.dev/packages/flutter_map) | `^8.3.2` | Map, markers, and route polyline |
| [`latlong2`](https://pub.dev/packages/latlong2) | `^0.10.1` | Latitude and longitude data |
| [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) | `^1.0.8` | Cupertino-style icons |

## GetX Architecture

The project's main structure follows the modular GetX pattern:

```text
lib/
├── app/
│   ├── constant/       # App theme and constants
│   ├── models/         # Data models
│   ├── modules/        # Feature module: view, controller, binding
│   ├── providers/      # Providers for API communication
│   ├── routes/         # App pages and route names
│   └── widgets/        # Reusable widgets
├── assets/             # Images and SVG icons
└── main.dart           # App entry point
```

API providers are kept in the `lib/app/providers/` folder. Example routing provider:

```text
lib/app/providers/routing_provider.dart
```

This provider uses `GetConnect` to request driving routes from OSRM, while the controller is only responsible for managing state and updating the view.

## Map and Routing

The map uses OpenStreetMap tiles through `flutter_map`. When a barbershop marker is selected, the app requests route coordinates from OSRM through the driving route endpoint, then draws the resulting road geometry as a `primary900`-colored polyline.

The simple flow:

```text
User location
      │
      ▼
RoutingProvider (GetConnect)
      │
      ▼
OSRM route API
      │
      ▼
Road polyline on flutter_map
```

> Note: the OSRM and OpenStreetMap services used here are public services. For production, you should set up your own backend/proxy and pay attention to each service's usage policy and rate limits.

## Tools Used

<p align="center">
  <img src="https://upload.wikimedia.org/wikipedia/commons/4/4f/Neovim-logo.svg" alt="Neovim" width="150">
</p>

<p align="center">
  <b>Developed with Neovim</b>
</p>

<p align="center">
  <a href="https://neovim.io/"><img src="https://img.shields.io/badge/Editor-Neovim-57A143?style=for-the-badge&logo=neovim&logoColor=white" alt="Neovim"></a>
  <a href="https://nvchad.com/"><img src="https://img.shields.io/badge/Config-NvChad-00A3FF?style=for-the-badge&logo=neovim&logoColor=white" alt="NvChad"></a>
  <a href="https://git-scm.com/"><img src="https://img.shields.io/badge/Version%20Control-Git-F05032?style=for-the-badge&logo=git&logoColor=white" alt="Git"></a>
  <a href="https://pub.dev/"><img src="https://img.shields.io/badge/Packages-pub.dev-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="pub.dev"></a>
</p>

| Tool | Function |
| --- | --- |
| Neovim | Main editor for development |
| NvChad | Base Neovim configuration |
| Git | Version control |
| Flutter CLI | Run, analyze, and build the app |
| pub.dev | Dart/Flutter package registry |

## Running the Project

Make sure Flutter and Dart are installed, then run:

```bash
flutter pub get
flutter run
```

To see the available devices:

```bash
flutter devices
```

To validate the code and build a Linux debug build:

```bash
flutter analyze
flutter build linux --debug
```

## Asset Notes

- The main app logo is at [`lib/assets/logo.png`](lib/assets/logo.png).
- UI icons are in [`lib/assets/icons/`](lib/assets/icons/).
- The main font is at `assets/fonts/PlusJakartaSans-Variable.ttf`.
- Make sure every image, font, and asset you plan to publish has an appropriate license or permission for use.

## Development Status

This project is still in the UI prototype stage. Some areas that can be developed next:

- Authentication and backend API integration.
- Barber and location data served from a backend.
- Permanent storage for recent searches.
- Device location permission and the user's real location.
- Booking, payments, notifications, and barber reviews.

---

<p align="center">
  Made to explore a barbershop app with Flutter and GetX.
</p>
