# ClipShare

A cross-platform Flutter application that shares your clipboard across all your devices on the same local network — instantly and without any cloud dependency.

Copy something on your Mac, press **Push Clipboard**, and it appears on your phone, tablet, or any other device running ClipShare on the same Wi-Fi.

---

## Features

- **Instant push** — copy on one device, push to all peers with a single tap
- **Auto-discovery** — finds devices via mDNS/Bonjour, with subnet scanning as a fallback
- **Cross-platform** — runs on macOS, Android, iOS, Windows, and Linux
- **Offline & private** — everything stays on your local network, zero cloud, zero accounts
- **Clipboard history** — keeps the last 50 items, with timestamps and source device info
- **One-tap copy** — tap any item in the list to copy it back to the system clipboard
- **Device renaming** — tap the device name row to rename; peers see the updated name immediately
- **Minimalist UI** — clean black-and-white design, light mode, generous whitespace

---

## How It Works

Each device runs a lightweight HTTP server on port `54321`. When you press **Push Clipboard**, the app reads your system clipboard and sends an HTTP POST to every discovered peer. Peers receive the payload, add it to their history, and display a notification.

Device discovery uses two mechanisms in parallel:

1. **mDNS / Bonjour** (`_clipshare._tcp`) — zero-config, works when the router supports multicast
2. **Subnet scanner** — probes every host on the local `/24` subnet at startup and on demand, making it work even when mDNS is blocked by the router

---

## Architecture

The project follows **Clean Architecture** with a unidirectional data flow powered by **Riverpod**.

```
lib/
├── core/
│   ├── constants/          # App-wide constants (port, service type, limits)
│   ├── errors/             # Failure types
│   └── utils/              # Device name, platform helpers
│
├── domain/
│   ├── entities/           # ClipboardItem, PeerDevice
│   ├── repositories/       # Abstract interfaces
│   └── usecases/           # StartClipboardService, PushClipboard
│
├── data/
│   ├── datasources/        # HTTP server (shelf), mDNS (bonsoir), clipboard, subnet scanner
│   ├── models/             # JSON-serializable models
│   └── repositories/       # Concrete implementations
│
└── presentation/
    ├── providers/          # ClipboardNotifier (Riverpod Notifier), ClipboardState
    ├── screens/            # HomeScreen
    └── widgets/            # ClipboardItemCard, PeerChip
```

**State management:** Riverpod `NotifierProvider` — a single `ClipboardState` value object drives the entire UI. All mutations go through `ClipboardNotifier`.

**Networking:** `shelf` HTTP server + `http` client for push/fetch. `bonsoir` for mDNS broadcast and discovery.

---

## Getting Started

### Prerequisites

- Flutter `3.x` or later
- Dart `3.x` or later
- All devices on the **same Wi-Fi network**

### Run

```bash
# Clone
git clone https://github.com/your-username/clipshare.git
cd clipshare

# Install dependencies
flutter pub get

# macOS
flutter run -d macos

# Android (device connected via USB or wireless ADB)
flutter run -d android

# iOS
flutter run -d ios

# Windows
flutter run -d windows

# Linux
flutter run -d linux
```

### Build

```bash
flutter build macos
flutter build apk --release
flutter build ios --release
flutter build windows
```

---

## Platform Setup

### Android

Location permission is required on Android 8+ for `network_info_plus` to read the real Wi-Fi IP address (rather than `localhost`). The permission is declared in `AndroidManifest.xml` and the OS will prompt the user on first launch.

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

### macOS

The app sandbox entitlements include both `network.server` and `network.client` so the app can bind a port and make outgoing connections.

```xml
<key>com.apple.security.network.server</key><true/>
<key>com.apple.security.network.client</key><true/>
```

### iOS

`NSLocalNetworkUsageDescription` and `NSBonjourServices` are declared in `Info.plist` so the OS allows local network access and mDNS broadcasting.

---

## Usage

1. Install ClipShare on all devices
2. Connect every device to the same Wi-Fi network
3. Open the app — it starts the server and begins discovering peers automatically
4. **Copy** something on any device using the normal system shortcut (⌘C / Ctrl+C)
5. Tap **Push Clipboard** — the content is sent to all discovered devices instantly
6. On receiving devices, the item appears at the top of the list with the source device name
7. Tap **Copy** on any item to write it to that device's system clipboard, then paste normally

> **Tip:** If no peers are found automatically, tap the **Scan** button in the peers row to trigger a full subnet scan.

---

## Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `shelf` + `shelf_router` | Embedded HTTP server |
| `http` | HTTP client for push/fetch |
| `bonsoir` | mDNS broadcasting and discovery |
| `network_info_plus` | Local IP address resolution |
| `shared_preferences` | Persisting device name |
| `uuid` | Unique IDs for clipboard items |

---

## Network Requirements

| Requirement | Detail |
|---|---|
| Protocol | HTTP (plain, no TLS) |
| Port | `54321` (TCP) |
| Scope | Local network only |
| Discovery | mDNS multicast + subnet scan fallback |

Ensure your firewall allows inbound TCP on port `54321`. On macOS, you may be prompted to allow incoming connections the first time the app runs.

---

## License

MIT
