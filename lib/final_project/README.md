# CHIC

A women's fashion store built with Flutter, Dart and Material 3 for Mobile Development at Narxoz. Guests can browse, save favorites and fill their bag. Checkout requires a demo account. No payments, deliveries or transmission of checkout details take place.

## Run

From the repository root with a Flutter SDK matching the root pubspec and a connected Android or iOS device, run

```sh
flutter pub get
flutter run -t lib/final_project/main.dart
```

CHIC shares the native runners, launcher branding and application ID with the coursework. The default Dart entry point is unchanged.

## Screens

- **Home** loads six fashion categories from [DummyJSON](https://dummyjson.com/products?limit=0). Search waits 400 ms after typing and combines with the category filter. Pull down to refresh or tap Retry after a failed request.
- **Product** shows the gallery, rating, expandable details and USD price. Tap a photo for full-screen zoom. The size guide uses demo measurements, independent of stock.
- **Favorites** keeps saved pieces in sync with the catalog.
- **Shopping bag** groups items by product ID and size. **Checkout** resumes after sign-in with a prefilled name. Canceling sign-in leaves the bag intact. After saving the confirmed order, CHIC clears the bag and offers Continue shopping or My orders.
- **Profile** offers sign-in, Dark mode and About CHIC. Personal information, My orders and sign-out appear only for signed-in customers.
- **My orders** stores local snapshots per DummyJSON account ID. Each history starts at CH-1001 and keeps the original internal IDs. Earlier guest orders stay separate and hidden. Phone numbers, addresses and checkout names are never included. Display names are separate. The bag and favorites remain shared on the device.

The After Hours campaign uses a bundled photograph. Headings use locally bundled [Bodoni Moda](../../assets/final_project/OFL.txt). The existing `image` package trims transparent margins from product thumbnails.

## Code and dependencies

| Folder | Responsibility |
| --- | --- |
| models | Product and CartItem JSON conversion |
| services | HTTP catalog and login requests, local storage |
| providers | Cart, favorites and profile preferences |
| screens | Tabs, product details, links and checkout |
| widgets | Shared grid, photos, hearts and cart rows |
| theme | Light and dark Material 3 colors |

`main.dart` loads preferences before rendering. **provider** registers ChangeNotifiers with MultiProvider. The UI watches changes and reads providers in callbacks. **http** fetches the catalog in one request and handles authentication. **shared_preferences** stores the theme, name and full product snapshots as local data under the chic prefix. Writes are queued. **flutter_secure_storage** holds only the access token. **flutter_test** supports unit and widget tests. The root pubspec also contains dependencies used by other coursework.

## Demo sign-in and links

In Profile use the public DummyJSON account `emilys` with password `emilyspass`. Reopen the app online to validate the token with `/auth/me`, then sign out. An expired session requires another login. The wishlist and cart belong to the device.

With CHIC installed, try this Android command both after closing the app and while it is running.

```sh
adb shell am start -a android.intent.action.VIEW -d "chic://store/product/177" com.example.ios_homework
```

Expect Black Women's Gown. Go back to the store. Replace 177 with x or 99999 to check invalid and missing items.

## Tests

```sh
dart format lib/final_project test/final_project
flutter analyze lib/final_project
flutter test test/final_project
```

### Kill App & Restart

Save a favorite, add two sizes of a dress, increase one quantity, change the display name and enable Dark Mode. Note the badges and total. Fully close CHIC, turn off networking and reopen it from the launcher. Check both lists, sizes, counts, total, name and theme. Photos may show placeholders. Reconnect and use Retry on Home.

## Screenshots

Pending device capture of Home, Product, Favorites, Cart, Checkout and Profile in dark mode.
