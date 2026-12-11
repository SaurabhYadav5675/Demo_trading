# Demo Trading

A Demo trading app for Indian equities, built with Flutter. Sign in with a
phone number, watch ten NSE stocks tick live, build watchlists, stage orders
in a cart, and buy or sell against a virtual wallet. Everything is stored on
the device in SQLite, so no backend or API key is needed.

> Prices are simulated in the app. This is a learning and demo project, not
> real market data or investment advice.

---

## Run the app

### Prerequisites

| Tool                         | Version                                   |
|------------------------------|-------------------------------------------|
| Flutter SDK                  | 3.41 or newer (Dart `^3.11.4`)            |
| Xcode                        | Needed for the iOS simulator (macOS only) |
| Android Studio / Android SDK | Needed for an Android emulator or device  |

Check your setup with:

```bash
flutter doctor
```

### Start

```bash
flutter pub get
flutter run
```

If more than one device is connected, pick one:

```bash
flutter devices
flutter run -d <device-id>
```

### Sign in

| Step          | What to enter                      |
|---------------|------------------------------------|
| Mobile number | Any 10-digit number                |
| OTP           | `1234` (shown under the OTP field) |

A new number goes to sign-up, where you enter a first name (last name and
email are optional). Each new
account starts with a **₹50,000** wallet. The session is remembered, so the
app opens straight to the dashboard next time.

### Tests and checks

```bash
flutter test          # unit and widget tests
dart analyze lib      # static analysis
dart format lib test  # formatting
```

### Reset local data

All data lives on the device. To start fresh, uninstall the app, or wipe the
emulator data.

---

## Features and use cases

The dashboard has five tabs: **Home**, **Holdings**, **Watchlist**, **Cart**
and **Profile**.

### 1. Sign up and login

- Phone number plus a 4-digit OTP (demo OTP `1234`).
- New numbers are sent to sign-up; existing numbers log straight in.
- The session is saved with `shared_preferences`.

**Use case:** try the app as different users on one device. Each user has
their own wallet, holdings, orders and watchlists.

### 2. Home: live market

- Lists the active stocks from SQLite: RELIANCE, TCS, INFY, HDFCBANK,
  ICICIBANK, SBIN, ITC, LT, BHARTIARTL and AXISBANK.
- Prices tick every 100 ms. Each card shows the last price, the change from
  open in rupees and percent, and a green (up) or red (down) colour.
- Tap any stock to open the **Buy / Sell** sheet.

**Use case:** see the market at a glance and start a trade from any stock.

### 3. Buy / Sell sheet

- Switch between Buy and Sell, enter a whole-number quantity, and see the
  live order value, available balance and quantity held.
- **Buy** and **Add to cart** stay disabled until quantity × price is
  greater than zero.
- Checks before an order fills:
    - Buy: the order value must not exceed the wallet balance.
    - Sell: you must hold the stock, and can't sell more than you hold.
- A filled order updates the wallet, holdings and order history in one SQLite
  transaction, then shows a confirmation screen.

**Use case:** place a market order safely, with clear reasons when it is
blocked.

### 4. Holdings: portfolio

- **Summary card:** current value, total P&L (amount and percent), cash and
  invested amount, all updating live.
- **Holding cards:** quantity, average price, current value and P&L for each
  stock.
- **Sorting** (shown when you hold more than one stock):
    - P&L (default, highest first), Value or Symbol.
    - Tap the active chip to flip the direction.
    - In P&L or Value mode, the list re-sorts as prices move. A stock that goes
      from loss to gain moves up on that tick.
- Tap a holding to open the sheet with **Sell** pre-selected.
- Empty state with your cash balance when you hold nothing.

**Use case:** track how the portfolio is doing and find the best or worst
performers.

### 5. Watchlists

- Create named watchlists by picking stocks from the catalog.
- Names are unique per user, ignoring case: "Tech" and "tech" are the same.
  This is checked when you create, edit or rename a list.
- The same stock can't be added to one watchlist twice.
- Switch lists with tabs, rename one inline with the pencil icon, add stocks,
  remove stocks, drag to reorder, or delete the whole list.
- Saved per user in SQLite.

**Use case:** group stocks you follow, such as "Banks" or "IT", and trade
from there.

### 6. Cart

- From the Buy / Sell sheet, **Add to cart** stages an order with its side
  and quantity. Use it again on the same stock to update the staged order.
