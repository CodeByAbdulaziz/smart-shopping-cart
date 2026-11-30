# Smart Shopping Cart

**Smart Shopping Cart graduation project** — a Flutter and Dart multi-store
shopping demonstration.

**For academic reference only**

Demo website: [SmartCart](https://smartcart-grad-2026-9f27.web.app/)

## Project overview

SmartCart opens with a store selector for the existing supermarket and a new
equipment and electronics catalog. Both experiences share product discovery,
QR product links, and shopping tools in a responsive interface with English
and Arabic support. Firebase Authentication supports optional user accounts,
and Firebase Hosting serves the web application. Guests can browse and complete
the existing simulated checkout.

## Current features

- **Store selector:** choose between the original green supermarket and a
  separate blue equipment and electronics store; the store switch stays
  available while shopping.
- **Product browsing and details:** store-specific categories, keyword search,
  brand and availability filters, price ranges and sorting, product details,
  related products, and responsive product cards.
- **Separate shopping carts:** supermarket and equipment products use isolated
  carts and local persistence keys.
- **Catalog data** includes cleared grocery photographs, individually credited AI-generated product visuals, licensed equipment photographs and two labeled demo illustrations. Five previously retired equipment IDs retain their original removal notices. See the [image audit](docs/image-audit.md) and the [local build instructions](docs/catalog-update.md#editing-and-local-review).
  The [catalog research index](docs/catalog-update.md) links to every record,
  source, review date, image license and unresolved detail.
- **Store map:** a scalable demo floor plan with fixed shelf locations,
  obstacle-checked route previews, product search, and zoom/pan controls.
  Geometry and product locations are maintained in `lib/data/store_layout.dart`;
  routing is separate in `lib/services/store_route_finder.dart`.
- **QR product links:** product URLs open the corresponding details page.
  Opening or scanning a link does not automatically add an item; shoppers
  choose **Add to cart**.
- **Digital shopping cart:** manage quantities, remove products, and review
  totals before checkout.
- **Firebase Authentication:** optional email/password registration, sign-in,
  sign-out, password reset, and profile display names when configured.
- **Profile settings and language selection:** English and Arabic, including
  right-to-left layouts.
- **Order history and simulated receipt:** demonstration checkout without
  payment processing. Order history is stored locally per user and does not
  synchronize across devices.
- **Firebase Hosting:** the demonstration website is available at the link above.

## Planned integrations

- **YOLO customer tracking:** planned computer vision research for the smart
  cart; not implemented as a connected feature in this prototype.
- **Raspberry Pi and camera integration:** planned hardware connection for
  product recognition and cart interaction.
- **Automatic scan-to-cart integration:** planned authenticated robot events
  that add recognized products to a paired shopping session.

The repository includes local robot interfaces, a simulator, and a proposed
integration contract. Physical hardware and a production robot backend are
not connected. See [Raspberry Pi integration](RASPBERRY_PI_INTEGRATION.md).

## Technology and structure

| Location | Purpose |
| --- | --- |
| `lib/` | Flutter application, Dart models, screens, services, and localization |
| `lib/data/demo_products.dart` | Existing supermarket product catalog |
| `lib/data/equipment_products.dart` and `lib/data/workshop_products.dart` | Electronics and workshop catalogs |
| `assets/` | Product photographs and bundled fonts |
| `web/` | Web entry point, manifest, and icons |
| `test/` | Existing application and integration-contract tests |
| `tool/` | Development utilities, QR tools, verification scripts, and simulator |
| `pubspec.yaml` / `pubspec.lock` | Dependency declarations and locked versions |
| `firebase.json` | Existing Firebase Hosting configuration |
| `firebase-config.example.json` | Empty configuration template |

The project uses Flutter, Dart, Firebase Core and Authentication, local
preferences, QR scanning, and PDF receipt/label utilities. The Dart SDK
constraint and exact dependency versions are recorded in `pubspec.yaml`
and `pubspec.lock`.

## Academic source copy

This repository contains a source snapshot. Local Firebase configuration,
environment files, credentials, logs, backups, build output, deployment caches,
and editor state are excluded. The configuration example contains no values.
Authentication configuration is supplied through Dart environment definitions;
without it, the application uses guest authentication mode.

The live demo has its own configuration. Publishing this repository does not
deploy the app or change Firebase Authentication or Hosting settings.
Some existing tools are intended for live verification and can modify test
accounts when deliberately executed; they are included as source references.

Checkout prices and availability are demonstration values. Product details
record the evidence and gaps for the matching variant. Check the current package
for expiry and allergen information. See
[image sources](IMAGE_SOURCES.md) for product image attribution. Existing font
license notices remain with the bundled fonts and apply to those assets only.
No open-source license is granted for this project.
