# Contributing

1. Run the API (`cd server && npm ci && npm start`) and the app
   (`cd app && flutter pub get && flutter run -d chrome
   --dart-define=API_URL=http://localhost:8787`).
2. Before opening a pull request, run `npm run check`, `npm test` and,
   when the change touches the web flow, `npm run test:e2e`.
3. Keep files under 500 lines, add tests for behavior changes, and
   regenerate `capturas/` when the interface changes
   (`npm run screenshots`).
4. New user-facing text goes into all ARB files in `app/lib/l10n/`
   (en, pt, pt_BR, es), impersonal voice; first person only in legal consent.
