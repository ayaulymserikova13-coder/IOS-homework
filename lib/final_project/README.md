# CHIC

A women's fashion store built with Flutter, Dart and Material 3 for Mobile Development at Narxoz. Guests can browse, save favorites and fill their bag. Checkout requires a demo account. No payments, deliveries or transmission of checkout details take place.

## Run

From the repository root with a Flutter SDK matching the root pubspec and a connected Android or iOS device, run

```sh
flutter pub get
flutter run -t lib/final_project/main.dart
```

CHIC shares the native runners, launcher branding and application ID with the coursework. The default Dart entry point is unchanged.

## Native splash and launcher

The **flutter_native_splash** development dependency generates Android and iOS launch resources from `flutter_native_splash.yaml` and the `assets/final_project/splash*.png` monograms. The system appearance selects the native light or dark background before Flutter loads the saved app theme. Android 12 and later use separate artwork. To regenerate after changing the source files, run these commands from the repository root.

```sh
flutter pub get
dart run flutter_native_splash:create
```

Android splash files live under `android/app/src/main/res/drawable*` and `values*`. The custom launcher icons remain in `mipmap-*/ic_launcher.png`. iOS uses `ios/Runner/Base.lproj/LaunchScreen.storyboard` with LaunchImage and LaunchBackground in `ios/Runner/Assets.xcassets`. AppIcon contains the existing iOS launcher icons.

## Screens

- **Home** loads six fashion categories from [DummyJSON](https://dummyjson.com/products?limit=0). Search waits 400 ms after typing and combines with the category filter. Pull down to refresh or tap Retry after a failed request.
- **Product** shows the gallery, rating, expandable details and USD price. Tap a photo for full-screen zoom. The size guide uses demo measurements, independent of stock.
- **Favorites** keeps saved pieces in sync with the catalog.
- **Shopping bag** groups items by product ID and size. Canceling sign-in preserves the guest bag. After signing in from Checkout, choose Add items to merge quantities and continue checkout, or Keep separate to view the account bag. The wishlist never transfers. After saving the confirmed order, CHIC clears the bag and offers Continue shopping or My orders.
- **Profile** offers sign-in, Dark mode and About CHIC. Personal information, My orders and sign-out appear only for signed-in customers.
- **My orders** stores local snapshots per DummyJSON account ID. Each history starts at CH-1001 and keeps the original internal IDs. Earlier guest orders stay separate and hidden. Phone numbers, addresses and checkout names are never included.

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

`main.dart` loads preferences before rendering. **provider** registers ChangeNotifiers with MultiProvider. The UI watches changes and reads providers in callbacks. **http** fetches the catalog in one request and handles authentication. **shared_preferences** stores the theme, name and full product snapshots as local data under the chic prefix. Writes are queued. **flutter_secure_storage** keeps the access token and confirmed account ID, name and email in one record. The password is never stored. **flutter_test** supports unit and widget tests. The root pubspec also contains dependencies used by other coursework.

## Demo sign-in

In Profile use the public DummyJSON account `emilys` with password `emilyspass`. Reopen the app online to validate the token with `/auth/me`, then sign out. An expired session requires another login.

CHIC uses the numeric account ID for local bags, favorites, display names and orders. Dark mode is shared. Earlier shared lists are copied into missing guest keys only. A temporary transfer record lets CHIC finish clearing the original guest bag after an interruption without adding items twice. Signing in from Profile never transfers data.

## Deep Linking

CHIC opens a catalog item by its DummyJSON ID using `chic://store/product/{id}`. Install CHIC on the Android Emulator and connect it to the internet. Run the first command with CHIC closed, then run the others while it is open.

### Blue Frock (ID 162)

`chic://store/product/162` opens the Blue Frock details page in Tops.

```sh
adb shell am start -a android.intent.action.VIEW -d "chic://store/product/162" com.example.ios_homework
```

### Blue Women's Handbag (ID 172)

`chic://store/product/172` opens the Blue Women's Handbag details page in Bags.

```sh
adb shell am start -a android.intent.action.VIEW -d "chic://store/product/172" com.example.ios_homework
```

### Black Women's Gown (ID 177)

`chic://store/product/177` opens the Black Women's Gown details page in Dresses.

```sh
adb shell am start -a android.intent.action.VIEW -d "chic://store/product/177" com.example.ios_homework
```

Repeat the last command and press Back once. The catalog should appear. Replace `177` with `x` or `99999` to check that invalid and missing products show “Product not found”.

## Tests

```sh
dart format lib/final_project test/final_project
flutter analyze lib/final_project
flutter test test/final_project
```

### Kill App & Restart

1. As a guest, save a favorite, add two sizes of a dress, increase one quantity and enable Dark Mode. Fully close CHIC. Reopen offline and check both lists, badges and total. Photos may show placeholders.
2. Reconnect and use Retry on Home. Sign in through Profile, change your display name and save different items. Close and reopen online to verify the account lists, initials and checkout name.
3. Close and reopen offline. If the network or server is unavailable, CHIC uses the last confirmed secure record for local lists and marks the profile offline. An older token-only installation needs one successful online validation first.
4. Reconnect and open Personal information, My orders or Checkout to retry verification. Order submission checks the session again. A missing token, HTTP 401/403 or logout returns to guest data without deleting saved lists.

## Screenshots

Captured on a Pixel 6a emulator running Android 14 with a DummyJSON demo account.

| Home | Product details | Favorites |
| :---: | :---: | :---: |
| ![CHIC home and dress catalog](../../assets/final_project/screenshots/home.png) | ![Product gallery with size M selected](../../assets/final_project/screenshots/product.png) | ![Wishlist with two dresses](../../assets/final_project/screenshots/favorites.png) |

| Shopping bag | Checkout | Profile · Dark mode |
| :---: | :---: | :---: |
| ![Shopping bag and order total](../../assets/final_project/screenshots/cart.png) | ![Demo checkout form](../../assets/final_project/screenshots/checkout.png) | ![Profile in dark mode](../../assets/final_project/screenshots/profile-dark.png) |
