import { serve } from '@hono/node-server';
import { createApp } from './app.js';
import { loadConfig } from './config.js';
import { openDb } from './db.js';
import { createMailer } from './mail.js';

const config = loadConfig();
const app = createApp({ db: openDb(config.dbPath), config, mailer: createMailer(config) });

serve({ fetch: app.fetch, port: config.port }, (info) => {
  process.stdout.write(`orvik-server ouvindo em http://localhost:${info.port}\n`);
});
