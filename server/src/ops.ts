import { Hono } from 'hono';
import {
  num, ownedBy, readBody, requireGestor, requireUser, saveImage, str, validDate, validTime,
  type AppDeps, type Ctx, type Env,
} from './ctx.js';
import { all, newId, nowIso, one, run, type Db } from './db.js';

type Row = Record<string, unknown>;

const camel = (row: Row): Row => Object.fromEntries(
  Object.entries(row).map(([k, v]) => [k.replace(/_([a-z])/g, (_, ch: string) => ch.toUpperCase()), v]));

function orderFull(db: Db, id: string): Row | null {
  const order = one<Row>(db,
    `SELECT o.*, c.name AS client_name, c.photo_path AS client_photo, c.address AS client_address,
            c.phone AS client_phone, e.name AS equipment_name, e.photo_path AS equipment_photo,
            u.name AS technician_name
     FROM work_orders o JOIN clients c ON c.id = o.client_id
     LEFT JOIN equipments e ON e.id = o.equipment_id
     LEFT JOIN users u ON u.id = o.technician_id WHERE o.id = ?`, id);
  if (!order) return null;
  const checklist = all<Row>(db,
    'SELECT * FROM checklist_items WHERE order_id = ? ORDER BY position', id).map(camel);
  const photos = all<Row>(db,
    'SELECT * FROM order_photos WHERE order_id = ? ORDER BY created_at', id).map(camel);
  const parts = all<Row>(db,
    `SELECT op.*, p.name AS part_name, p.sku FROM order_parts op
     JOIN parts p ON p.id = op.part_id WHERE op.order_id = ? ORDER BY op.created_at`, id).map(camel);
  return { ...camel(order), checklist, photos, parts };
}

const STATUSES = ['agendada', 'a_caminho', 'em_execucao', 'pausada', 'concluida', 'cancelada'];

