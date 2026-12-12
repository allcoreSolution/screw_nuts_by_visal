# Google Play Store Launch Guide — OnScrewNuts

**Package ID:** `com.allcore.onscrewnuts`  
**Version:** `1.0.0` (Version Code `1`)  
**Publisher / Organization:** Allcore Solution  
**Developer:** Vishal Chauhan  
**Privacy Policy URL:** `https://allcoresolution.github.io/PrivacyPolicyOnScrewNuts/`  
**Privacy Policy Repo:** `https://github.com/allcoreSolution/PrivacyPolicyOnScrewNuts`

---

## 1. Basic App Details (Play Console → Create App)
- **App Name (max 30 chars):** `OnScrewNuts: Screw Puzzle` *(25 chars)*
- **Default Language:** `English (United States) – en-US`
- **App or Game:** `Game`
- **Free or Paid:** `Free`

---

## 2. Main Store Listing Copy (Copy-Paste Ready)

### Short Description (75 / 80 chars)
```text
Unscrew bolts, sort colorful nuts & solve 500 handcrafted 3D screw puzzles!
```

### Full Description (ASO-Optimized, Play Store Policy Safe)
```text
Twist, sort, and unlock your way through 500 handcrafted screw-and-plate puzzles in OnScrewNuts!

Ready to test your logic and precision? OnScrewNuts is a relaxing yet brain-teasing 3D screw-sort puzzle game where every bolt counts. Tap colorful screws to unscrew them into matching color boxes, drop layered glass and metal plates with real 2D physics, and clear the board!

KEY FEATURES
• 500 Handcrafted Levels Across 6 Tiers: Progress from Beginner (1–50) and Intermediate (51–120) through Advanced (121–220), Expert (221–320), Master (321–420), and Legend (421–500) — including special Boss Boards!
• Satisfying Physics & Layered Mechanics: Drop curved glass plates, unlock key-locked bolts, crack ice screws, and master intricate mechanical layouts.
• 3 Powerful Boosters:
  - Power Drill: Drill an extra waiting hole whenever space gets tight.
  - Glass Hammer: Smash blocking glass plates to free trapped screws.
  - Magic Broom: Sweep all waiting holes clean in one smooth move.
• Daily Rewards & Progression: Claim daily coin streaks and a Day 7 Grand Reward with bonus coins and a free Hammer.
• Unlockable Themes: Personalize your workshop with Classic Cream, Night Mode, Ocean Breeze, and more.
• Crisp Sound & Tactile Haptics: Enjoy realistic unscrew, drop, drill, shatter, broom, and victory celebration sounds (with instant Sound & Vibration toggles in Settings).
• Play Anytime, Offline Friendly: Your progress, stars, coins, and unlocked tiers save automatically on your device — no account login required.

Can you master all 500 levels and become an OnScrewNuts Legend? Download now and start sorting!

Published by Allcore Solution • Developed by Vishal Chauhan
```

---

## 3. Store Settings & Categorization
- **Category:** `Game` → `Puzzle`
- **Tags (select up to 5):** `Puzzle`, `Brain teaser`, `Casual`, `Single player`, `Offline`
- **Support Email:** *(Enter official Allcore Solution support email)*
- **Website:** `https://allcoresolution.github.io/PrivacyPolicyOnScrewNuts/`

---

## 4. Ready Graphics Assets (`assets/playstore/`)
| Play Console Slot | Required Spec | Local File / Folder |
|---|---|---|
| **App Icon** | `512 × 512 px` 32-bit PNG (`< 1 MB`) | `assets/playstore/playstore_app_icon_512.png` |
| **Feature Graphic** | `1024 × 500 px` 24-bit PNG (`< 15 MB`) | `assets/playstore/playstore_feature_banner_1024x500.png` |
| **7-Inch Tablet Screenshots** | 2–8 PNGs, `1200 × 1920 px` (`< 8 MB`) | `assets/playstore/tablet_7_inch/` *(13 ready — pick top 8)* |
| **10-Inch Tablet Screenshots** | 2–8 PNGs, `1600 × 2560 px` (`< 8 MB`) | `assets/playstore/tablet_10_inch/` *(13 ready — pick top 8)* |
| **Phone Screenshots** | 2–8 PNGs (`ratio ≤ 2:1`, `≥ 1080 px`) | Reuse top 8 from `assets/playstore/tablet_7_inch/` |

**Recommended Top 8 Screenshots to Upload:**
`01_splash_screen.png`, `02_daily_rewards.png`, `03_gameplay_sort_screws.png`, `06_booster_drill.png`, `07_booster_hammer.png`, `08_booster_broom.png`, `09_levels_500_tiers.png`, `11_legend_infinity_vault.png`

---

## 5. App Content & Policy Declarations (Play Console → Policy → App Content)
1. **Privacy Policy:** `https://allcoresolution.github.io/PrivacyPolicyOnScrewNuts/`
   - *Reminder:* Enable GitHub Pages at `https://github.com/allcoreSolution/PrivacyPolicyOnScrewNuts/settings/pages` (`Deploy from a branch` → `main` / `/ (root)` → `Save`).
2. **App Access:** `All functionality in my app is available without any access restrictions`
3. **Ads:** `No, my app does not contain ads` *(change to `Yes` only if Google Mobile Ads SDK is enabled)*
4. **Content Rating (IARC):** Category `Game`, all sensitive questions `No` → Rating: **Everyone / 3+ / PEGI 3**
5. **Target Audience:** `13–15`, `16–17`, `18 and over`
6. **News / Health / Financial / Government Apps:** All `No`
7. **Data Safety:**
   - Collects or shares user data? **No** *(all progress stored locally via `SharedPreferences`)*
8. **Advertising ID:** **No** *(unless AdMob SDK is added later)*

---

## 6. Release Notes (`What's new in this release`)
```text
Welcome to OnScrewNuts v1.0.0!
• 500 handcrafted screw-sort levels across 6 tiers (Beginner to Legend)
• Drill, Hammer & Broom boosters with smooth 3D animations & sound effects
• Daily Rewards streak, unlockable themes & offline-ready progress
```

---

## 7. Build Signed Release `.aab` Commands (Windows PowerShell)
```powershell
# 1. Create your private upload keystore (keep password & .jks file private — never commit to Git)
keytool -genkey -v -keystore C:\Dart\Variables\Flutter\onscrewnuts_updated\onscrewnuts\android\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# 2. Copy android/key.properties.example -> android/key.properties and fill in your passwords

# 3. Build Play Store App Bundle (.aab)
cd c:\Dart\Variables\Flutter\onscrewnuts_updated\onscrewnuts
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```
