<div align="center">

<img src="assets/banner.svg" width="100%" alt="GearNest: equipment rental and marketplace platform" />

<br/>

![Flutter](https://img.shields.io/badge/Flutter-%E2%89%A53.27.0-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%E2%89%A53.6.0-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Android SDK](https://img.shields.io/badge/Android%20SDK-34%E2%80%9336-3DDC84?style=for-the-badge&logo=android&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Web-0A84FF?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-22C55E?style=for-the-badge)

**Enterprise-grade multi-tenant equipment rental and marketplace platform**

*Seamlessly connecting filmmakers, photographers, and studios with trusted equipment vendors.*

Real-time inventory synchronization, dynamic hourly/daily pricing engines, live order tracking state machines, and cross-platform native performance.

</div>

---

<details open>
<summary><b>📌 Table of Contents</b></summary>
<br/>

1. [Executive Architectural Summary](#executive-architectural-summary)
2. [Key Features & Business Logic](#key-features--business-logic)
3. [System Architecture & Design Patterns](#system-architecture--design-patterns)
4. [Repository File Structure](#repository-file-structure)
5. [Database Schema (Cloud Firestore)](#database-schema-cloud-firestore)
6. [Getting Started & Local Development](#getting-started--local-development)
7. [Building for Production](#building-for-production)
8. [Security & Authentication Flow](#security--authentication-flow)
9. [Engineering Standards & CI/CD](#engineering-standards--cicd)
10. [License & Authors](#license--authors)

</details>

---

## Executive Architectural Summary

GearNest is built to solve high-friction asset utilization in creative and industrial equipment rentals. The system is designed with a **dual-persona architecture**:

<table>
<tr>
<td width="50%" valign="top">

**🛒 Customer Portal (Renters)**

- Streamlined discovery catalog
- Multi-criteria filtering
- Live price calculation across hourly micro-rentals and multi-day packages
- Shopping cart management
- Escrow checkout
- Real-time shipment/delivery telemetry

</td>
<td width="50%" valign="top">

**🏪 Vendor Operations Hub (Equipment Owners)**

- Dedicated inventory management portal
- Listing creation with granular hourly/daily rates
- Real-time inbound order dispatch
- 1-click stage advancement:<br/>`Pending ➔ Confirmed ➔ Out for Delivery ➔ Delivered`

</td>
</tr>
</table>

### ⚡ True Omnichannel Synchronization

Both the **Native Android Application** and the **SaaS Web Portal** communicate directly with Google Cloud Firestore's reactive WebSocket stream layer. Modifications made on any client (e.g. an order placed on Android) instantly propagate and update the Vendor Web Console in real-time with zero polling overhead.

<div align="center">
<img src="assets/architecture.svg" width="100%" alt="Android app and Web portal exchanging real-time data with Cloud Firestore, with Firebase Auth above" />
</div>

---

## Key Features & Business Logic

### 1. Unified Authentication & Intelligent Role Routing

- **Google OAuth 2.0 Single Sign-On + Email/Password** — integrated via `firebase_auth` and `google_sign_in`.
- **RBAC (Role-Based Access Control)** — automatic verification of user persona (`customer` vs `vendor`). Upon authentication, users are dynamically routed to their specialized environment without exposing administrative vendor tooling to general consumers.

### 2. High-Precision Rental Engine

- **Hourly vs. Daily Durations** — customers can toggle between flexible hourly slots (1–24 hours) or multi-day leases.
- **Dynamic Cost Calculation** — auto-computes subtotals, security deposits, GST/tax breakdowns, and platform escrow fees in real time prior to order dispatch.

### 3. Real-Time Order Lifecycle & Delivery Telemetry

<div align="center">
<img src="assets/order-flow.svg" width="100%" alt="Order lifecycle: pending, confirmed, out for delivery, delivered" />
</div>

<br/>

| Status | Meaning |
|---|---|
| `pending` | Order submitted by customer, awaiting vendor confirmation. |
| `confirmed` | Vendor accepted order, reserved hardware. |
| `out_for_delivery` | Logistics dispatched with active tracking. |
| `delivered` / `completed` | Equipment in customer possession / returned. |

**Bi-directional status updates:** vendors trigger transitions with 1-click action buttons, immediately reflecting on the customer's visual step-progress tracker.

### 4. Enterprise SaaS Aesthetics

- Modern dark mesh palette:

  ![#070B14](https://img.shields.io/badge/%23070B14-070B14?style=flat-square)
  ![#0D1527](https://img.shields.io/badge/%230D1527-0D1527?style=flat-square)
  ![#0A84FF](https://img.shields.io/badge/%230A84FF-0A84FF?style=flat-square)

- Glassmorphic card surfaces with subtle radial glows and zero layout overflows.
- Fully responsive breakpoints designed for mobile screens, tablets, and ultra-wide desktop monitors.

---

## System Architecture & Design Patterns

The codebase is engineered adhering to **Clean Architecture** and **SOLID** design principles:

| Layer | Location | Responsibility |
|---|---|---|
| **Presentation** | `lib/screens/`, `lib/widgets/` | Decoupled, state-driven widgets using `StreamBuilder` and `ValueListenableBuilder` for high rendering performance. |
| **Service & Domain** | `lib/services/` | Encapsulated singletons managing database operations (`FirebaseService`), cart mutations (`CartService`), and platform-agnostic push notifications (`NotificationService`). |
| **Data & Model** | `lib/models/`, `lib/utils/` | Immutable data contracts with serialization/deserialization helpers for Firestore document snapshots. |
| **Routing** | `lib/router.dart` | Declarative routing powered by `go_router` supporting deep linking, path parameters, and query parameters. |
| **Platform Abstraction** | `web_notification_stub.dart` / `web_notification_web.dart` | Conditional compilation stubs preventing native VM crashes when running on Android/iOS. |

---

## Repository File Structure

<details>
<summary><b>📂 Click to expand the project tree</b></summary>

```text
gearnest/
├── android/                        # Native Android host configuration (AGP 8.11, SDK 36)
│   ├── app/
│   │   ├── build.gradle            # App-level build specifications
│   │   └── google-services.json    # Firebase Android credentials
│   └── settings.gradle             # Plugin repositories & Gradle version bindings
├── web/                            # Flutter Web host harness & manifest
├── assets/                         # README animations (banner, architecture, order flow, footer)
├── lib/
│   ├── firebase_options.dart       # FlutterFire auto-generated environment targets
│   ├── main.dart                   # Application bootstrap & Firebase initialization
│   ├── router.dart                 # Declarative route configuration (GoRouter)
│   ├── models/                     # Strongly typed data models
│   │   ├── category.dart
│   │   ├── equipment.dart
│   │   └── order.dart
│   ├── screens/
│   │   ├── auth/                   # Mobile authentication views
│   │   │   ├── login_screen.dart
│   │   │   └── signup_screen.dart
│   │   ├── customer/               # Mobile customer marketplace views
│   │   │   ├── cart_screen.dart
│   │   │   ├── categories_screen.dart
│   │   │   ├── equipment_detail_screen.dart
│   │   │   ├── home_screen.dart
│   │   │   ├── order_tracking_screen.dart
│   │   │   └── vendor_items_screen.dart
│   │   ├── vendor/                 # Mobile vendor operations views
│   │   │   ├── vendor_add_product_screen.dart
│   │   │   ├── vendor_dashboard_screen.dart
│   │   │   └── vendor_order_tracking_screen.dart
│   │   ├── web/                    # Responsive Web SaaS portals
│   │   │   ├── web_home_screen.dart
│   │   │   ├── web_login_screen.dart
│   │   │   ├── web_signup_screen.dart
│   │   │   ├── web_categories_screen.dart
│   │   │   ├── web_equipment_detail_screen.dart
│   │   │   ├── web_vendor_dashboard_screen.dart
│   │   │   ├── web_vendors_screen.dart
│   │   │   └── web_profile_screen.dart
│   │   └── features/               # Cross-cutting feature views (Chat, Notifications)
│   ├── services/                   # Business logic and Firebase services
│   │   ├── cart_service.dart
│   │   ├── firebase_service.dart
│   │   ├── notification_service.dart
│   │   ├── web_notification_stub.dart
│   │   └── web_notification_web.dart
│   ├── utils/                      # Helper constants and catalog seeds
│   │   └── catalog_data.dart
│   └── widgets/                    # Reusable components & Web layout shells
│       ├── custom_app_bar.dart
│       ├── custom_text_field.dart
│       └── web_shell.dart
├── pubspec.yaml                    # Dart & Flutter dependencies manifest
└── README.md                       # Master technical documentation
```

</details>

---

## Database Schema (Cloud Firestore)

GearNest relies on structured NoSQL collections designed for high concurrent read/write throughput.

<details open>
<summary><b>👤 <code>users</code> Collection</b></summary>
<br/>

| Field | Type | Description |
|---|---|---|
| `uid` | string | Firebase Auth UID (Primary Key) |
| `email` | string | User email address |
| `displayName` | string | Full name / Business name |
| `role` | string | Role identifier: `'customer'` \| `'vendor'` \| `'admin'` |
| `phone` | string | Contact phone number |
| `createdAt` | timestamp | Timestamp of account creation |

</details>

<details>
<summary><b>🎥 <code>equipment</code> Collection</b></summary>
<br/>

| Field | Type | Description |
|---|---|---|
| `id` | string | Unique asset ID |
| `vendorId` | string | Owner UID from `users` |
| `name` | string | Asset title (e.g. *Sony FX3 Cinema Line*) |
| `category` | string | Taxonomy classification (Cameras, Lenses, Drones, etc.) |
| `pricePerHour` | number | Hourly rental rate in INR (₹) |
| `pricePerDay` | number | 24-hour full-day rate in INR (₹) |
| `rating` | number | Aggregate review score (0.0 – 5.0) |
| `imageUrl` | string | Primary display asset URI |
| `available` | boolean | Real-time availability flag |

</details>

<details>
<summary><b>📦 <code>orders</code> Collection</b></summary>
<br/>

| Field | Type | Description |
|---|---|---|
| `orderId` | string | Unique transaction ID |
| `customerId` | string | Renter UID |
| `vendorId` | string | Equipment provider UID |
| `items` | array&lt;map&gt; | Line items containing equipment snapshots & quantities |
| `rentalDuration` | map | `{ type: "hourly" \| "daily", value: number }` |
| `totalAmount` | number | Final billing amount including deposits and fees |
| `status` | string | Lifecycle: `'pending'` ➔ `'confirmed'` ➔ `'out_for_delivery'` ➔ `'delivered'` |
| `timestamp` | timestamp | Order placement timestamp |

</details>

---

## Getting Started & Local Development

### Prerequisites

| Requirement | Version |
|---|---|
| Flutter SDK | `>=3.27.0` ([Install Guide](https://docs.flutter.dev/get-started/install)) |
| Dart SDK | `>=3.6.0` |
| Java Development Kit (JDK) | 17 or 21 |
| Android SDK | Platform API level 34–36 |
| Firebase Account & CLI | [Firebase Console](https://console.firebase.google.com/) |

### 1. Clone the Repository

```bash
git clone https://github.com/SailokeshNalabothu/Gearnest.git
cd Gearnest
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Launch Development Server

**Web (Chrome):**

```bash
flutter run -d chrome
```

**Android Emulator / Physical Device:**

```bash
flutter run -d android
```

---

## Building for Production

### 🤖 Android Application Package (APK)

```bash
# Build production-ready release APK
flutter build apk --release

# Built artifact location:
# build/app/outputs/flutter-apk/app-release.apk
```

### 🌐 Web Application Bundle

```bash
# Compile optimized single-page web bundle
flutter build web --release --web-renderer canvaskit

# Built web distribution location:
# build/web/
```

---

## Security & Authentication Flow

- **Client-Side Auth Guard** — routes defined in `router.dart` inspect the active `FirebaseAuth.instance.currentUser` state before rendering protected endpoints (`/vendor-dashboard`, `/order-tracking`, `/cart`).
- **Data Isolation** — queries in `firebase_service.dart` partition vendor equipment catalog operations by `vendorId`, ensuring strict multi-tenant isolation.
- **Escrow Simulation** — checkout logic holds transactions in an intermediate authorization state until vendor delivery confirmation is recorded in Firestore.

---

## Engineering Standards & CI/CD

- **Static Code Analysis** — strict lint rules enforced via `flutter_lints` (`analysis_options.yaml`).
- **AOT Compilation** — production builds leverage Dart ahead-of-time compilation with tree-shaken font and icon assets for minimal bundle size and fast load times.
- **Deterministic Versioning** — all dependencies locked via `pubspec.lock`, ensuring reproducible continuous integration pipelines.

---

## License & Authors

Distributed under the **MIT License**. See [`LICENSE`](LICENSE) for more information.

Developed with ❤️ by **[Sailokesh Nalabothu](https://github.com/SailokeshNalabothu)** and the GearNest Engineering Team. If GearNest helped you, consider leaving a ⭐

<img src="assets/footer.svg" width="100%" alt="GearNest, built with Flutter and Firebase" />
