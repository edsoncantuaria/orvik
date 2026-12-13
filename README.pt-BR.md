# Orvik

Ordens de serviço de campo que funcionam sem sinal. O técnico vê a rota
do dia, abre cada ficha, marca o checklist, fotografa antes e depois, usa
peças do estoque, colhe a assinatura do cliente e cobra — offline primeiro, sincronizando quando o sinal volta, com conflito visível em vez de
sobrescrita silenciosa.

Identidade visual: campo oliva profundo com a rota do dia como página —
paradas numeradas numa estrada tracejada, fichas claras carimbadas e
lima contido na ação, Barlow auto-hospedada.

![Landing](capturas/landing-1440.png)
![Rota do dia](capturas/rota-1440.png)
![Ficha da OS](capturas/os-390.png)

## O que tem dentro

- **App Flutter** (`app/`): Android, web e iOS (compilado no CI em runner
  macOS, sem codesign). Rota do dia como tela principal, barra inferior no
  celular e trilho no web largo. Só componentes próprios: seletor,
  calendário, fonte de foto, modal de confirmação, aviso e carimbo de
  status. Barlow self-hosted. pt-BR, inglês e espanhol (gen-l10n, ARB),
  texto impessoal.
- **API** (`server/`): Hono em Node com `node:sqlite`. Contas de gestor e
  técnico, cookie de sessão HttpOnly mais token guardado em armazenamento
  seguro no aparelho, recuperação de senha por SMTP.
- **Operação de campo**: clientes com foto da fachada, equipamentos com
  foto, peças com estoque, OS com checklist, fotos de antes/depois
  (câmera ou galeria), assinatura na tela, tempo de deslocamento e
  execução, agenda e rota do dia com link de mapa externo configurável.
- **Sincronização offline**: a edição vale na hora no aparelho e entra na
  fila; o endpoint de sync aplica cada mutação uma vez e devolve conflito
  de versão, que fica visível na ficha.
- **Dinheiro**: orçamento aprovado pelo cliente por link assinado;
  cobrança Pix (payload BR Code), Mercado Pago ou Stripe, 1–12x,
  pagamento parcial, webhook assinado e recibo. Relatórios CSV de ordens
  e cobranças.

## Como rodar

Requisitos: Node 24+, Flutter estável.

```bash
cd server && npm ci && npm start          # http://localhost:8787
cd app && flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:8787
flutter run --dart-define=API_URL=http://10.0.2.2:8787   # Android
```

Configuração só por ambiente; veja `.env.example`. Provedores de
pagamento, SMTP e o modelo de link de mapa são escolhidos ali — sem
SMTP, a recuperação de senha falha de forma visível.

Demonstração opcional com dados fictícios:

```bash
SEED_EMAIL=voce@exemplo.com SEED_PASSWORD=escolha-uma-senha npm --prefix server run seed
```

## Verificação

```bash
npm run check        # typecheck do servidor + flutter analyze
npm test             # Vitest (API) + flutter test
npm run build:web    # build web release, teto de 2 GB, sem daemon
npm run test:e2e     # Playwright no build web + API real
npm run screenshots  # regenera capturas/ em 1440 e 390
```

O CI roda as mesmas conferências, gera o APK como artefato no Ubuntu e
compila o iOS em runner macOS (`--no-codesign`; prova que o alvo compila,
não é build assinado de loja).

Mais: [arquitetura](docs/architecture.md) ·
[decisões](docs/decisions.md) · [English](README.md) ·
[Español](README.es.md)
