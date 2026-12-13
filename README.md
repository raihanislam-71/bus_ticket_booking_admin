# Rai Bus Admin (`bus_ticket_booking_admin`)

A responsive **Flutter Web** admin dashboard for managing bus ticket booking operations, fleet schedules, routes, bookings, payments, promotions, and counter admins — powered by **Firebase** and **GetX** using an **MVC** architecture.

🔗 **Live Hosting URL:** [https://raibus-booking-admin.web.app](https://raibus-booking-admin.web.app)

---

## ✨ Key Features

- **Analytics:** Interactive revenue velocity charts, KPI summary cards, corridor volume insights, coach utilization metrics, and payment channel breakdowns.
- **Live Fleet:** Browse and search active buses, inspect live seat maps, and manage fleet records.
- **Add Bus:** Create and configure new buses with district/place pickers, seat layout controls and live preview, schedule management, and bus image upload via Cloudinary.
- **Routes & Fares:** Manage bus corridors, routes, and ticket pricing.
- **Bookings & Counter POS:** Track passenger bookings and handle counter point-of-sale (POS) ticket checkout and actions.
- **Payments:** Configure MFS wallets and card payment gateways.
- **Coupons:** Create, schedule, and manage discount campaigns and promo codes.
- **Notices:** Publish and manage system notices and announcements (backed by Firebase Cloud Functions for push notifications).
- **Reviews:** Monitor passenger ratings and bus-specific reviews.
- **Support:** Manage counter support inquiries and tickets.
- **Counter Admins *(Main Admin only)*:** Create and manage counter admin accounts and access.
- **Authentication & Session Management:** Admin login with Firebase Authentication and persistent session restoration.

---

## 🛠️ Tech Stack

- **Framework:** Flutter (Web) — Dart SDK `^3.14.0`
- **State Management:** GetX (`get: ^4.7.3`) following MVC architecture
- **Backend & Database:** Firebase Core, Firebase Auth, Cloud Firestore
- **Hosting & Serverless:** Firebase Hosting & Firebase Cloud Functions (Node.js 20)
- **Media Upload:** Cloudinary (via `http` & `image_picker`)
- **Storage:** `flutter_secure_storage`, `shared_preferences`

---

## 📁 Project Structure

```text
lib/
├── main.dart                     # App entry point & Firebase initialization
├── firebase_options.dart         # Firebase configuration
├── core/
│   ├── bindings/                 # Initial GetX dependency bindings
│   ├── constants/                # Colors, text styles, assets, Cloudinary & Firebase endpoints
│   ├── services/                 # Auth, Firestore, Cloudinary, and session storage services
│   ├── theme/                    # App theme configuration
│   ├── utils/                    # Schedule & helper utilities
│   └── widgets/                  # Shared reusable UI widgets & snackbars
└── features/                     # Feature-based MVC modules (views, controllers, models)
    ├── add_bus/
    ├── admin/
    ├── analytics/
    ├── auth/
    ├── bookings/
    ├── counter_admins/
    ├── coupons/
    ├── fleet/
    ├── notices/
    ├── payments/
    ├── pos/
    ├── reviews/
    ├── routes/
    └── support/
functions/                        # Firebase Cloud Functions (push notifications)
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `^3.14.0`)
- [Firebase CLI](https://firebase.google.com/docs/cli) (for hosting/functions deployment)

### Run Locally

1. **Install dependencies:**
   ```bash
   flutter pub get
   ```

2. **Run on Chrome:**
   ```bash
   flutter run -d chrome
   ```

### Build & Deploy to Firebase Hosting

1. **Build the web app:**
   ```bash
   flutter build web
   ```

2. **Deploy to Firebase Hosting:**
   ```bash
   firebase deploy --only hosting
   ```

---

## 🌐 Deployment

- **Live Admin Panel:** [https://raibus-booking-admin.web.app](https://raibus-booking-admin.web.app)
