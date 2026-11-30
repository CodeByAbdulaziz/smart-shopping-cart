# SmartCart catalog restoration

Sources checked on **2026-11-28** in Saudi Arabia. There are five supermarket listings and nine equipment listings. Prices and availability shown in SmartCart are demo values. Both maps are demo layouts.

- [Supermarket package evidence and remaining label gaps](grocery-research-addendum.md)
- [Photo sources, licences and remaining image gaps](image-audit.md)
- [Workshop specifications, E008–E010](workshop-research.md)
- [Electronics specifications, E011–E014](electronics-research.md)

## Supermarket

All five grocery listings have allergy and package information, package-dependent expiry guidance and a sourced nutrition or mineral profile. The grocery pages use specific label or retailer limitations when information is missing. The cards and product pages share the same credited product images. The homepage features the milk, juice and water bottles. [Artwork and reference credits](image-audit.md)

P005 appears in the complete supermarket catalog and in Snacks. Its existing public link and scoped alias are `/product/P005` and `/supermarket/product/P005`.

## Equipment retirement

Five original items were removed from the local shopping catalog. Their two URL forms show a removal notice with their original name and ID. Their cart and saved entries are purged when the equipment cart opens. The draft v2 storage still maps its distinct product identities as before. Historical paid/demo order snapshots are preserved.

| Retired ID | Product | Missing model evidence |
| --- | --- | --- |
| E002 | LED Bulb | No socket, wattage or manufacturer part. |
| E003 | Stackable Storage Organizer | No series, dimensions or stacking-system identifier. |
| E004 | Wireless Headphones | No maker, model or revision. |
| E005 | Workshop Safety Glasses | No lens/frame identification or protection markings. |
| E007 | Electric Kettle | No model suffix, capacity or base ratings. |

The retained E001 drill and E006 USB-C charger have project-generated, captioned illustrations. Their design, example dimensions, materials, kit contents and mock 12-month warranty are labeled as demo information in both languages. The historical records supply the names and internal references. Neither identifies a manufacturer model. Actual electrical ratings, battery platforms, charging protocols and warranties require a physical product and its documentation.

## Original equipment history

