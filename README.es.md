# Orvik

Órdenes de servicio de campo que funcionan sin señal. El técnico ve la
ruta del día, abre cada ficha, marca la lista de verificación, fotografía
antes y después, usa piezas del inventario, recoge la firma del cliente y
cobra — sin conexión primero, sincronizando cuando vuelve la señal, con
el conflicto visible en vez de una sobrescritura silenciosa.

Identidad visual: campo oliva profundo con la ruta del día como página —
paradas numeradas en un camino punteado, fichas claras selladas y lima
contenido en la acción, Barlow autoalojada.

![Landing](capturas/landing-1440.png)
![Ruta del día](capturas/rota-1440.png)
![Ficha de la orden](capturas/os-390.png)

## Qué incluye

- **App Flutter** (`app/`): Android, web e iOS (compilado en CI en un
  runner macOS, sin codesign). Ruta del día como pantalla principal,
  barra inferior en el teléfono y riel en web ancha. Solo componentes
  propios: selector, calendario, fuente de foto, modal de confirmación,
  aviso y sello de estado. Barlow autoalojada. pt-BR, inglés y español
  (gen-l10n, ARB), textos impersonales.
- **API** (`server/`): Hono en Node con `node:sqlite`. Cuentas de gestor
  y técnico, cookie de sesión HttpOnly más token en almacenamiento seguro
  del equipo, recuperación de contraseña por SMTP.
- **Operación de campo**: clientes con foto de la fachada, equipos con
  foto, piezas con inventario, órdenes con lista de verificación, fotos
  de antes/después (cámara o galería), firma en pantalla, tiempo de
  desplazamiento y ejecución, agenda y ruta del día con enlace de mapa
  externo configurable.
- **Sincronización sin conexión**: la edición vale al instante en el
  equipo y entra en la cola; el endpoint aplica cada mutación una vez y
  devuelve el conflicto de versión, visible en la ficha.
- **Dinero**: presupuesto aprobado por el cliente con enlace firmado;
  cobro Pix (payload BR Code), Mercado Pago o Stripe, 1–12 cuotas, pago
  parcial, webhook firmado y recibo. Informes CSV de órdenes y cobros.

## Cómo ejecutar

Requisitos: Node 24+, Flutter estable.

```bash
cd server && npm ci && npm start          # http://localhost:8787
cd app && flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:8787
flutter run --dart-define=API_URL=http://10.0.2.2:8787   # Android
```

Configuración solo por entorno; ver `.env.example`. Proveedores de pago,
SMTP y la plantilla de enlace de mapa se eligen allí — sin SMTP, la
recuperación de contraseña falla de forma visible.

Demostración opcional con datos ficticios:

```bash
SEED_EMAIL=usted@ejemplo.com SEED_PASSWORD=elija-una-clave npm --prefix server run seed
```

## Verificación

```bash
npm run check        # typecheck del servidor + flutter analyze
npm test             # Vitest (API) + flutter test
npm run build:web    # build web release, tope de 2 GB, sin daemon
npm run test:e2e     # Playwright sobre el build web + API real
npm run screenshots  # regenera capturas/ en 1440 y 390
```

CI ejecuta las mismas comprobaciones, genera el APK como artefacto en
Ubuntu y compila iOS en un runner macOS (`--no-codesign`; prueba que el
objetivo compila, no es un build firmado de tienda).

Más: [arquitectura](docs/architecture.md) ·
[decisiones](docs/decisions.md) · [English](README.md) ·
[Português](README.pt-BR.md)
