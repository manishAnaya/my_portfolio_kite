# 📱 Kite Portfolio — Flutter App

Personal portfolio management app for your Zerodha account.
Built with **Flutter + Riverpod**, powered by the **Kite Connect Personal API (Free)**.

---

## 📁 Project Structure

```
kite_portfolio/
├── pubspec.yaml
├── android/app/src/main/
│   └── AndroidManifest.xml          # Deep-link intent filter
├── ios/Runner/
│   └── Info.plist                   # URL scheme for OAuth callback
└── lib/
    ├── main.dart                    # App entry — ProviderScope + AppLinksHandler
    │
    ├── core/                        # Framework-level, feature-agnostic code
    │   ├── api/
    │   │   └── kite_api_client.dart         Dio HTTP client for all Kite REST calls
    │   ├── constants/
    │   │   └── app_constants.dart           API keys, base URLs, config values
    │   ├── models/                          One file per domain entity
    │   │   ├── user_model.dart              UserProfile, Margins
    │   │   ├── holding_model.dart           Holding
    │   │   ├── position_model.dart          Position, PositionsData
    │   │   └── order_model.dart             Order
    │   ├── providers/                       Riverpod providers split by concern
    │   │   ├── auth_provider.dart           AuthState + AuthNotifier
    │   │   ├── portfolio_providers.dart     holdings / positions / orders / margins
    │   │   └── filter_providers.dart        sort & filter StateProviders
    │   ├── router/
    │   │   └── app_router.dart              GoRouter + auth redirect guard
    │   ├── storage/
    │   │   └── auth_storage.dart            FlutterSecureStorage session wrapper
    │   ├── theme/
    │   │   ├── app_colors.dart              All color tokens
    │   │   ├── app_text_styles.dart         Mono + label text styles
    │   │   └── app_theme.dart               MaterialApp ThemeData
    │   ├── utils/
    │   │   ├── app_links_handler.dart       Deep-link listener (OAuth callback)
    │   │   └── currency_formatter.dart      INR formatting (full / whole / compact)
    │   └── widgets/                         Core-level reusable widgets
    │       ├── app_error_widget.dart        Friendly error display
    │       └── app_shimmer.dart             Shimmer loading skeleton
    │
    └── features/                    Feature modules
        ├── shared/
        │   └── widgets/
        │       ├── main_shell.dart          Bottom NavigationBar shell
        │       ├── pnl_badge.dart           Compact / expanded P&L badge
        │       ├── section_header.dart      Title + "See all →" row
        │       ├── stock_avatar.dart        Two-letter stock symbol avatar
        │       └── info_card.dart           KiteCard + KiteCardRow helpers
        │
        ├── auth/
        │   └── screens/
        │       ├── login_screen.dart        Zerodha login redirect
        │       └── auth_callback_screen.dart Token exchange after OAuth
        │
        ├── dashboard/
        │   ├── screens/
        │   │   └── dashboard_screen.dart
        │   └── widgets/
        │       ├── portfolio_value_card.dart  Total value + P&L summary
        │       ├── margins_card.dart          Available margin + usage bar
        │       ├── dashboard_holding_row.dart Mini holding row for dashboard
        │       └── dashboard_position_row.dart Mini position row for dashboard
        │
        ├── holdings/
        │   ├── screens/
        │   │   └── holdings_screen.dart     Full list + sort popup
        │   └── widgets/
        │       ├── holding_card.dart        Expanded holding card
        │       └── holdings_summary_bar.dart Invested / current / P&L totals
        │
        ├── positions/
        │   ├── screens/
        │   │   └── positions_screen.dart    Net positions + filter chips
        │   └── widgets/
        │       └── position_card.dart       Position card with direction badge
        │
        ├── orders/
        │   ├── screens/
        │   │   └── orders_screen.dart       Orders list + status filter chips
        │   └── widgets/
        │       └── order_card.dart          Order card with status + fill details
        │
        ├── profile/
        │   ├── screens/
        │   │   └── profile_screen.dart      User info + margins + logout
        │   └── widgets/
        │       ├── margins_detail_card.dart Detailed margin rows + utilisation bar
        │       ├── access_card.dart         Exchange / product / order-type chips
        │       └── about_card.dart          App / API / tech stack info
        │
        └── ai_analysis/
            ├── providers/
            │   └── ai_analysis_provider.dart  StateNotifier + Claude API call + prompts
            ├── screens/
            │   └── ai_analysis_screen.dart    Menu → loading → result flow
            └── widgets/
                ├── ai_banner.dart             Header banner with holdings count
                ├── analysis_type_button.dart  Tappable analysis option card
                ├── analysis_result_card.dart  Rendered Claude response
                └── ai_disclaimer.dart         SEBI disclaimer box
```

---

## 🚀 Setup (3 steps)

### 1 — Create a Kite Connect Personal app

- Go to [https://developers.kite.trade/apps](https://developers.kite.trade/apps)
- Click **Create new app → Personal** (free, instant)
- Set **Redirect URL** → `kiteportfolio://callback`
- Copy your **API Key** and **API Secret**

### 2 — Add your credentials

Open `lib/core/constants/app_constants.dart`:

```dart
const String kKiteApiKey    = 'YOUR_API_KEY';
const String kKiteApiSecret = 'YOUR_API_SECRET';

// Optional — for AI Analysis tab
const String kClaudeApiKey  = 'YOUR_CLAUDE_API_KEY';
```

### 3 — Run

```bash
flutter pub get
flutter run          # Android or iOS
```

---

## 🔑 OAuth Flow

```
Tap "Login with Zerodha"
        │
        ▼
Browser → kite.zerodha.com/connect/login?api_key=...
        │
        ▼  (user enters credentials + TOTP)
Kite redirects → kiteportfolio://callback?request_token=XXX&status=success
        │
        ▼
AppLinksHandler catches URI → navigates to /auth/callback
        │
        ▼
POST /session/token  checksum = SHA256(api_key + request_token + api_secret)
        │
        ▼
access_token saved to FlutterSecureStorage (AES-256 / Keychain)
        │
        ▼
Navigate to /dashboard ✅
```

Tokens expire at **midnight IST** every day. The app detects expiry and
redirects to the login screen automatically.

---

## 🤖 AI Analysis — How It Works

Your live holdings snapshot is sent as JSON to **Claude** with a
context-aware prompt per analysis mode:

| Mode | What Claude analyses |
|---|---|
| Portfolio Health | Winners, losers, concentration, overall verdict |
| Diversification | Sector spread, over-concentration, gaps |
| Risk Assessment | Volatile/loss positions, liquidity, risk rating |
| Rebalancing | Profit-booking, averaging, exit, and sizing |

> **Security note**: For production, proxy the Claude API call through
> your own backend — never ship a raw API key in a mobile binary.

---

## 📦 Key Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `go_router` | Navigation + deep-link routing |
| `dio` | Kite Connect HTTP client |
| `http` | Claude API calls |
| `flutter_secure_storage` | Encrypted token storage |
| `app_links` | OAuth deep-link handling |
| `url_launcher` | Open Kite login in browser |
| `shimmer` | Loading skeleton animation |
| `intl` | Indian number / date formatting |
| `crypto` | SHA-256 for session checksum |

---

## ⚠️ Disclaimer

This app is for personal use only. The AI analysis feature does not
constitute SEBI-registered investment advice. Always consult a registered
investment advisor before making financial decisions.
