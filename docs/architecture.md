# Architecture

```text
Flutter app (Android / web / iOS)
  lib/main.dart            entry, locale, semantics opt-in (?semantics=1)
  lib/src/theme.dart       dispatch-board identity tokens, tabular numbers
  lib/src/widgets.dart     own components: button, field, stamp, selector,
                           calendar, photo source, confirm, toast
  lib/src/models.dart      typed mirrors of the API payloads
  lib/src/api.dart         HTTP client, bearer token, multipart upload
  lib/src/store.dart       AppState (ChangeNotifier): session, cache,
                           offline mutation queue, sync + conflicts
  lib/src/screens/         landing, auth, shell/route, order sheet,
                           agenda, clients, stock, billing, settings
  lib/l10n/                ARB: en (template), pt, pt_BR, es
        |  HTTPS JSON, bearer token / HttpOnly cookie
Hono API (Node, server/)
  src/auth.ts              register, login, recovery (SMTP), team, company
  src/ops.ts               clients, equipments, parts, work orders, route,
                           offline sync with visible conflicts
  src/billing.ts           quotes (signed approval link), charges, partial
                           payments, signed webhooks, receipts, CSV
  src/payments.ts          Pix BR Code, Mercado Pago and Stripe checkouts,
                           webhook signature verification
  src/db.ts                node:sqlite schema, WAL, foreign keys
```

## Offline-first contract

1. The route of the day is cached on the device (shared preferences, works
   on Android and web) and rendered before any network answer.
2. Status changes and checklist toggles apply locally at once. When the
   request fails, a mutation `{id, type, entityId, baseVersion, payload}`
   is persisted in the queue.
3. `POST /api/sync` applies each mutation id once (idempotent replay) and
   checks `baseVersion` against the server version. A mismatch does not
   overwrite: the order gets a `conflict_note`, the response lists the
   conflict, and the app shows it on the sheet and in Settings.
4. Photos, signature and parts need connectivity in this version; they
   fail visibly instead of pretending to be queued.

## Security notes

- Passwords: scrypt with per-user salt. Session tokens and password-reset
  tokens are stored hashed (SHA-256), expire, and reset tokens are
  single-use. Login and recovery are rate limited.
- The web build receives an HttpOnly session cookie; the app also keeps
  the bearer token in secure storage (Keychain/Keystore on mobile).
- Public quote approval links are HMAC-signed and expire in 30 days.
- Payment webhooks verify signatures (Stripe `t/v1`, Mercado Pago
  manifest HMAC, Pix PSP HMAC) before applying money.
- Every query is scoped by `company_id`; managers gate team, stock
  creation, quotes and charges.

## Builds

Local Android/web builds are capped at 2 GB with
`systemd-run --user --scope -p MemoryMax=2G -p MemorySwapMax=0`, Gradle
daemon off and `-Xmx1g`. The web release build uses `--no-wasm-dry-run`
(the dry run alone exceeds the cap). The debug APK builds inside the cap;
the release APK (AOT + Gradle in one scope) exceeds 2 GB on the
development machine, so the release artifact is produced by CI.
