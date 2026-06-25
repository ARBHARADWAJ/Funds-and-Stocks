# Implementation Plan

## Goal
Create web‑scraping utilities to fetch live stock and mutual‑fund data, store historical records for both, and generate PNG chart snapshots for sharing.

## User Review Required
[!IMPORTANT] The plan introduces network calls and data parsing. Confirm acceptable data sources and any API usage limits.

## Open Questions
- Preferred data source(s) for stocks and mutual funds: Indian sources needed (e.g., NSE India, BSE India, Moneycontrol, Screener.in). We'll research and finalize.
- Frequency of historical data updates: Provide data for 5 years, 3 years, 1 year, 6 months, 3 months, 1 week, and 24 h in that order.
- Licensing or attribution requirements: Uncertain; we'll ensure compliance with source terms and add required attributions.
- Desired chart style: Offer line charts as default and candlestick charts as an optional view.

## Proposed Changes
---
### Data Layer
#### [NEW] lib/src/data/remote_data_service.dart
- Implements HTTP requests using `http` package.
- Functions: `fetchStockQuote(String symbol)`, `fetchMutualFundInfo(String symbol)`, `fetchHistorical(String symbol, DateTime start, DateTime end)`.
- Parses JSON/HTML as needed.

#### [MODIFY] lib/src/data/database_helper.dart
- Add tables `stock_history` and `mf_history` with columns: `id`, `symbol`, `date`, `price`, `nav`.
- Methods to insert and query historical records.

---
### Business Logic
#### [NEW] lib/src/repository/market_repository.dart
- Exposes methods to get latest data, set alerts, and retrieve historical data for UI.

---
### UI Layer
#### [MODIFY] lib/src/ui/alert_page.dart
- Add UI for configuring upward/downward price thresholds for stocks and MF.

#### [NEW] lib/src/ui/chart_page.dart
- Builds a chart using `fl_chart` and provides a button to export as PNG via `screenshot` package.

---
### Assets & Dependencies
- Add `http`, `html`, `fl_chart`, `screenshot`, `path_provider` to `pubspec.yaml`.
- Ensure permissions for internet access in Android/iOS manifests.

## Verification Plan
### Automated Tests
- Unit tests for `RemoteDataService` parsing sample HTML/JSON.
- Integration tests for repository storing historical data.

### Manual Verification
- Run app, set a stock symbol, verify live price displayed.
- Navigate to chart page, generate PNG, confirm file saved and shareable.

## Timeline
- Implement data service & DB schema (2 days).
- Build repository & UI components (2 days).
- Testing & bug fixes (1 day).

---

### Design & Branding
- Logo & icons convey time, perspective, urgency, love, favorables, money utilization, peace of mind.
- Use a harmonious gradient palette: deep blue (trust), amber (urgency), teal (calm), gold (money), pink (love).
- Create custom icon set using Material icons with color overlays.
- Apply theme via `ThemeData` with `colorScheme` reflecting these moods.
- Use animated transitions to emphasize urgency and peace of mind.
