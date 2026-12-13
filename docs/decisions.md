# Decisions

- **Name**: Orvik — coined, short, works in PT/EN/ES. Checked against the
  portfolio identity table and existing repositories; no collision there.
  Domain registration is a separate, paid step and was not done.
- **Identity**: deep olive field (hue ~109) on the landing and the wide
  rail, dense neutral app with olive/lime as contained accent, Barlow as
  the single family (self-hosted, OFL). Form: job sheet with a rotated
  status stamp and the day route as a numbered line of stops. Navigation:
  standard bottom bar on the phone, rail on wide web. Anti-patterns: hero
  in two columns, identical card grid, default sidebar, pastel field,
  cloned semantic trio (states carry icon + label, never color alone).
- **State management**: a single `ChangeNotifier` (`AppState`) instead of
  Riverpod/BLoC. The app has one session, one route cache and one offline
  queue; a framework would add ceremony without removing complexity. The
  store is the only place that talks to the API and persistence.
- **Offline storage**: shared preferences JSON (route cache + mutation
  queue) instead of a local SQL database, because the same code must run
  on Android and web. The queue format is versioned by `baseVersion` per
  entity, which is what makes conflicts detectable.
- **Backend**: Hono + `node:sqlite`, no ORM. One file database, WAL,
  explicit SQL scoped by company. Uploads go to a local directory behind
  `UPLOAD_DIR`; swapping to object storage only touches `saveImage`.
- **Payments by env**: Pix payload is generated locally (BR Code with
  CRC16); Mercado Pago and Stripe checkouts are real API calls when their
  keys exist, and a clear 503 when they do not. Tests use doubles only.
- **Map**: no embedded map and no invented geolocation. The route stop
  links out through `MAP_LINK_TEMPLATE` with the typed address.
- **i18n**: gen-l10n with `app_en.arb` as template, `app_pt.arb`,
  `app_pt_BR.arb` and `app_es.arb`; first-person copy where the user is
  the one speaking ("I am on my way", "Estou a caminho").
- **Semantics opt-in**: `?semantics=1` forces the accessibility tree on
  web, which the Playwright suite and screenshots use; it is also what a
  screen-reader user gets when enabling accessibility.
