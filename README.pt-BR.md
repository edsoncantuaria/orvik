# Orvik

Ordens de serviço de campo que funcionam sem sinal. O gestor despacha o
dia num quadro por técnico com inspetor lateral; o técnico vê a rota em
ordem no celular, abre cada ficha, marca o checklist, fotografa antes e
depois, usa peças do estoque, colhe a assinatura do cliente e cobra —
offline primeiro, sincronizando quando o sinal volta, com conflito de
versão visível na ficha em vez de sobrescrita silenciosa.

Identidade visual: **quadro de despacho** — faixa estrutural carvão
azulado (`#1E2A32`) no topo e na landing, papel frio (`#EEF1F2`) no
trabalho, tinta `#17242B` e laranja de segurança contido (`#C75109`)
reservado à ação primária e ao próximo atendimento. Tipografia Heebo
auto-hospedada (SIL OFL 1.1), ícones do pacote Material Icons do Flutter
e controles próprios sem componentes crus do sistema.

![Landing](capturas/landing-1440.png)
![Quadro do dia](capturas/rota-1440.png)
![Ficha da OS no celular](capturas/os-390.png)

## O que tem dentro

- **App Flutter** (`app/`): Android, web e iOS (`--no-codesign` em runner
  macOS no CI; em Linux o alvo iOS não compila). Faixa superior fina
  carvão no web largo com inspetor lateral colapsável da ficha da OS;
  barra inferior no celular com a rota primeiro e ação primária por
  estado. Controles próprios na identidade (seletor, calendário, seletor
  de horário, fonte de foto, modal de confirmação, abas, tooltip e
  aviso). pt-BR, inglês e espanhol (`gen-l10n`, ARB) com bandeiras
  `flag-icons` embutidas e texto impessoal.
- **API** (`server/`): Hono em Node 24+ com `node:sqlite`. Contas de
  gestor e técnico com isolamento por empresa, cookie de sessão
  `HttpOnly` (com `Secure` automático quando `PUBLIC_BASE_URL` usa
  `https://`) mais bearer em armazenamento seguro no aparelho, logout
  também por cookie e recuperação de senha por SMTP.
- **Operação de campo**: clientes com foto da fachada, equipamentos com
  foto, peças com controle de estoque (baixa automática ao usar na OS),
  checklist, fotos de antes/depois (câmera ou galeria), assinatura na
  tela, tempos de deslocamento e execução, remarcação/cancelamento e
  link de mapa externo configurável (`MAP_LINK_TEMPLATE`).
- **Sincronização offline**: edições e conclusões entram na fila local
  versionada (`baseVersion`); ao voltar o sinal, cada mutação é aplicada
  uma vez sem duplicar e divergências aparecem como conflito visível na
  própria ficha para resolução sem perder o preenchido.
- **Orçamento, cobrança e relatórios**: página pública de orçamento por
  link assinado (aprovação pelo cliente sem conta) e de redefinição de
  senha; cobrança via Pix (payload BR Code com CRC16), Mercado Pago ou
  Stripe, 1–12x, pagamento parcial, cancelamento preservando valores já
  pagos, webhooks assinados e idempotentes, recibo e relatórios CSV de
  ordens e cobranças.

## Limites honestos

- **Offline e conflito**: o app guarda o cache da rota e a fila de
  mutações localmente; se outro aparelho alterou a mesma OS no servidor,
  o conflito é exibido na ficha em vez de sobrescrever silenciosamente.
- **Provedores por ambiente**: Pix, Mercado Pago, Stripe e SMTP são
  configurados exclusivamente por variáveis de ambiente. Sem credenciais
  configuradas, a operação falha de forma explícita (HTTP 503), nunca
  gerando recibo ou envio fictício.
- **Alvo iOS**: o repositório mantém a estrutura iOS e o workflow de
  compilação em macOS (`--no-codesign`), mas builds assinados de loja e
  compilação local dependem de ambiente macOS/Xcode.

## Como rodar localmente

Requisitos: Node 24+, Flutter estável.

```bash
# API (http://localhost:8787)
cd server && npm ci && npm start

# App web
cd app && flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:8787

# App Android (emulador)
flutter run --dart-define=API_URL=http://10.0.2.2:8787
```

Seed opcional de demonstração (apenas para teste local, nunca padrão em
produção):

```bash
SEED_EMAIL=demo@exemplo.com SEED_PASSWORD=escolha-uma-senha npm --prefix server run seed
```

## Ambiente e produção

Veja `.env.example` para todas as variáveis:

- `PORT`, `DB_PATH` (SQLite em modo WAL), `UPLOAD_DIR` (arquivos de foto
  e logo — incluir ambos na rotina de backup).
- `APP_SECRET`: segredo obrigatório para assinatura de sessão e links
  públicos; manter fora do repositório.
- `PUBLIC_BASE_URL`: URL pública da API/app; quando começa com
  `https://`, o cookie de sessão liga `Secure` automaticamente.
- `CORS_ORIGINS`: lista separada por vírgula das origens permitidas do
  app web em produção (deixar vazio apenas em desenvolvimento local).
- `MAP_LINK_TEMPLATE`: modelo do link de rota externa.
- `SMTP_*`: recuperação de senha por e-mail.
- `PIX_*`, `MERCADOPAGO_*`, `STRIPE_*`: provedores de cobrança e
  segredos de webhook.

## Validação

```bash
npm run check        # typecheck do servidor + flutter analyze
npm test             # Vitest (API) + flutter test (unidade/widget/sync)
npm run build:web    # build web release com teto de memória (2 GB)
npm run test:e2e     # Playwright contra o build web + API real
npm run screenshots  # regenera capturas/ em 1440 e 390
```

Se a porta `8787` estiver ocupada no ambiente local, use porta
alternativa no E2E:

```bash
E2E_API_PORT=18901 npm run build:web:e2e
E2E_API_PORT=18901 npm run test:e2e
```

## Ecossistema

O Orvik opera de forma independente e expõe API REST e webhooks
assinados/idempotentes que permitem conectar fluxos reais sem acoplamento
obrigatório:

- **Iltro**: cobrança Pix e conciliação de recebimentos gerados a partir
  de OS concluídas.
- **Ostiva**: conversão de lead/cliente do CRM em cliente e ordem de
  serviço via `POST /api/clients` e `POST /api/orders`.
- **Nuncia**: roteamento e entrega confiável de webhooks assinados e
  idempotentes de eventos de OS e cobrança.

## Créditos

- Foto da landing (`app/assets/photos/tecnico-campo.jpg`): *"HVAC
  Technician installing air handler"* por **SuperTech HVAC Services**
  ([Flickr](https://www.flickr.com/photos/192720500@N06/51311243908/)),
  licenciada sob
  [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0/),
  embutida localmente sem CDN.
- Fonte **Heebo**: SIL Open Font License 1.1 (`app/assets/fonts/OFL.txt`).
- Bandeiras de idioma: `flag-icons` (`app/assets/flags/LICENSE-flag-icons.txt`).

Mais: [arquitetura](docs/architecture.md) ·
[decisões](docs/decisions.md) · [English](README.md) ·
[Español](README.es.md)
