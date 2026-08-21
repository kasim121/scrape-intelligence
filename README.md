# Scrape Intelligence

A self-healing product-data dashboard for **Into the Scrape-Verse** (WeMakeDevs x Bright Data, 17–23 August 2026).

Bright Data Scraper Studio reads public product pages. Flutter shows the structured JSON. When the schema had to grow, the scraper healed **in place**. The Collector ID never changed.

**Collector ID:** `c_mt0e2taf22tsir2jsj`

## What judges should see

1. **Create + run** — custom Scraper Studio collector, not a pre-built library scraper. `shopalto.xyz` is not in the Bright Data library.
2. **Self-heal** — started with `product_name` + `price`, healed to also return `description`, `image_url`, and `rating`. Same `c_*` ID.
3. **Downstream** — this Flutter app triggers `POST /dca/trigger_immediate` and reads `GET /dca/get_result`.
4. Open the **Self-heal** tab for the before/after JSON.

## Screenshots

**Live scrape** — verified 5-field snapshot from `assets/sample_run.json`. Collector ID is on the dashboard and copyable.

Dark | Light
--- | ---
![Live scrape, dark theme](docs/live-scrape-dark.png) | ![Live scrape, light theme](docs/live-scrape-light.png)

**Self-heal** — same collector, 2 fields before and 5 fields after. The Collector ID never changed.

Dark | Light
--- | ---
![Self-heal, dark theme](docs/self-heal-dark.png) | ![Self-heal, light theme](docs/self-heal-light.png)

## Tracks this is built for

- **Web-Slinger** — custom Scraper Studio collector, not a library scraper. Collector ID is on the dashboard and copyable.
- **Spider-Sense** — small layers (config, client, model, UI). HTTP client is disposed. Token never in git. Tests cover the 2-field vs 5-field schema and the heal tab.
- **Suit-Up** — dark product card, collector banner, heal timeline, iPad-friendly max width, copy ID, honest empty/error states.

## What was generated vs written

Bright Data's AI Agent generated the **scraper template** (via `bdata scraper create` / `heal`). This repository's Flutter code is the product on top: config, HTTP client, dashboard, and heal timeline.

AI coding assistance (Cursor) was used to scaffold the app. The Collector ID, heal loop, and API wiring were verified against live CLI runs.

## Prerequisites

- Flutter 3.35+ / Dart 3.9+ (tested on Flutter 3.47.1 / Dart 3.13.1)
- Node.js 20+ (only for the Bright Data CLI, via `npx`)
- A Bright Data account (promo `wemakedevs` in Billing)

## Run the dashboard

```bash
cd scrape-intelligence
flutter pub get
flutter run -d chrome
```

Without a token, **Live scrape** still shows the verified snapshot from `assets/sample_run.json`. That is enough for a UI demo.

To scrape live (token stays on your machine, never in git):

```bash
flutter run -d chrome --dart-define=BRIGHT_DATA_API_TOKEN=YOUR_TOKEN
```

Chrome may block the Bright Data API (CORS). If a live run fails in the browser, use Android:

```bash
flutter run -d android --dart-define=BRIGHT_DATA_API_TOKEN=YOUR_TOKEN
```

macOS needs a full Xcode install (`xcodebuild`), not only Command Line Tools.

Never commit `YOUR_TOKEN`. The app reads the token from `--dart-define` only.

## Recreate the scraper flow (CLI)

Every command uses `npx`. Do not install the CLI globally.

```bash
npx -p @brightdata/cli bdata login --api-key YOUR_TOKEN
npx -p @brightdata/cli bdata scraper create https://shopalto.xyz/product/aurora-wireless-headphones "Extract two fields: product name and price"
npx -p @brightdata/cli bdata scraper run c_mt0e2taf22tsir2jsj https://shopalto.xyz/product/aurora-wireless-headphones --pretty
npx -p @brightdata/cli bdata scraper heal c_mt0e2taf22tsir2jsj "Add description, image_url, and rating. Keep product_name and price." --url https://shopalto.xyz/product/aurora-wireless-headphones --auto-approve --auto-save --pretty
npx -p @brightdata/cli bdata scraper run c_mt0e2taf22tsir2jsj https://shopalto.xyz/product/aurora-wireless-headphones --pretty
```

If heal preview looks right but `run` still returns two fields, the template was not saved to production. `--auto-save` is required.

## Public data only

Demo target: [shopalto.xyz](https://shopalto.xyz) (hackathon demo store). No login, paywall, or personal data.

## License

MIT
