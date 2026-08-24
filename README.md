# Spice Market Web

Responsive Flutter Web frontend for the Spice Market API.

## Backend

The website uses the existing API:

https://spice-market-api.onrender.com/api/v1

The browser never receives Supabase credentials.

## Features

- Responsive desktop/tablet/mobile layout
- Market overview
- Search
- Auction/Market filters
- Skeleton loading
- Cached last-known prices
- Background refresh
- Retry on failure
- Manual refresh
- Light/dark/system theme

## Run locally

```bash
flutter pub get
flutter run -d chrome
```

## Production build

```bash
flutter clean
flutter pub get
flutter build web --release
```

Deploy the generated `build/web` directory to a static host.

## Render Static Site

Use:

Build Command:
```bash
flutter pub get && flutter build web --release
```

Publish Directory:
```text
build/web
```

If your Render workspace does not provide Flutter in its build environment, build the web output locally and deploy `build/web` through a static host such as Cloudflare Pages.