export function opsRoutes(deps: AppDeps): Hono<Env> {
  const app = new Hono<Env>();
  const { db } = deps;
  for (const prefix of ['/clients', '/equipments', '/parts', '/work-orders', '/route', '/sync']) {
    app.use(`${prefix}/*`, requireUser(deps));
    app.use(prefix, requireUser(deps));
  }
  const companyId = (c: Ctx): string => c.get('user').company_id;

  // ---- clientes (foto da fachada) ----
  app.get('/clients', (c) => c.json({
    clients: all<Row>(db, 'SELECT * FROM clients WHERE company_id = ? ORDER BY name', companyId(c)).map(camel),
  }));
  app.post('/clients', async (c) => {
    const body = await readBody(c);
    if (!str(body.name)) return c.json({ error: 'nome_obrigatorio' }, 422);
    const id = str(body.id) || newId();
    run(db, `INSERT INTO clients (id, company_id, name, document, phone, email, address, notes, created_at, updated_at)
             VALUES (?,?,?,?,?,?,?,?,?,?)`,
      id, companyId(c), str(body.name), str(body.document), str(body.phone), str(body.email),
      str(body.address), str(body.notes), nowIso(), nowIso());
    return c.json({ client: camel(one<Row>(db, 'SELECT * FROM clients WHERE id = ?', id) as Row) }, 201);
  });
  app.put('/clients/:id', async (c) => {
    const body = await readBody(c);
    const current = one<Row>(db, 'SELECT * FROM clients WHERE id = ? AND company_id = ?',
      (c.req.param('id') as string), companyId(c));
    if (!current) return c.json({ error: 'nao_encontrado' }, 404);
    run(db, `UPDATE clients SET name=?, document=?, phone=?, email=?, address=?, notes=?,
             updated_at=?, version=version+1 WHERE id=?`,
      str(body.name, String(current.name)), str(body.document), str(body.phone), str(body.email),
      str(body.address), str(body.notes), nowIso(), (c.req.param('id') as string));
    return c.json({ client: camel(one<Row>(db, 'SELECT * FROM clients WHERE id = ?', (c.req.param('id') as string)) as Row) });
  });
  app.post('/clients/:id/photo', async (c) => photoUpload(deps, c, 'clients', (c.req.param('id') as string)));

  // ---- equipamentos (foto) ----
  app.get('/equipments', (c) => {
    const clientId = c.req.query('clientId');
    const rows = clientId
      ? all<Row>(db, 'SELECT * FROM equipments WHERE company_id = ? AND client_id = ? ORDER BY name', companyId(c), clientId)
      : all<Row>(db, 'SELECT * FROM equipments WHERE company_id = ? ORDER BY name', companyId(c));
    return c.json({ equipments: rows.map(camel) });
  });
  app.post('/equipments', async (c) => {
    const body = await readBody(c);
    if (!str(body.name) || !str(body.clientId)) return c.json({ error: 'dados_invalidos' }, 422);
    if (!ownedBy(db, 'clients', str(body.clientId), companyId(c))) return c.json({ error: 'cliente_invalido' }, 422);
    const id = str(body.id) || newId();
    run(db, `INSERT INTO equipments (id, company_id, client_id, name, brand, model, serial, notes, created_at, updated_at)
             VALUES (?,?,?,?,?,?,?,?,?,?)`,
      id, companyId(c), str(body.clientId), str(body.name), str(body.brand), str(body.model),
      str(body.serial), str(body.notes), nowIso(), nowIso());
    return c.json({ equipment: camel(one<Row>(db, 'SELECT * FROM equipments WHERE id = ?', id) as Row) }, 201);
  });
  app.post('/equipments/:id/photo', async (c) => photoUpload(deps, c, 'equipments', (c.req.param('id') as string)));

  // ---- pecas / estoque ----
  app.get('/parts', (c) => c.json({
    parts: all<Row>(db, 'SELECT * FROM parts WHERE company_id = ? ORDER BY name', companyId(c)).map(camel),
  }));
  app.post('/parts', async (c) => {
    const denied = requireGestor(c); if (denied) return denied;
    const body = await readBody(c);
    if (!str(body.name)) return c.json({ error: 'nome_obrigatorio' }, 422);
    if (Math.trunc(num(body.stock)) < 0 || Math.trunc(num(body.priceCents)) < 0) {
      return c.json({ error: 'dados_invalidos' }, 422);
    }
    const id = str(body.id) || newId();
    run(db, `INSERT INTO parts (id, company_id, sku, name, unit, stock, min_stock, price_cents, created_at, updated_at)
             VALUES (?,?,?,?,?,?,?,?,?,?)`,
      id, companyId(c), str(body.sku), str(body.name), str(body.unit, 'un'),
      Math.trunc(num(body.stock)), Math.trunc(num(body.minStock)),
      Math.trunc(num(body.priceCents)), nowIso(), nowIso());
    return c.json({ part: camel(one<Row>(db, 'SELECT * FROM parts WHERE id = ?', id) as Row) }, 201);
  });
  app.post('/parts/:id/stock', async (c) => {
    const denied = requireGestor(c); if (denied) return denied;
    const body = await readBody(c);
    const current = one<Row>(db, 'SELECT * FROM parts WHERE id = ? AND company_id = ?',
      (c.req.param('id') as string), companyId(c));
    if (!current) return c.json({ error: 'nao_encontrado' }, 404);
    const delta = Math.trunc(num(body.delta));
    if (Number(current.stock) + delta < 0) return c.json({ error: 'estoque_negativo' }, 409);
    run(db, `UPDATE parts SET stock = stock + ?, updated_at = ?, version = version + 1
             WHERE id = ? AND company_id = ?`,
      delta, nowIso(), String(current.id), companyId(c));
    return c.json({ part: camel(one<Row>(db, 'SELECT * FROM parts WHERE id = ?', String(current.id)) as Row) });
  });
  app.post('/parts/:id/photo', async (c) => photoUpload(deps, c, 'parts', (c.req.param('id') as string)));

  // ---- ordens de servico ----
  app.get('/work-orders', (c) => {
    const date = c.req.query('date');
    const status = c.req.query('status');
    let sql = 'SELECT id FROM work_orders WHERE company_id = ?';
    const params: (string | number)[] = [companyId(c)];
    if (date) { sql += ' AND scheduled_date = ?'; params.push(date); }
    if (status) { sql += ' AND status = ?'; params.push(status); }
    sql += ' ORDER BY scheduled_date, route_order, scheduled_time';
    const ids = all<{ id: string }>(db, sql, ...params);
    return c.json({ orders: ids.map((r) => orderFull(db, r.id)) });
  });
  app.get('/work-orders/:id', (c) => {
    const order = orderFull(db, (c.req.param('id') as string));
    if (!order || order.companyId !== companyId(c)) return c.json({ error: 'nao_encontrado' }, 404);
    return c.json({ order });
  });
  app.post('/work-orders', async (c) => {
    const body = await readBody(c);
    if (!str(body.title) || !str(body.clientId) || !str(body.scheduledDate)) {
      return c.json({ error: 'dados_invalidos' }, 422);
    }
    if (!validDate(str(body.scheduledDate)) || !validTime(str(body.scheduledTime, '08:00'))) {
      return c.json({ error: 'horario_invalido' }, 422);
    }
    if (!ownedBy(db, 'clients', str(body.clientId), companyId(c))
      || (str(body.equipmentId) && !ownedBy(db, 'equipments', str(body.equipmentId), companyId(c)))
      || (str(body.technicianId) && !ownedBy(db, 'users', str(body.technicianId), companyId(c)))) {
      return c.json({ error: 'referencia_invalida' }, 422);
    }
    const id = str(body.id) || newId();
    const count = one<{ n: number }>(db,
      'SELECT COUNT(*) AS n FROM work_orders WHERE company_id = ?', companyId(c)) as { n: number };
    const code = str(body.code) || `OS-${String(count.n + 1).padStart(4, '0')}`;
    run(db, `INSERT INTO work_orders (id, company_id, code, client_id, equipment_id, technician_id,
             title, description, priority, scheduled_date, scheduled_time, route_order, address,
             created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)`,
      id, companyId(c), code, str(body.clientId), str(body.equipmentId) || null,
      str(body.technicianId) || c.get('user').id, str(body.title), str(body.description),
      ['baixa', 'normal', 'alta', 'urgente'].includes(str(body.priority)) ? str(body.priority) : 'normal',
      str(body.scheduledDate), str(body.scheduledTime, '08:00'), Math.trunc(num(body.routeOrder)),
      str(body.address), nowIso(), nowIso());
    const checklist = Array.isArray(body.checklist) ? body.checklist : [];
    checklist.forEach((label, i) => {
      if (typeof label === 'string' && label.trim()) {
        run(db, 'INSERT INTO checklist_items (id, order_id, label, position) VALUES (?,?,?,?)',
          newId(), id, label.trim(), i);
      }
    });
    return c.json({ order: orderFull(db, id) }, 201);
  });

  const ownOrder = (c: Ctx): Row | null => {
    const order = one<Row>(db, 'SELECT * FROM work_orders WHERE id = ? AND company_id = ?',
      (c.req.param('id') as string), companyId(c));
    return order ?? null;
  };

  app.patch('/work-orders/:id', async (c) => {
    const order = ownOrder(c); if (!order) return c.json({ error: 'nao_encontrado' }, 404);
    const body = await readBody(c);
    const status = str(body.status, String(order.status));
    if (!STATUSES.includes(status)) return c.json({ error: 'status_invalido' }, 422);
    if (!validDate(str(body.scheduledDate, String(order.scheduled_date)))
      || !validTime(str(body.scheduledTime, String(order.scheduled_time)))) {
      return c.json({ error: 'horario_invalido' }, 422);
    }
    if (str(body.technicianId) && !ownedBy(db, 'users', str(body.technicianId), companyId(c))) {
      return c.json({ error: 'referencia_invalida' }, 422);
    }
    const startedAt = status === 'em_execucao' && !order.started_at ? nowIso() : (order.started_at as string | null);
    const finishedAt = status === 'concluida' ? nowIso() : (order.finished_at as string | null);
    run(db, `UPDATE work_orders SET status=?, title=?, description=?, scheduled_date=?,
             scheduled_time=?, route_order=?, address=?, technician_id=?,
             travel_minutes=?, execution_minutes=?, started_at=?, finished_at=?,
             conflict_note=NULL, updated_at=?, version=version+1 WHERE id=?`,
      status, str(body.title, String(order.title)), str(body.description, String(order.description)),
      str(body.scheduledDate, String(order.scheduled_date)),
      str(body.scheduledTime, String(order.scheduled_time)),
      body.routeOrder === undefined ? Number(order.route_order) : Math.trunc(num(body.routeOrder)),
      str(body.address, String(order.address)),
      str(body.technicianId) || (order.technician_id as string | null),
      body.travelMinutes === undefined ? (order.travel_minutes as number | null) : Math.trunc(num(body.travelMinutes)),
      body.executionMinutes === undefined ? (order.execution_minutes as number | null) : Math.trunc(num(body.executionMinutes)),
      startedAt, finishedAt, nowIso(), (c.req.param('id') as string));
    return c.json({ order: orderFull(db, (c.req.param('id') as string)) });
  });

  app.post('/work-orders/:id/checklist', async (c) => {
    const order = ownOrder(c); if (!order) return c.json({ error: 'nao_encontrado' }, 404);
    const body = await readBody(c);
    if (!str(body.label)) return c.json({ error: 'dados_invalidos' }, 422);
    const pos = one<{ n: number }>(db,
      'SELECT COUNT(*) AS n FROM checklist_items WHERE order_id = ?', (c.req.param('id') as string)) as { n: number };
    run(db, 'INSERT INTO checklist_items (id, order_id, label, position) VALUES (?,?,?,?)',
      str(body.id) || newId(), (c.req.param('id') as string), str(body.label), pos.n);
    return c.json({ order: orderFull(db, (c.req.param('id') as string)) }, 201);
  });
  app.patch('/work-orders/:id/checklist/:itemId', async (c) => {
    const order = ownOrder(c); if (!order) return c.json({ error: 'nao_encontrado' }, 404);
    const body = await readBody(c);
    const done = body.done === true ? 1 : 0;
    run(db, 'UPDATE checklist_items SET done = ?, done_at = ? WHERE id = ? AND order_id = ?',
      done, done ? nowIso() : null, (c.req.param('itemId') as string), (c.req.param('id') as string));
    run(db, 'UPDATE work_orders SET updated_at = ?, version = version + 1 WHERE id = ?', nowIso(), (c.req.param('id') as string));
    return c.json({ order: orderFull(db, (c.req.param('id') as string)) });
  });

  app.post('/work-orders/:id/photos', async (c) => {
    const order = ownOrder(c); if (!order) return c.json({ error: 'nao_encontrado' }, 404);
    const form = await c.req.formData().catch(() => null);
    const file = form?.get('photo');
    const kindRaw = form?.get('kind');
    const kind = kindRaw === 'antes' || kindRaw === 'depois' ? kindRaw : 'outra';
    const path = await saveImage(deps, companyId(c), file instanceof File ? file : null, null);
    if (!path) return c.json({ error: 'imagem_invalida' }, 422);
    run(db, 'INSERT INTO order_photos (id, order_id, kind, path, caption, created_at) VALUES (?,?,?,?,?,?)',
      newId(), (c.req.param('id') as string), kind, path, str(form?.get('caption')), nowIso());
    return c.json({ order: orderFull(db, (c.req.param('id') as string)) }, 201);
  });

  app.post('/work-orders/:id/signature', async (c) => {
    const order = ownOrder(c); if (!order) return c.json({ error: 'nao_encontrado' }, 404);
    const body = await readBody(c);
    const path = await saveImage(deps, companyId(c), null, str(body.imageBase64) || null);
    if (!path) return c.json({ error: 'assinatura_invalida' }, 422);
    run(db, `UPDATE work_orders SET signature_path = ?, signed_by = ?, updated_at = ?,
             version = version + 1 WHERE id = ?`,
      path, str(body.signedBy), nowIso(), (c.req.param('id') as string));
    return c.json({ order: orderFull(db, (c.req.param('id') as string)) });
  });

  app.post('/work-orders/:id/parts', async (c) => {
    const order = ownOrder(c); if (!order) return c.json({ error: 'nao_encontrado' }, 404);
    const body = await readBody(c);
    const part = one<Row>(db, 'SELECT * FROM parts WHERE id = ? AND company_id = ?',
      str(body.partId), companyId(c));
    const quantity = Math.trunc(num(body.quantity, 1));
    if (!part || quantity < 1) return c.json({ error: 'dados_invalidos' }, 422);
    if (Number(part.stock) < quantity) return c.json({ error: 'estoque_insuficiente' }, 409);
    run(db, 'UPDATE parts SET stock = stock - ?, updated_at = ?, version = version + 1 WHERE id = ?',
      quantity, nowIso(), String(part.id));
    run(db, `INSERT INTO order_parts (id, order_id, part_id, quantity, unit_price_cents, created_at)
             VALUES (?,?,?,?,?,?)`,
      newId(), (c.req.param('id') as string), String(part.id), quantity, Number(part.price_cents), nowIso());
    return c.json({ order: orderFull(db, (c.req.param('id') as string)) }, 201);
  });

  // ---- rota do dia ----
  app.get('/route', (c) => {
    const date = c.req.query('date') ?? new Date().toISOString().slice(0, 10);
    const technicianId = c.req.query('technicianId');
    const ids = technicianId
      ? all<{ id: string }>(db, `SELECT id FROM work_orders WHERE company_id = ? AND scheduled_date = ?
          AND technician_id = ? AND status != 'cancelada' ORDER BY route_order, scheduled_time`,
          companyId(c), date, technicianId)
      : all<{ id: string }>(db, `SELECT id FROM work_orders WHERE company_id = ? AND scheduled_date = ?
          AND status != 'cancelada' ORDER BY route_order, scheduled_time`, companyId(c), date);
    const stops = ids.map((r) => {
      const order = orderFull(db, r.id) as Row;
      const address = String(order.address || order.clientAddress || '');
      return {
        ...order,
        mapUrl: address
          ? deps.config.mapLinkTemplate.replace('{address}', encodeURIComponent(address))
          : null,
      };
    });
    return c.json({ date, stops });
  });

  // ---- sincronizacao offline com conflito visivel ----
  app.post('/sync', async (c) => {
    const body = await readBody(c);
    const mutations = Array.isArray(body.mutations) ? body.mutations : [];
    const applied: string[] = [];
    const conflicts: { mutationId: string; entityId: string; reason: string; serverVersion: number }[] = [];
    for (const raw of mutations as Row[]) {
      const mutationId = str(raw.id); const entityId = str(raw.entityId);
      const type = str(raw.type); const baseVersion = Math.trunc(num(raw.baseVersion));
      const payload = (raw.payload ?? {}) as Row;
      if (!mutationId || !entityId) continue;
      if (one(db, 'SELECT mutation_id FROM sync_log WHERE mutation_id = ?', mutationId)) {
        applied.push(mutationId); continue;
      }
      if (type === 'work_order.update') {
        const order = one<Row>(db, 'SELECT * FROM work_orders WHERE id = ? AND company_id = ?',
          entityId, companyId(c));
        if (!order) {
          conflicts.push({ mutationId, entityId, reason: 'os_nao_encontrada', serverVersion: 0 });
          continue;
        }
        if (Number(order.version) !== baseVersion) {
          const note = `Conflito de sincronizacao: versao do aparelho ${baseVersion}, servidor ${order.version}`;
          run(db, 'UPDATE work_orders SET conflict_note = ? WHERE id = ?', note, entityId);
          conflicts.push({ mutationId, entityId, reason: 'versao_divergente', serverVersion: Number(order.version) });
          continue;
        }
        const status = STATUSES.includes(str(payload.status)) ? str(payload.status) : String(order.status);
        run(db, `UPDATE work_orders SET status=?, travel_minutes=?, execution_minutes=?,
                 description=?, conflict_note=NULL, updated_at=?, version=version+1 WHERE id=?`,
          status,
          payload.travelMinutes === undefined ? (order.travel_minutes as number | null) : Math.trunc(num(payload.travelMinutes)),
          payload.executionMinutes === undefined ? (order.execution_minutes as number | null) : Math.trunc(num(payload.executionMinutes)),
          str(payload.description, String(order.description)), nowIso(), entityId);
      } else if (type === 'checklist.toggle') {
        const item = one<Row>(db,
          `SELECT ci.* FROM checklist_items ci JOIN work_orders o ON o.id = ci.order_id
           WHERE ci.id = ? AND o.company_id = ?`, entityId, companyId(c));
        if (!item) {
          conflicts.push({ mutationId, entityId, reason: 'item_nao_encontrado', serverVersion: 0 });
          continue;
        }
        const done = payload.done === true ? 1 : 0;
        run(db, 'UPDATE checklist_items SET done = ?, done_at = ? WHERE id = ?',
          done, done ? nowIso() : null, entityId);
      } else {
        conflicts.push({ mutationId, entityId, reason: 'tipo_desconhecido', serverVersion: 0 });
        continue;
      }
      run(db, `INSERT INTO sync_log (mutation_id, company_id, user_id, entity, entity_id, applied_at)
               VALUES (?,?,?,?,?,?)`,
        mutationId, companyId(c), c.get('user').id, type, entityId, nowIso());
      applied.push(mutationId);
    }
    return c.json({ applied, conflicts });
  });

  return app;
}

async function photoUpload(deps: AppDeps, c: Ctx, table: string, id: string): Promise<Response> {
  const row = one<Row>(deps.db, `SELECT id FROM ${table} WHERE id = ? AND company_id = ?`,
    id, c.get('user').company_id);
  if (!row) return c.json({ error: 'nao_encontrado' }, 404);
  const form = await c.req.formData().catch(() => null);
  const file = form?.get('photo');
  const path = await saveImage(deps, c.get('user').company_id, file instanceof File ? file : null, null);
  if (!path) return c.json({ error: 'imagem_invalida' }, 422);
  run(deps.db, `UPDATE ${table} SET photo_path = ?, updated_at = ?, version = version + 1 WHERE id = ?`,
    path, nowIso(), id);
  return c.json({ photoPath: path });
}
