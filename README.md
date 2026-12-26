# Cafe Bliss — Coffee Shop Pickup Ordering App

**Cafe Bliss** is an offline-first Flutter application built for the Mobile Application Development course (UI-Only Track). It simulates a specialty-cafe pickup ordering workflow in a **Warm Editorial Minimal** design language — soft alabaster surfaces (`#FAF7F2`), pure white cards (`#FFFFFF`), deep espresso primary CTAs (`#2C1E16`), muted caramel accents (`#C47D3E`), hairline beige borders (`#E8E0D5`), and local bundled product photography.

## Objectives
- Design a clean, responsive 10-screen Flutter user interface for Android and Web.
- Separate UI rendering, application state, domain logic, and local storage into clear architectural layers.
- Persist user state locally across restarts using `SharedPreferencesAsync` with serialized write queuing and safe corruption recovery.
- Verify models, domain rules, persistence recovery, and complete user journeys with automated unit, storage, and widget tests.

## Key Features
- **10-Screen Pickup Ordering Flow:** Splash, Onboarding, Local Profile Auth, Home Menu, Product Detail, Shopping Cart, Checkout Summary, Order Confirmation, Favorites, and Profile & Settings.
- **Drink Customization:** Cup size (`S`, `M`, `L`), sugar percentage (`0%–100%`), ice level, optional add-ons (Extra Espresso Shot, Oat Milk, Whipped Cream, Caramel Drizzle), and quantity steppers with exact two-decimal currency rounding.
- **Responsive Menu Browsing:** Live search, category filter pills (`All`, `Espresso`, `Cold Brew`, `Matcha`, `Bakery`), quick-add buttons, and adaptive grid columns (2 on mobile, 3 on tablet, 4 on desktop web).
- **Multiple Concurrent Active Orders:** Users can place additional pickup orders while previous orders are still preparing, and switch between active orders via the Home banner or the **My Orders** bottom sheet.
- **Local Persistence & Safe Recovery:** Saves onboarding status, local profile, favorites, cart items, order history, and monotonic order numbering locally in JSON (`cafe_app.data.v1`) without silently deleting corrupted storage.

## Simulated vs. Real Features
Because this is an offline UI-only academic project with no backend server:
- **Real (On-Device):** Cart calculations, order state-machine validation (`Placed -> Preparing -> Ready -> Completed`), `SharedPreferencesAsync` JSON persistence, write-queue serialization, and corruption recovery UI.
- **Simulated (Offline Demo):**
  - **Local Demo Profile (`AuthScreen`):** Collects name, email, and password input for form-validation demonstration and stores the profile locally on-device. Passwords are **not** stored or verified against a remote authentication server.
  - **Menu Catalog (`mock_drinks.dart`):** Static in-app catalog of 10 drinks and bakery items with local `assets/images/` photos.
  - **Cash Checkout (`CheckoutScreen`):** Counter pickup with cash payment confirmation (no live payment gateway).
  - **Order Tracking Timer (`OrderConfirmationScreen`):** Uses a local periodic `Timer` (`4s` per step) to simulate preparation progress (`Placed -> Preparing -> Ready`) until the user taps **Mark as Received**.

## Technology Stack
- **Framework:** Flutter (Material 3)
- **Language:** Dart (`^3.13.7`)
- **State Management:** `ChangeNotifier` + `ListenableBuilder` (`CafeAppState`)
- **Local Storage:** `shared_preferences` (`SharedPreferencesAsync`) + `WriteQueue`
- **Formatting:** `intl` (currency & time formatting)
- **Target Platforms:** Android (`android/`) and Web (`web/`)

