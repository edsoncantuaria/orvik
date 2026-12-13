# Orvik

Field service orders that work without signal. A technician sees the day
route, opens each job sheet, ticks the checklist, photographs before and
after, uses parts from stock, collects the client signature and charges —
offline first, syncing when the signal returns, with conflicts shown
instead of silently overwritten.

Visual identity: deep-olive field with the day route as the page —
numbered stops on a dashed road, light stamped job sheets, lime
contained to the action, Barlow self-hosted.

![Landing](capturas/landing-1440.png)
![Day route](capturas/rota-1440.png)
![Job sheet](capturas/os-390.png)

## What is inside

- **Flutter app** (`app/`): Android, web and iOS (compiled in CI on a
  macOS runner, no codesign). Day route as the main screen, bottom bar on
  the phone, rail on wide screens. Own components only: selector sheet,
  calendar sheet, photo source sheet, confirm modal, toast and status
  stamp. Barlow, self-hosted. pt-BR, English and Spanish (gen-l10n, ARB),
  impersonal copy.
- **API** (`server/`): Hono on Node with `node:sqlite`. Manager and
  technician accounts, HttpOnly session cookie plus bearer token kept in
  secure storage on the device, password recovery by SMTP.
- **Field operation**: clients with facade photo, equipments with photo,
  parts with stock, work orders with checklist, before/after photos
  (camera or gallery), on-screen signature, travel and work time, agenda
  and day route with a configurable external map link.
- **Offline sync**: edits apply locally and queue on the device; the sync
  endpoint applies each mutation once and returns version conflicts,
  which stay visible on the sheet.
- **Money**: quotes approved by the client through a signed link; charges
  via Pix (BR Code payload), Mercado Pago or Stripe, 1–12 installments,
  partial payments, signed webhooks and receipts. CSV reports for orders
  and charges.

## Run it

Requirements: Node 24+, Flutter stable.

```bash
# API
cd server && npm ci && npm start          # http://localhost:8787

# App (web)
cd app && flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:8787

# App (Android)
flutter run --dart-define=API_URL=http://10.0.2.2:8787
```

Configuration is by environment only; see `.env.example`. Payment
providers, SMTP and the map link template are chosen there — without
SMTP, password recovery fails visibly instead of pretending.

Optional fictional demo data:

```bash
SEED_EMAIL=you@example.com SEED_PASSWORD=choose-a-password npm --prefix server run seed
```

## Verify

```bash
npm run check        # server typecheck + flutter analyze
npm test             # Vitest (API) + flutter test (unit/widget)
npm run build:web    # release web build, capped at 2 GB, no daemon
npm run test:e2e     # Playwright against the web build + real API
npm run screenshots  # regenerates capturas/ at 1440 and 390
```

CI runs the same checks, builds the APK as an artifact on Ubuntu and
compiles iOS on a macOS runner (`--no-codesign`; that proves the target
compiles, it is not a signed store build).

## Layout

```text
app/       Flutter app (lib/src/screens, lib/l10n ARB files)
server/    Hono API (src/auth, ops, billing, payments) + Vitest
e2e/       Playwright spec, demo harness and screenshot script
capturas/  Current screenshots at 1440 and 390
docs/      Architecture and decisions
```

More: [architecture](docs/architecture.md) ·
[decisions](docs/decisions.md) · [Português](README.pt-BR.md) ·
[Español](README.es.md)
