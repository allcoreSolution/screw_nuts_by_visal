# OnScrewNuts

**Developed by Vishal Chauhan**

2D physics screw-sort & layered-plate puzzle game built with Flutter (Android, iOS, Desktop, Web).

## Features
- **6 Progression Tiers & 95 Handcrafted Levels (+ Endless Mode 96+):**
  - **Easy (1–10):** Translucent acrylic glass boards & core sorting mechanics
  - **Intermediate (11–20):** Artistic bottles, lotus, carved wood planks, dreamcatchers & pendants
  - **Advanced (21–35):** Royal gold filigree, mandalas, mosaic plates & Palace Crest boss (L35)
  - **Expert (36–55):** Curved wood knots, festive diyas, rangoli, flower bouquets, bridges & towers (Bosses L45 & L55)
  - **Master (56–75):** Brushed steel-on-carved-wood silhouettes (`Panda Cub`, `Palm Island`, `Fairy Castle`, `Spider Acrobat`, `Pirate Ranger`, `Mythic Warrior`, Bosses L65 & L75) + Golden Key & Padlock mechanics
  - **Legend (76–95+):** Frozen Ice-Seal screws (2-tap shatter), multi-key lock chains, all 8 screw colors & Bosses (L85, L95)
- **Non-Linear Level & Tier Unlock System:** Unlock individual levels or entire tiers early via coins or rewarded-ad hooks
- **Animated Boosters & Custom Audio:**
  - **Drill:** Animated drill moves to waiting dock and bores an extra hole with synced audio
  - **Hammer:** Animated hammer swings and shatters a targeted glass/plate with crack effects
  - **Broom:** Animated brush sweeps waiting-dock screws clean with synced sweep audio & sparkles
- **13 Live Themes:** Classic, Night, Ocean, Candy, Forest, Sunset, Space, Workshop, Royal Velvet, Festive Warmth, Steel & Timber, Royal Master, and Obsidian Legend
- **Full Game Loop:** Main menu, filterable level select (stars & badges), shop, settings, 7-day daily rewards, real pause + app-lifecycle freeze, and persistent progress via `shared_preferences`

## Before Release (Account Configuration)
1. **Ads:** Add `google_mobile_ads`, subclass `AdService` (`lib/services/ad_service.dart`), and configure AdMob IDs in `AndroidManifest.xml` / `Info.plist`.
2. **In-App Purchases:** Add `in_app_purchase`, subclass `PurchaseService` (`lib/services/purchase_service.dart`), and configure product IDs from `ShopCatalog` in Play Console / App Store Connect.
3. **App Identifiers:** Update Android `applicationId` and iOS bundle identifier, and add release app icons & privacy policy URL.

## Run & Test
```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

---
*OnScrewNuts — Developed by Vishal Chauhan*
