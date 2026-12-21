# Orvik

Field service orders that work without signal. Dispatchers schedule the
day on a per-technician board with a collapsible side inspector;
technicians follow the ordered route on mobile, open each job sheet,
tick the checklist, photograph before and after, deduct parts from
stock, collect the client signature and charge — offline first, syncing
when the signal returns, with version conflicts shown on the sheet
instead of silently overwritten.

Visual identity: **dispatch board** — deep charcoal-blue structural band
(`#1E2A32`) on the top bar and landing, cold work paper (`#EEF1F2`), ink
`#17242B`, and contained safety orange (`#C75109`) reserved for the
primary action and the next stop. Self-hosted Heebo typography (SIL OFL
1.1), Flutter Material Icons package glyphs, and custom controls
throughout.

![Landing](capturas/landing-1440.png)
![Day dispatch board](capturas/rota-1440.png)
![Mobile job sheet](capturas/os-390.png)

## What is inside

- **Flutter app** (`app/`): Android, web and iOS (`--no-codesign` on a
  macOS CI runner; iOS does not build locally on Linux). Thin charcoal
  top bar on wide web with a collapsible lateral job-sheet inspector;
  bottom bar on mobile with the route first and a primary state action.
  Custom identity controls (selector sheet, calendar sheet, time picker,
  photo source sheet, confirm dialog, tabs, tooltip and toast). pt-BR,
  English and Spanish (`gen-l10n`, ARB) with bundled `flag-icons` SVGs
  and impersonal copy.
- **API** (`server/`): Hono on Node 24+ with `node:sqlite`. Manager and
  technician roles with per-company isolation, `HttpOnly` session cookie
  (with `Secure` enabled automatically when `PUBLIC_BASE_URL` uses
  `https://`) plus bearer token in device secure storage, cookie-aware
  logout, and SMTP password recovery.
- **Field operations**: clients with facade photos, equipment with
  photos, parts with stock tracking (automatic deduction when used on a
  work order), checklists, before/after photos (camera or gallery),
  on-screen signature, travel and work timers, rescheduling/cancellation,
  and a configurable external map link (`MAP_LINK_TEMPLATE`).
- **Offline sync**: edits and completions enter a local versioned queue
  (`baseVersion`); when connectivity returns, each mutation is applied
  once without duplication, and version mismatches surface on the job
  sheet so nothing typed or photographed is lost.
- **Quotes, billing and reports**: public signed-link pages for client
  quote approval (no account required) and password reset; billing via
  Pix (BR Code with CRC16), Mercado Pago or Stripe, 1–12 installments,
  partial payments, charge cancellation preserving already-paid amounts,
  signed idempotent webhooks, receipts, and CSV reports for orders and
  charges.

## Honest limits

- **Offline & conflicts**: the app caches the route and queues mutations
  locally; if another device updates the same order on the server, the
  conflict is surfaced on the job sheet instead of silently overwriting.
- **Env-driven providers**: Pix, Mercado Pago, Stripe and SMTP are
  configured solely through environment variables. Without credentials,
  requests fail visibly (HTTP 503) rather than faking receipts or emails.
- **iOS target**: the repository keeps the iOS project and macOS CI
  compile check (`--no-codesign`), while signed store builds and local
  compilation require macOS/Xcode.

## Run locally

Requirements: Node 24+, stable Flutter.

```bash
# API (http://localhost:8787)
cd server && npm ci && npm start

# Web app
cd app && flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:8787

# Android emulator
flutter run --dart-define=API_URL=http://10.0.2.2:8787
```

Optional fictional demo seed (testing only, never enabled by default in
production):

```bash
SEED_EMAIL=demo@example.com SEED_PASSWORD=choose-a-password npm --prefix server run seed
```

## Environment and production

See `.env.example` for all variables:

- `PORT`, `DB_PATH` (SQLite in WAL mode), `UPLOAD_DIR` (photos and logos
  — back up both in production).
- `APP_SECRET`: required secret for signing sessions and public links;
  keep out of the repository.
- `PUBLIC_BASE_URL`: public base URL; starting with `https://` turns on
  the `Secure` cookie attribute automatically.
- `CORS_ORIGINS`: comma-separated allowed web origins in production
  (leave empty only for local development).
- `MAP_LINK_TEMPLATE`: external map direction URL template.
- `SMTP_*`: password recovery emails.
- `PIX_*`, `MERCADOPAGO_*`, `STRIPE_*`: billing providers and webhook
  secrets.

## Verification

```bash
npm run check        # server typecheck + flutter analyze
npm test             # Vitest (API) + flutter test (unit/widget/sync)
npm run build:web    # release web build capped at 2 GB memory
npm run test:e2e     # Playwright against the web build + real API
npm run screenshots  # regenerates capturas/ at 1440 and 390
```

When port `8787` is busy locally, run E2E on an alternate port:

```bash
E2E_API_PORT=18901 npm run build:web:e2e
E2E_API_PORT=18901 npm run test:e2e
```

## Ecosystem

Orvik runs standalone and exposes REST endpoints and signed, idempotent
webhooks for real cross-product flows without forced coupling:

- **Iltro**: Pix billing and payment reconciliation for completed work
  orders.
- **Ostiva**: turning CRM leads into Orvik clients and work orders via
  `POST /api/clients` and `POST /api/orders`.
- **Nuncia**: reliable delivery of signed, idempotent webhooks for work
  order and billing events.

## Credits

- Landing photo (`app/assets/photos/tecnico-campo.jpg`): *"HVAC
  Technician installing air handler"* by **SuperTech HVAC Services**
  ([Flickr](https://www.flickr.com/photos/192720500@N06/51311243908/)),
  licensed under
  [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0/),
  bundled locally with no CDN.
- **Heebo** font: SIL Open Font License 1.1 (`app/assets/fonts/OFL.txt`).
- Language flags: `flag-icons` (`app/assets/flags/LICENSE-flag-icons.txt`).

More: [architecture](docs/architecture.md) ·
[decisions](docs/decisions.md) · [Português](README.pt-BR.md) ·
[Español](README.es.md)
