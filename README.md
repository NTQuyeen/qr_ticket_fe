# QR Ticket — Flutter Frontend

Cross-platform client application for **QR Ticket**, an event booking and QR code check-in platform built with **Flutter**, **Riverpod**, **GoRouter**, and **Dio**.

> **Backend Repository:** [NTQuyeen/qr_ticket_be](https://github.com/NTQuyeen/qr_ticket_be)

---

## Overview

QR Ticket provides tailored role-based workflows in a single Flutter app so participants, event organizers, and administrators can manage the full event lifecycle from discovery and ticket booking to live QR check-in.

### Key Features by Role

- **Authentication & Role-Based Navigation**
  - Sign up and log in with JWT stored securely via `flutter_secure_storage`
  - Automatic route protection and redirection based on user role (`PARTICIPANT`, `ORGANIZER`, `ADMIN`)
- **Participant**
  - Browse events, filter by category, and view event details & ticket tiers
  - Book tickets and view instant booking confirmation
  - View booking history and cancel bookings
  - Display digital QR code tickets (`qr_flutter`) for venue check-in
  - Save and manage favorite events
- **Organizer**
  - Organizer dashboard to manage owned events
  - Create, edit, publish, and cancel events
  - Manage ticket types (pricing and availability)
  - Scan attendee QR codes using the device camera (`mobile_scanner`) for real-time check-in
  - Inspect check-in history, attendee lists, and event statistics
- **Admin**
  - System dashboard with platform overview metrics
  - Manage event categories
  - Manage organizer and participant accounts
  - Manage and oversee events

---

## Tech Stack

- **Framework:** Flutter (Dart SDK `^3.10.0`)
- **State Management:** `flutter_riverpod` (`^3.3.2`)
- **Routing:** `go_router` (`^17.5.0`)
- **Networking:** `dio` (`^5.11.1`) with JWT `AuthInterceptor`
- **Secure Storage:** `flutter_secure_storage` (`^11.2.0`)
- **QR Generation:** `qr_flutter` (`^4.1.0`)
- **QR Scanning:** `mobile_scanner` (`^7.4.2`)

---

## Project Structure

```text
lib/
├── app.dart                 # Root MaterialApp & router setup
├── main.dart                # Application entry point
├── core/
│   ├── config/              # API base URL & timeout configuration
│   ├── network/             # Dio client, endpoints, interceptors, error handling
│   ├── router/              # GoRouter routes and role-based redirects
│   ├── storage/             # Secure JWT token storage
│   └── theme/               # App colors and Material theme
└── features/
    ├── admin/               # Dashboard, categories, organizers, participants, events
    ├── auth/                # Login & registration
    ├── bookings/            # Booking flow, result, and history
    ├── checkin/             # QR camera scanner and check-in history
    ├── events/              # Event listing, details, and organizer event form
    ├── favorites/           # Favorite events management
    ├── organizer/           # Organizer dashboard, attendees, and statistics
    └── tickets/             # Ticket type selection and QR ticket display
```

---

## Getting Started

### Prerequisites

- **Flutter SDK** (supporting Dart `^3.10.0`)
- Running instance of the [QR Ticket Backend](https://github.com/NTQuyeen/qr_ticket_be) (default port `8080`)

### 1. Clone the repository

```bash
git clone https://github.com/NTQuyeen/qr_ticket_fe.git
cd qr_ticket_fe
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure the Backend API URL

By default (`lib/core/config/app_config.dart`):
- **Android Emulator:** `http://10.0.2.2:8080`
- **Web / Desktop / iOS Simulator:** `http://localhost:8080`

To connect to a custom host (for example, a physical device on your local network or a deployed server), pass `API_BASE_URL` via `--dart-define`:

```bash
flutter run --dart-define=API_BASE_URL=http://<YOUR_LOCAL_IP>:8080
```

### 4. Run tests & static analysis

```bash
flutter analyze
flutter test
```
