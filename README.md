# Matgary

Matgary is a Flutter shopping app for browsing products and managing a cart.

## Features

- Sign in with a demo account.
- Browse products and view product details.
- Add products to a cart, change quantities, and remove items.
- Save the cart on the device.
- Review an order summary and place a simulated order.

## Tech

Flutter and Dart, Material UI, Provider, HTTP, SharedPreferences, and Google Fonts. Product and login data use the DummyJSON API.

## Architecture

The app uses MVVM with Provider: screens read ViewModels, which use repository contracts and implementations. See [ARCHITECTURE.md](ARCHITECTURE.md) for details.

## Run

```sh
flutter pub get
flutter run
```

An internet connection is needed for sign-in and product data.

## Demo login

- Username: `emilys`
- Password: `emilyspass`

Placing an order is simulated; no real payment or order is made.
