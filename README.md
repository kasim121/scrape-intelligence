# Scrape Intelligence

Flutter app for the Into the Scrape-Verse hackathon (WeMakeDevs x Bright Data).

It scrapes one public product page and shows the data as a product card.

**Live:** https://scrape-intel-kasim.web.app
**Video:** https://youtu.be/3f_5TcSYFqI
**Collector ID:** `c_mt0e2taf22tsir2jsj`
**Page:** https://shopalto.xyz/product/aurora-wireless-headphones

## What I did

Shopalto is not in the Bright Data library, so I made my own collector.

First run I only got name and price. Then I used Scraper Studio to heal the same collector. After heal I also got description, photo, and rating. Same Collector ID. I did not make a new scraper.

The app can call `POST /dca/trigger_immediate` and `GET /dca/get_result`. If there is no API token, it shows the saved result in `assets/sample_run.json`. Open the Self-heal tab to see the before and after JSON.

## Screenshots

Live scrape (5 fields):

![Live scrape](docs/live-scrape-dark.png)

Self-heal (2 fields, then 5 fields, same ID):

![Self-heal](docs/self-heal-dark.png)

## Commands I used

In this order: login, create, first run (2 fields), heal, second run (5 fields). Same Collector ID after create.

```bash
npx -p @brightdata/cli bdata login --api-key YOUR_TOKEN
npx -p @brightdata/cli bdata scraper create https://shopalto.xyz/product/aurora-wireless-headphones "Extract two fields: product name and price"
npx -p @brightdata/cli bdata scraper run c_mt0e2taf22tsir2jsj https://shopalto.xyz/product/aurora-wireless-headphones --pretty
npx -p @brightdata/cli bdata scraper heal c_mt0e2taf22tsir2jsj "Add description, image_url, and rating. Keep product_name and price." --url https://shopalto.xyz/product/aurora-wireless-headphones --auto-approve --auto-save --pretty
npx -p @brightdata/cli bdata scraper run c_mt0e2taf22tsir2jsj https://shopalto.xyz/product/aurora-wireless-headphones --pretty
```

`--auto-save` is needed. Without it, heal preview can look right but `run` still returns only two fields.

## Run the app

```bash
flutter pub get
flutter run -d chrome
```

That uses the saved snapshot. No token needed.

Live scrape (do not commit the token):

```bash
flutter run -d chrome --dart-define=BRIGHT_DATA_API_TOKEN=YOUR_TOKEN
```

Chrome can block the Bright Data API (CORS). If that happens, run on Android instead.

## AI I used

Bright Data's AI Agent made the scraper template (`create` / `heal`). I used Cursor to help write the Flutter app. I checked the Collector ID and the live CLI runs myself.

## Public data

Only [shopalto.xyz](https://shopalto.xyz). No login. No personal data.

## License

MIT
