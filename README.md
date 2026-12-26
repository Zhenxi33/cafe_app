# Cafe Bliss — Coffee Shop Ordering App

A Flutter mobile & web application (UI-Only Track) designed in **True Brutalism** — stark `#FFFFFF` / `#EFEFEF` surfaces, `1.5px` exposed `#000000` grid borders, `0px` corners, zero shadows, monospace uppercase typography, local product photography, and offline persistence via `SharedPreferences`.

## Platforms
- **Android** (`android/`)
- **Web** (`web/`)

## Architecture (StudyMate-Style Layered Pattern)
```text
lib/
  main.dart                 # App entrypoint & CafeAppState wiring
  data/
    mock_drinks.dart        # 10 menu items across Espresso, Cold Brew, Matcha, Bakery
  model/
    drink.dart              # Drink model + JSON serialization
    cart_item.dart          # CartItem, DrinkAddOn, pricing logic
    order.dart              # CafeOrder & OrderStatus enum
    user_profile.dart       # UserProfile (name & email)
  service/
    cart_service.dart       # Pure cart domain logic
    order_service.dart      # Pure order creation & status transition logic
  storage/
    write_queue.dart        # Serialized async write queue
    local_storage.dart      # SharedPreferencesAsync JSON persistence + corruption safety
  state/
    cafe_app_state.dart     # Central ChangeNotifier state coordinator
  ui/
    theme/
      brutalist_theme.dart  # True Brutalism theme tokens & formatters
    widgets/                # 8 reusable widgets (Card, Button, Badge, ImageFrame,
                            #   SectionBand, EmptyStateCard, QuantityStepper, ConfirmDialog)
    screens/                # Exactly 10 standalone screens
```

## Required 10 Screens
| # | Screen | Key Features |
|---|---|---|
| 1 | **Splash Screen** | `CAFE BLISS` terminal splash, `SharedPreferences` bootstrap & corruption retry |
| 2 | **Onboarding Screen** | 3 local-photo slides, `[ SKIP ONBOARDING ]`, `[ GET STARTED ]` |
| 3 | **Login / Sign Up Screen** | Mode toggle, form validation, local `UserProfile` save |
| 4 | **Home Menu Screen** | Greeting header, `[ CART: N ]`, search, featured strip, category filters, menu grid |
| 5 | **Product Detail Screen** | Edge-to-edge photo, favorite toggle, size/sugar/ice/add-ons, quantity stepper |
| 6 | **Shopping Cart Screen** | Persisted cart rows, quantity steppers, item removal, clear confirmation, subtotal |
| 7 | **Checkout Summary Screen** | Store pickup info, payment method selector (`ABA Pay` / `Cash` / `Card`), order summary |
| 8 | **Order Confirmation Screen** | Order `#`, live `Timer` status timeline, itemized receipt, `[ MARK AS RECEIVED ]` |
| 9 | **Favorites Screen** | Bookmarked drinks persisted locally, unfavorite, quick `[ + ADD ]` |
| 10 | **Profile & Settings Screen** | Editable display name, recent orders history, confirmed `[ LOG OUT ]` |

## Getting Started
```bash
# Install dependencies
flutter pub get

# Run static analysis
flutter analyze

# Run unit, storage, and end-to-end UI tests
flutter test

# Run on Chrome (Web) or connected Android device/emulator
flutter run -d chrome
flutter run -d android
```