## Architecture & Folder Structure
```text
lib/
├── main.dart                         # App entrypoint & CafeAppState lifecycle
├── data/
│   └── mock_drinks.dart              # 10 local menu items (Espresso, Cold Brew, Matcha, Bakery)
├── model/
│   ├── drink.dart                    # Drink model with validated JSON serialization
│   ├── cart_item.dart                # CartItem, DrinkAddOn, rounded pricing, equality
│   ├── order.dart                    # CafeOrder & strict OrderStatus enum
│   └── user_profile.dart             # Local UserProfile model
├── service/
│   ├── cart_service.dart             # Pure cart operations & quantity/subtotal rules
│   └── order_service.dart            # Pure order creation & state-transition rules
├── storage/
│   ├── write_queue.dart              # FIFO async write queue preventing race overwrites
│   └── local_storage.dart            # Versioned JSON persistence (cafe_app.data.v1)
├── state/
│   └── cafe_app_state.dart           # Atomic state coordinator backed by LocalStorage
└── ui/
    ├── theme/
    │   └── brutalist_theme.dart      # Warm Editorial Minimal theme tokens & formatters
    ├── widgets/                      # 8 reusable UI components
    └── screens/                      # Exactly 10 standalone screens

test/
├── widget_test.dart                  # Startup & Splash -> Onboarding smoke test
├── model/cart_item_test.dart         # Model pricing, equality, immutability, invalid JSON
├── service/cart_service_test.dart    # Cart merge, separation, limits, subtotal accuracy
├── service/order_service_test.dart   # Order creation, valid & invalid status transitions
├── storage/storage_recovery_test.dart# First launch, reload, corruption retry, timer race safety
└── ui/cafe_flow_ui_test.dart         # End-to-end pickup flows, validation, timer, desktop layout
```

## Application Screens (10 Screens)
| # | Screen | Purpose |
|---|---|---|
| 1 | **Splash Screen** | `Cafe Bliss` brand splash, `SharedPreferencesAsync` load, and safe `Retry` recovery on read/format errors |
| 2 | **Onboarding Screen** | 3 local-photo intro slides (`Craft Your Perfect Brew.`), dot indicator, `Get Started`, and `Skip` |
| 3 | **Login / Sign Up Screen** | Local demo profile form with email/password/name validation and Login/Sign Up toggle |
| 4 | **Home Menu Screen** | Greeting header, cart badge, search bar, category pills, active-order banner/sheet, responsive drink grid, 4-tab bottom bar |
| 5 | **Product Detail Screen** | Rounded hero photo, favorite toggle, size/sugar/ice pills, add-on checkboxes, quantity stepper, `Add to Cart` |
| 6 | **Shopping Cart Screen** | Persisted cart items, quantity steppers, item removal, confirmed `Clear`, live subtotal, `Proceed to Checkout` |
| 7 | **Checkout Summary Screen** | Store pickup counter info, Cash payment at counter, itemized summary, `Place Order` |
| 8 | **Order Confirmation Screen** | Order `#`, simulated status timeline + caramel progress bar, itemized receipt, `Mark as Received` |
| 9 | **Favorites Screen** | Saved drinks persisted locally with unfavorite toggle and quick `+` add-to-cart |
| 10 | **Profile & Settings Screen** | Local user info, editable display name, recent order history list, confirmed `Log Out` |

## Installation & Running
```bash
# 1. Install dependencies
flutter pub get

# 2. Run on Web (Chrome)
flutter run -d chrome

# 3. Run on Android device or emulator
flutter run -d android
```

## Running Code Quality & Tests
```bash
# Format Dart code
dart format .

# Static analysis
flutter analyze

# Full automated test suite (models, services, storage, UI flows)
flutter test

# Production web build & debug Android APK build
flutter build web
flutter build apk --debug
```

## Offline Functionality
- All product photos are bundled in `assets/images/` and loaded via `Image.asset` — no internet connection is required.
- All user data is stored as a single versioned JSON snapshot (`schemaVersion: 1`) under key `cafe_app.data.v1`.
- Writes run sequentially through `WriteQueue`; if a storage write fails, in-memory state is never partially mutated.
- If stored JSON is corrupted, `SplashScreen` displays a **Retry** card without deleting the raw stored value.

## Known Limitations
- **No Backend / Real Authentication:** User profiles, menu catalog, and order tracking are strictly local to the device.
- **No Real Payment Processing:** Only counter cash payment is modeled; online gateways (e.g., KHQR / Stripe) are intentionally out of scope.
- **Single-Device State:** Clearing browser storage or uninstalling the Android app erases local `SharedPreferences` data.
- **Legacy Theme/Widget Identifiers:** Internal filenames such as `brutalist_theme.dart` and `BrutalistCard` retain their original class names to avoid breaking symbol churn after the Warm Editorial Minimal redesign; renaming them to `cafe_theme.dart` / `CafeCard` is recommended in a dedicated refactor pass.
