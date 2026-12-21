# Orvik

Órdenes de servicio de campo que funcionan sin señal. El gestor organiza
el día en un tablero por técnico con inspector lateral plegable; el
técnico sigue la ruta ordenada en el teléfono, abre cada ficha, marca la
lista de verificación, fotografía antes y después, descuenta piezas del
inventario, recoge la firma del cliente y cobra — sin conexión primero,
sincronizando al volver la señal, con conflicto de versión visible en la
ficha en vez de sobrescritura silenciosa.

Identidad visual: **tablero de despacho** — franja estructural carbón
azulado (`#1E2A32`) arriba y en la landing, papel frío (`#EEF1F2`) en el
trabajo, tinta `#17242B` y naranja de seguridad contenido (`#C75109`)
reservado a la acción primaria y a la próxima parada. Tipografía Heebo
autoalojada (SIL OFL 1.1), iconos del paquete Material Icons de Flutter
y controles propios.

![Landing](capturas/landing-1440.png)
![Tablero del día](capturas/rota-1440.png)
![Ficha de la orden en móvil](capturas/os-390.png)

## Qué incluye

- **App Flutter** (`app/`): Android, web e iOS (`--no-codesign` en un
  runner macOS en CI; en Linux el objetivo iOS no compila). Franja
  superior fina carbón en web ancha con inspector lateral plegable de la
  ficha; barra inferior en móvil con la ruta primero y acción primaria
  por estado. Controles propios en la identidad (selector, calendario,
  selector de hora, fuente de foto, confirmación, pestañas, tooltip y
  aviso). pt-BR, inglés y español (`gen-l10n`, ARB) con banderas
  `flag-icons` locales y textos impersonales.
- **API** (`server/`): Hono en Node 24+ con `node:sqlite`. Roles de
  gestor y técnico con aislamiento por empresa, cookie de sesión
  `HttpOnly` (con `Secure` automático cuando `PUBLIC_BASE_URL` usa
  `https://`) más bearer en almacenamiento seguro del equipo, cierre de
  sesión por cookie y recuperación de contraseña por SMTP.
- **Operación de campo**: clientes con foto de fachada, equipos con
  foto, piezas con control de inventario (descuento automático al usarlas
  en una orden), lista de verificación, fotos antes/después (cámara o
  galería), firma en pantalla, tiempos de traslado y ejecución,
  reprogramación/cancelación y enlace de mapa externo configurable
  (`MAP_LINK_TEMPLATE`).
- **Sincronización sin conexión**: ediciones y cierres entran en la cola
  local versionada (`baseVersion`); al volver la señal, cada mutación se
  aplica una sola vez sin duplicar y las divergencias aparecen como
  conflicto visible en la ficha sin perder lo cargado.
- **Presupuesto, cobro e informes**: páginas públicas por enlace firmado
  para aprobación de presupuesto sin cuenta y restablecimiento de clave;
  cobro vía Pix (BR Code con CRC16), Mercado Pago o Stripe, 1–12 cuotas,
  pago parcial, cancelación preservando lo ya pagado, webhooks firmados
  e idempotentes, recibo e informes CSV de órdenes y cobros.

## Límites honestos

- **Sin conexión y conflictos**: la app guarda la ruta en caché y encola
  mutaciones en el equipo; si otro dispositivo modificó la misma orden en
  el servidor, el conflicto aparece en la ficha en lugar de sobrescribir
  silenciosamente.
- **Proveedores por entorno**: Pix, Mercado Pago, Stripe y SMTP se
  configuran solo por variables de entorno. Sin credenciales, la acción
  falla de forma explícita (HTTP 503), nunca simulando recibos ni envíos.
- **Objetivo iOS**: el repositorio mantiene el proyecto iOS y la
  verificación en macOS (`--no-codesign`), pero las compilaciones
  locales y firmadas de tienda requieren macOS/Xcode.

## Cómo ejecutar localmente

Requisitos: Node 24+, Flutter estable.

```bash
# API (http://localhost:8787)
cd server && npm ci && npm start

# App web
cd app && flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:8787

# Emulador Android
flutter run --dart-define=API_URL=http://10.0.2.2:8787
```

Semilla opcional de demostración (solo pruebas locales, nunca activa por
defecto en producción):

```bash
SEED_EMAIL=demo@ejemplo.com SEED_PASSWORD=elija-una-clave npm --prefix server run seed
```

## Entorno y producción

Ver `.env.example` para todas las variables:

- `PORT`, `DB_PATH` (SQLite en modo WAL), `UPLOAD_DIR` (fotos y logos —
  incluir ambos en las copias de seguridad).
- `APP_SECRET`: secreto obligatorio para firmar sesiones y enlaces
  públicos; mantener fuera del repositorio.
- `PUBLIC_BASE_URL`: URL pública; si comienza con `https://`, activa el
  atributo `Secure` en la cookie de sesión.
- `CORS_ORIGINS`: orígenes web permitidos separados por coma en
  producción (dejar vacío solo en desarrollo local).
- `MAP_LINK_TEMPLATE`: plantilla del enlace de ruta externa.
- `SMTP_*`: correos de recuperación de contraseña.
- `PIX_*`, `MERCADOPAGO_*`, `STRIPE_*`: proveedores de cobro y secretos
  de webhook.

## Verificación

```bash
npm run check        # typecheck del servidor + flutter analyze
npm test             # Vitest (API) + flutter test (unidad/widget/sync)
npm run build:web    # build web release con tope de 2 GB de memoria
npm run test:e2e     # Playwright sobre el build web + API real
npm run screenshots  # regenera capturas/ en 1440 y 390
```

Si el puerto `8787` está ocupado en el equipo, usar un puerto alternativo
en E2E:

```bash
E2E_API_PORT=18901 npm run build:web:e2e
E2E_API_PORT=18901 npm run test:e2e
```

## Ecosistema

Orvik funciona de forma independiente y expone API REST y webhooks
firmados e idempotentes para integraciones reales sin acoplamiento
forzado:

- **Iltro**: cobro Pix y conciliación de pagos a partir de órdenes
  concluidas.
- **Ostiva**: conversión de prospectos del CRM en clientes y órdenes de
  servicio mediante `POST /api/clients` y `POST /api/orders`.
- **Nuncia**: entrega confiable de webhooks firmados e idempotentes para
  eventos de órdenes y cobros.

## Créditos

- Foto de la landing (`app/assets/photos/tecnico-campo.jpg`): *"HVAC
  Technician installing air handler"* por **SuperTech HVAC Services**
  ([Flickr](https://www.flickr.com/photos/192720500@N06/51311243908/)),
  bajo licencia
  [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0/),
  incluida localmente sin CDN.
- Fuente **Heebo**: SIL Open Font License 1.1 (`app/assets/fonts/OFL.txt`).
- Banderas de idioma: `flag-icons` (`app/assets/flags/LICENSE-flag-icons.txt`).

Más: [arquitectura](docs/architecture.md) ·
[decisiones](docs/decisions.md) · [English](README.md) ·
[Português](README.pt-BR.md)
