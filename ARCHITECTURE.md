# Architecture

## Folder structure

```text
lib/
├── main.dart
├── core/
│   ├── network/       # API client and API errors
│   ├── storage/       # SharedPreferences wrapper
│   ├── theme/         # App colors and theme
│   └── widgets/       # Shared loading and state views
└── features/
    ├── auth/          # Auth contract, user, data, presentation
    ├── products/      # Product model, contract, data, presentation
    ├── cart/          # Cart item, contract, data, presentation
    └── checkout/      # Checkout contract, data, domain, presentation

test/
└── features/
    ├── cart/
    └── checkout/
```

## Architecture

```mermaid
flowchart TD
  Main[main.dart: dependency injection] --> UI[Feature screens]
  UI --> VM[ChangeNotifier ViewModels]
  VM --> Contracts[Abstract repository contracts]
  Contracts -. implemented by .-> Data[Feature data repositories]
  Data --> Core[Core API client and local storage]
  VM --> Total[CalculateCheckoutTotal use case]
```

## Responsibilities

- **Presentation:** Screens render UI. ViewModels hold screen state and call repository contracts.
- **Repository contracts:** Define feature operations without tying ViewModels to data implementations.
- **Data:** Repository implementations use the API client or local storage. Checkout simulates placing an order.
- **Domain:** Holds a business rule that benefits from being isolated as a use case.
- **Core:** Shares networking, storage, theme, and common UI state widgets.
- **Composition root:** `main.dart` creates implementations and injects them with Provider.

## Why MVVM

MVVM keeps UI rendering separate from loading, error, and action state. `ChangeNotifier` updates screens when that state changes, while repositories keep data access outside the UI.

## Domain layer

Only **checkout** has a domain layer: `CalculateCheckoutTotal` is a standalone business calculation and is unit tested. **Auth**, **products**, and **cart** do not need domain layers; their current behavior is straightforward login, product retrieval, and cart persistence without additional business rules.

## Dependency inversion example

`CheckoutViewModel` depends on the `CartRepository` and `CheckoutRepository` contracts. `main.dart` injects `CartRepositoryImpl` and `CheckoutRepositoryImpl`, so the ViewModel does not depend on those implementations.

## Intentionally not abstracted

There is no extra interface around `LocalStorage` or `SharedPreferences`. `LocalStorage` already centralizes the small string-storage API; another abstraction would add indirection without a useful second implementation.
