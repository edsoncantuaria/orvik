# Decisions

- **Name**: Orvik — coined, short, works in PT/EN/ES. Checked against the
  portfolio identity table and existing repositories; no collision there.
  Domain registration is a separate, paid step and was not done.
- **Identity**: dispatch board ("quadro de despacho") — deep charcoal-blue
  structural band (`#1E2A32`) on the top bar and landing, cold work paper
  (`#EEF1F2`/`#F7F9FA`), ink `#17242B`, contained safety orange (`#C75109`)
  reserved for primary actions and next stop, Heebo self-hosted (OFL, weight
  cap 600, radius cap 6, no decorative shadow). Form: day board in columns by
  technician with collapsible lateral job-sheet inspector on wide screens,
  ordered route list with primary state action on mobile, flat status chips
  with icon + label (no rotated stamp, no numbered navigation). Navigation:
  thin top bar on wide web, bottom bar on phone with route first.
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
  `app_pt_BR.arb` and `app_es.arb`; neutral copy in interface labels ("On the way", "A caminho").
- **Semantics opt-in**: `?semantics=1` forces the accessibility tree on
  web, which the Playwright suite and screenshots use; it is also what a
  screen-reader user gets when enabling accessibility.