- Each cart row shows the side (green Buy or red Sell) and quantity, with:
    - **Edit:** reopens the Buy / Sell sheet pre-filled.
    - **Place order:** for example "Buy 5 shares". On success the item leaves
      the cart and the confirmation screen opens.
    - **Remove:** drops the item.
- The cart lives in memory only and clears on logout or app restart.
- The wallet balance is checked when you place the order, not when you add
  it, because prices move.

**Use case:** plan several trades, then place them one by one.

### 7. Profile

- Shows name, mobile and email, with an edit sheet for first name, last name
  and email.
- Shows the wallet balance.
- **Order history:** every filled order with its side, quantity and fill
  price, newest first.
- **Logout** (with a confirmation) clears the session, the cart and the
  in-memory watchlist state.

**Use case:** manage the account and review past trades.

### 8. Stock logos

- Logos are SVG files in `assets/companies/`, named by symbol, for example
  `AXISBANK.svg`.
- The match is **case-sensitive**: `HDFCBANK` looks for `HDFCBANK.svg`.
  When no file matches, the stock shows its initials instead.
- Logos appear on every stock card, the Buy / Sell sheet and order history.

To add a logo, drop `<SYMBOL>.svg` into `assets/companies/` and restart the
app.

---

## How it works

### Architecture

Clean architecture per feature, with `flutter_bloc` cubits for state:

```
lib/
├── main.dart                 # opens SQLite and prefs, preloads catalog and logos
├── core/
│   ├── catalog/              # StockCatalog: active stocks loaded from SQLite
│   ├── market/               # MarketFeed: simulated live prices (one notifier per symbol)
│   ├── providers_di/         # repository and cubit wiring
│   ├── services/
│   │   ├── prefs/            # session storage
│   │   └── sqlite/           # database and table definitions
│   ├── theme/                # AppColors (single colour palette), AppTheme
│   ├── utils/                # Money (integer paise), text styles
│   └── widgets/              # QuoteStockCard, StockLogo, app bar, bottom nav
├── features/
│   ├── auth/                 # login, sign-up, session
│   ├── home/                 # market list (data / domain / presentation)
│   ├── trading/              # wallet, holdings, orders, cart, order placement
│   ├── holdings/             # portfolio screen and sorting
│   ├── watchlist/            # watchlists
│   ├── cart/                 # cart screen, Buy / Sell sheet, confirmation
│   ├── profile/              # profile, edit profile, order history
│   └── dashboard/            # bottom-tab shell
└── startup/                  # splash and setup screens
```

### Data storage (SQLite)

| Table              | Holds                                                                                 |
|--------------------|---------------------------------------------------------------------------------------|
| `users`            | Profile and wallet balance (REAL, in rupees)                                          |
| `stocks`           | Symbol, company name, opening price (paise). The 10 stocks are seeded on first launch |
| `watchlist_groups` | Watchlist names per user, unique ignoring case                                        |
| `watchlist_items`  | Stocks in each watchlist, in order                                                    |
| `holdings`         | Quantity and total investment (paise) per stock; the average price is derived         |
| `orders`           | Every filled order                                                                    |

Only live prices come from the in-app feed. Everything else is read from
SQLite.

### Money

Prices and order values are integer **paise**, wrapped in a `Money` type, to
avoid floating-point rounding. The wallet is stored in rupees and converted
at the edge.

### Performance notes

- **Per-stock price updates:** each stock has its own `ValueNotifier`, so a
  tick repaints only the cards showing that stock.
- **Hidden tabs:** the dashboard wraps hidden tabs in
  `TickerMode(enabled: false)`. Their cards show a still snapshot instead of
  listening to ticks.
- **Holdings:**
    - Each row updates its own P&L and value.
    - The list rebuilds only when the sort order changes. Rows are keyed by
      symbol, so a reorder moves existing rows instead of recreating them.
    - The summary card listens only to stocks you hold.
- **One stock read:** the stock list is read from SQLite once. That result
  feeds both the Home screen and the shared catalog.

---

## Tech stack

| Package              | Use                             |
|----------------------|---------------------------------|
| `flutter_bloc`       | Cubits and dependency injection |
| `sqflite`            | Local database                  |
| `shared_preferences` | Login session                   |
| `flutter_svg`        | Company logos                   |
| `pinput`             | OTP input                       |
| `fluttertoast`       | Toast messages                  |
| `gap`                | Spacing                         |