Rechecked **2026-11-28**. The named Git history and remote main point to archive revision `4f53d52`. The [hosted catalog](https://smartcart-grad-2026-9f27.web.app/equipment/products) and older local Git blob `90ac0fb042fb50f8c33237e8f43d721787b66809` supply the original equipment records. The old source calls the drill a demo concept, marks `SC-D18` as demo, leaves the other six manufacturer models unfilled, and assigns no product photos. A search of local Git objects also found earlier audits documenting the same gaps. Searches by the seven exact internal references and product names did not link any entry to a manufacturer part number, GTIN or supplier SKU. Original product IDs are reserved. The five retired IDs never resolve to another product.

| ID | Original item and demo reference | Manufacturer comparison reviewed | Label needed to establish the exact model |
| --- | --- | --- | --- |
| E001 | Cordless Drill Driver, SC-TOOL-001 / SC-D18 | [Bosch Professional Saudi Arabia](https://www.bosch-professional.com/sa/en/products/gsr-18v-50-06019H5006) uses an explicit model and order number for its drill and offers separate kit variants. SC-D18 supplies no link to those or another drill. | Tool nameplate with maker, model and rated voltage. Battery and kit labels to identify the platform and included components. |
| E002 | LED Bulb, SC-LIGHT-002 | [Signify’s CorePro catalog](https://www.assets.signify.com/is/content/Signify/Assets/philips-lighting/netherlands/20241114-productcatalogus.pdf) shows multiple superficially similar bulbs with different wattages, bases and color temperatures. The demo has no fitting or wattage. | Bulb printing or carton showing brand, part code, socket, voltage, wattage and light specifications. |
| E003 | Stackable Storage Organizer, SC-HOME-003 | [IKEA Saudi Arabia’s stackable catalog](https://www.ikea.com/sa/en/cat/storage-boxes-baskets-10550/f/stackable-storage-boxes-baskets-f-feature--47354/?page=2) has multiple families and sizes. The demo record supplies no distinguishing material, dimensions or lid. | Under-base mark or packaging with maker, item number and size. |
| E004 | Wireless Headphones, SC-ELEC-004 | [Sony Middle East’s model index](https://www.sony-mea.com/en/electronics/support/wireless-headphones-bluetooth-headphones/wh-ch720n/articles/00258104) lists multiple wireless models, including WH-CH520 and WH-CH720N. The demo has no form factor, connectivity details or battery runtime to distinguish even a product family. | Headband or earcup markings, carton or device information screen showing manufacturer, model and revision. |
| E005 | Workshop Safety Glasses, SC-SAFE-005 | [3M’s eye-protection catalog](https://multimedia.3m.com/mws/media/1742279O/3m-securefit-protective-eyewear-product-catalog.pdf?fn=psd-hefb-securefit-protective-eyewear-product-catalog-gbl-en.pdf) distinguishes models by their part numbers, lens options and markings. The demo has no assigned protection rating and retains its demo-unavailable state. | Visible frame and lens markings and carton showing maker, exact model and protection classification. |
| E006 | USB-C Wall Charger, SC-ACC-006 | [Anker’s charger comparison](https://service.anker.com/article-description/The-introduction-of-the-Anker-Nano-511-20W-charger-Anker-511-Charger-Nano-Pro-20W-charger-and-Anker-511-Nano-3-30W-charger) documents distinct 20 W and 30 W products that share USB-C. The demo records only the connector. | Rating label with maker, part number, input and output profiles, and a photo of the plug configuration. |
| E007 | Electric Kettle, SC-HOME-007 | [Philips HD9318/10](https://www.philips.com/c-p/HD9318_10/series-3000-plastic-kettle) and [HD9312/00](https://www.philips.com/c-p/HD9312_00/daily-collection-kettle) show that even kettles with the same nominal capacity can have differing materials and features. The demo supplies no capacity or electrical ratings. | Kettle underside and base nameplates showing maker, full model suffix, voltage and power. Packaging or manual to confirm capacity and safety features. |

The comparisons establish why the descriptions are ambiguous. They supply no shopper-facing specifications for the original listings.

## Identified equipment

The researched products are additional listings. Only the earlier local preview used the original equipment URLs for them. Preview bookmarks for those products now use the IDs on the right.

| Earlier local preview ID | Current ID | Product |
| --- | --- | --- |
| E001 | E008 | KNIPEX Combination Pliers 03 01 200 |
| E002 | E009 | KNIPEX TwinForce 73 71 180 |
| E003 | E010 | iFixit Pro Tech Toolkit IF145-307-4 |
| E004 | E011 | Logitech M185 Swift Grey 910-002235 |
| E005 | E012 | Arduino UNO R3 A000066 |
| E006 | E013 | Raspberry Pi Pico SC0915 |
| E007 | E014 | Raspberry Pi 4 Model B, 4 GB SC0194 |

Equipment cart and saved-product storage migrates from v1 and v2 into `smartcart.cart.equipment.v3`. A v1 original stays under its original ID. A v2 preview item maps to E008–E014. Grocery cart keys, login, language preferences and existing receipt snapshots retain their behavior.

## Editing and local review

Edit grocery records in `lib/data/demo_products.dart`, original equipment in `lib/data/legacy_equipment_products.dart`, and sourced equipment in `lib/data/workshop_products.dart` and `lib/data/equipment_products.dart`. Update the claim-level `ProductSource` entries, review date and source limitations as evidence changes. Register each selected local image in `pubspec.yaml` and supply its source, alt text and credit. Edit departments, aisle and shelf assignments, positions and approach nodes in `lib/data/store_layout.dart`. Keep map routing on the walkable graph.

Run `flutter build web --release --no-web-resources-cdn --dart-define-from-file=firebase-config.json` with the existing local Firebase configuration, then `dart run tool/serve.dart 8080 --loopback`. Open [the local release](http://localhost:8080/). Every catalog image is bundled. A guest-only build can omit the Firebase configuration flag. Run `dart run tool/serve.dart 8081 --gallery` to open the [screenshot gallery](http://localhost:8081/) on loopback. `dart run tool/check_hosting_images.dart` is the Firebase Hosting predeploy hook. It lists each missing permission and exits before Hosting can publish.

The restoration changes the catalog records, image metadata, Arabic translations, product artwork, cards, detail pages and supermarket homepage. The optional archive tool `tool/prepare_review_photos.dart` retrieves and checks the two KNIPEX photographs and the Logitech M185 photograph. The release image list lives in `pubspec.yaml`. The local permission check and the Hosting hook live in `tool/check_hosting_images.dart` and `firebase.json`. The [image manifest](image-audit.md) identifies every asset and its origin.

## Verification

On 28 November 2026, `dart format` passed across 88 Dart files, `flutter analyze` found no issues, all 91 Flutter tests passed, and the release web build succeeded with the project’s existing Firebase configuration. The tests include Git hashes for the five grocery originals, store isolation, retired cart migration, checkout, QR resolution, and obstacle avoidance for every shelf route.

Chrome opened all 28 active product URLs and ten retired URL forms. Each active product image decoded, each available item added to its own cart, and each “Find in store” action selected the item on its store map. The browser also checked Arabic RTL at 320 px. The gallery has 100 direct Chrome captures at 390 × 844 and 1440 × 960 plus four card sheets. All 104 gallery image links returned a PNG. [Local screenshot gallery](http://localhost:8081/) · [Per-product browser checklist](../build/verification/image-audit/checklist.md)

The eight photos flagged on 28 November were replaced with generated product visuals on 29 November. The Hosting image check validates the active files and excludes unused product imagery. [Per-image rights evidence](image-audit.md)

## Public release on 29 November 2026

Published Hosting version `27bd50b4c63a5f58` to the [existing SmartCart site](https://smartcart-grad-2026-9f27.web.app/). Cloud Billing reported `billingEnabled: false` before and after publication.

Formatting, analysis, all 91 Flutter tests, the local robot simulation, the release web build and the predeploy image check passed. Chrome opened every active card and detail page on the local build and the public release at 390 × 844 and 1440 × 960. All eight generated JPEGs matched the reviewed local files byte for byte over HTTPS. The public JavaScript bundle also matched its local SHA-256 digest.

[Public-site browser screenshots](../build/verification/image-audit/hosted/index.html) · [Image generation and attribution record](image-audit.md)

To repeat the public comparison and browser capture using the existing verification Chrome on port 9237, run `dart run --define=VERIFY_HOSTED=true tool/capture_catalog_images.dart`.

## Public grocery photograph update on 29 November 2026

Firebase Hosting release `b9f5ed95ad88aa89` serves real front photographs of the 1 L Almarai milk, 1.3 L NADEC juice, 600 ml Berain water, and the original 48 g Doritos bag. The three bottles also appear on the supermarket homepage. The project owner confirmed public reuse of the supplied photographs and separately cleared the original 48 g Doritos photo. P005 retains both QR destinations, its package facts and its store location. [Live supermarket](https://smartcart-grad-2026-9f27.web.app/supermarket/products) · [Public photo credits](https://smartcart-grad-2026-9f27.web.app/photo-credits.html)

All 91 Flutter tests passed. Formatting, analysis, paired-cart simulation, release compilation and the Hosting image check passed. Local Chrome screenshots cover all 14 cards and details at 390 × 844 and 1440 × 960. The live JavaScript and credits page matched the local SHA-256 hashes, and all 14 live image files matched the reviewed build byte for byte. Cloud Billing reported `billingEnabled: false` after release. [Screenshot gallery](../build/verification/image-audit/hosted/index.html)
