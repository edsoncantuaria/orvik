/**
 * Paginas publicas servidas pela propria API para quem nao tem conta:
 * aprovacao de orcamento (link assinado) e redefinicao de senha (link do e-mail).
 * HTML autocontido na identidade Orvik (faixa carvao, laranja so na acao primaria),
 * sem CDN, sem confirm()/alert(): o modal de decisao e proprio.
 */
type Lang = 'pt' | 'en' | 'es';

const T: Record<Lang, Record<string, string>> = {
  pt: {
    quote: 'Orçamento', for: 'Cliente', total: 'Total', item: 'Item', qty: 'Qtd', price: 'Valor',
    approve: 'Aprovar orçamento', refuse: 'Recusar', name: 'Nome de quem decide',
    approved: 'Orçamento aprovado. A empresa foi avisada pelo sistema.', refused: 'Orçamento recusado.',
    decided: 'Este orçamento já foi decidido.', invalid: 'Link inválido ou expirado. Solicite um novo link à empresa.',
    confirmApprove: 'Confirmar a aprovação de', confirmRefuse: 'Confirmar a recusa de', back: 'Voltar', confirm: 'Confirmar',
    reset: 'Nova senha', newPassword: 'Nova senha (mínimo 8 caracteres)', save: 'Salvar senha',
    resetDone: 'Senha alterada. Abra o aplicativo e entre com a nova senha.', resetInvalid: 'Link inválido, usado ou expirado. Peça um novo e-mail de recuperação.',
    tooShort: 'A senha precisa ter ao menos 8 caracteres.', error: 'Não foi possível concluir. Tente novamente.',
  },
  en: {
    quote: 'Quote', for: 'Client', total: 'Total', item: 'Item', qty: 'Qty', price: 'Amount',
    approve: 'Approve quote', refuse: 'Decline', name: 'Name of the person deciding',
    approved: 'Quote approved. The company was notified by the system.', refused: 'Quote declined.',
    decided: 'This quote has already been decided.', invalid: 'Invalid or expired link. Ask the company for a new link.',
    confirmApprove: 'Confirm approval of', confirmRefuse: 'Confirm declining', back: 'Back', confirm: 'Confirm',
    reset: 'New password', newPassword: 'New password (minimum 8 characters)', save: 'Save password',
    resetDone: 'Password changed. Open the app and sign in with the new password.', resetInvalid: 'Invalid, used or expired link. Request a new recovery e-mail.',
    tooShort: 'The password needs at least 8 characters.', error: 'Could not finish. Try again.',
  },
  es: {
    quote: 'Presupuesto', for: 'Cliente', total: 'Total', item: 'Ítem', qty: 'Cant.', price: 'Valor',
    approve: 'Aprobar presupuesto', refuse: 'Rechazar', name: 'Nombre de quien decide',
    approved: 'Presupuesto aprobado. La empresa fue avisada por el sistema.', refused: 'Presupuesto rechazado.',
    decided: 'Este presupuesto ya fue decidido.', invalid: 'Enlace inválido o vencido. Solicitar un enlace nuevo a la empresa.',
    confirmApprove: 'Confirmar la aprobación de', confirmRefuse: 'Confirmar el rechazo de', back: 'Volver', confirm: 'Confirmar',
    reset: 'Nueva contraseña', newPassword: 'Nueva contraseña (mínimo 8 caracteres)', save: 'Guardar contraseña',
    resetDone: 'Contraseña cambiada. Abrir la app e ingresar con la nueva contraseña.', resetInvalid: 'Enlace inválido, usado o vencido. Pedir un nuevo correo de recuperación.',
    tooShort: 'La contraseña necesita al menos 8 caracteres.', error: 'No fue posible concluir. Intentar de nuevo.',
  },
};

export function pickLang(header: string | undefined, query: string | undefined): Lang {
  const raw = (query || header || 'pt').toLowerCase();
  if (raw.startsWith('en')) return 'en';
  if (raw.startsWith('es')) return 'es';
  return 'pt';
}

const esc = (v: unknown): string => String(v ?? '').replace(/[&<>"']/g,
  (ch) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[ch] as string);

/** JSON seguro dentro de <script>: `<` vira \u003c (impede fechar a tag com texto do usuario). */
const jsonInScript = (v: unknown): string => JSON.stringify(v).replace(/</g, '\\u003c').replace(/\u2028|\u2029/g, ' ');

const money = (cents: number, lang: Lang): string =>
  new Intl.NumberFormat(lang === 'pt' ? 'pt-BR' : lang === 'es' ? 'es-ES' : 'en-US',
    { style: 'currency', currency: 'BRL' }).format(cents / 100);

const CSS = `
:root{--band:#1E2A32;--paper:#EEF1F2;--ink:#17242B;--soft:#5B6A72;--line:#D3DADD;--action:#C75109;--ok:#1F7A45;--danger:#B3261E}
*{box-sizing:border-box}body{margin:0;background:var(--paper);color:var(--ink);font:400 15px/1.45 Heebo,system-ui,-apple-system,"Segoe UI",Roboto,sans-serif}
header{background:var(--band);color:#EEF1F2;padding:16px 20px;display:flex;align-items:center;gap:12px}
header b{font-weight:600;font-size:17px}header img{height:30px;border-radius:4px}
main{max-width:620px;margin:0 auto;padding:20px}h1{font-size:19px;font-weight:600;margin:4px 0 2px}
.muted{color:var(--soft);font-size:13px}table{width:100%;border-collapse:collapse;margin:16px 0;background:#fff;border:1px solid var(--line);border-radius:6px}
th,td{padding:10px 12px;text-align:left;border-bottom:1px solid var(--line);font-variant-numeric:tabular-nums}
th{font-size:12px;color:var(--soft);font-weight:500}td.n,th.n{text-align:right}tfoot td{font-weight:600;border-bottom:0}
label{display:block;font-size:13px;color:var(--soft);margin:14px 0 6px}
input{width:100%;min-height:48px;padding:0 14px;border:1px solid #9AA7AD;border-radius:6px;font:inherit;background:#fff;color:var(--ink)}
input:focus-visible,button:focus-visible{outline:3px solid #E8802F;outline-offset:2px}
.row{display:flex;gap:10px;margin-top:18px;flex-wrap:wrap}
button{min-height:52px;padding:0 20px;border-radius:6px;font:600 15px Heebo,system-ui,sans-serif;cursor:pointer;border:1px solid #9AA7AD;background:#fff;color:var(--ink);flex:1}
button.primary{background:var(--action);border-color:var(--action);color:#fff}button.danger{background:var(--danger);border-color:var(--danger);color:#fff}
button:disabled{opacity:.55;cursor:default}
.note{padding:14px;border:1px solid var(--line);background:#fff;border-radius:6px;margin-top:16px}.note.ok{border-color:var(--ok);color:var(--ok)}.note.bad{border-color:var(--danger);color:var(--danger)}
dialog{border:1px solid var(--line);border-radius:6px;padding:20px;max-width:420px;width:calc(100% - 32px)}dialog::backdrop{background:rgba(23,36,43,.55)}
@media (prefers-reduced-motion:no-preference){main{animation:in .2s ease-out}@keyframes in{from{opacity:0;transform:translateY(6px)}to{opacity:1;transform:none}}}
`;

function shell(lang: Lang, title: string, company: string, logo: string | null, body: string): string {
  return `<!doctype html><html lang="${lang === 'pt' ? 'pt-BR' : lang}"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex">
<title>${esc(title)} · Orvik</title><style>${CSS}</style></head><body>
<header>${logo ? `<img src="${esc(logo)}" alt="">` : ''}<b>${esc(company || 'Orvik')}</b></header>
<main>${body}</main></body></html>`;
}

export const PUBLIC_CSP = "default-src 'none'; style-src 'unsafe-inline'; script-src 'unsafe-inline'; "
  + "connect-src 'self'; img-src 'self' data:; form-action 'none'; base-uri 'none'";

export interface QuotePageData {
  title: string; clientName: string; companyName: string; companyLogo: string | null;
  status: string; totalCents: number; items: { label: string; quantity: number; unitPriceCents: number }[];
}

export function quotePage(lang: Lang, token: string, q: QuotePageData | null): string {
  const t = T[lang];
  if (!q) return shell(lang, t.quote!, '', null, `<div class="note bad" role="alert">${esc(t.invalid)}</div>`);
  const rows = q.items.map((i) => `<tr><td>${esc(i.label)}</td><td class="n">${esc(i.quantity)}</td>`
    + `<td class="n">${esc(money(i.quantity * i.unitPriceCents, lang))}</td></tr>`).join('');
  const decided = q.status !== 'enviado';
  const actions = decided
    ? `<div class="note ${q.status === 'aprovado' ? 'ok' : 'bad'}" role="status">${esc(q.status === 'aprovado' ? t.approved : t.refused)}</div>`
    : `<label for="n">${esc(t.name)}</label><input id="n" autocomplete="name" value="${esc(q.clientName)}">
<div class="row"><button class="primary" id="a">${esc(t.approve)}</button><button id="r">${esc(t.refuse)}</button></div>
<div id="out" role="status" aria-live="polite"></div>
<dialog id="d" aria-labelledby="dt"><p id="dt"></p><div class="row"><button id="no">${esc(t.back)}</button><button class="primary" id="yes">${esc(t.confirm)}</button></div></dialog>`;
  const script = decided ? '' : `<script>
const T=${jsonInScript({ approved: t.approved, refused: t.refused, decided: t.decided, error: t.error,
    ca: `${t.confirmApprove} “${q.title}”?`, cr: `${t.confirmRefuse} “${q.title}”?` })};
const d=document.getElementById('d'),out=document.getElementById('out');let approve=true;
function ask(v){approve=v;document.getElementById('dt').textContent=v?T.ca:T.cr;d.showModal();document.getElementById('yes').focus()}
document.getElementById('a').onclick=()=>ask(true);document.getElementById('r').onclick=()=>ask(false);
document.getElementById('no').onclick=()=>d.close();
document.getElementById('yes').onclick=async()=>{d.close();
 for(const b of document.querySelectorAll('button'))b.disabled=true;
 try{const r=await fetch('/api/public/quotes/${esc(token)}/decide',{method:'POST',headers:{'content-type':'application/json'},
  body:JSON.stringify({approve,name:document.getElementById('n').value})});const j=await r.json();
  const ok=r.ok;out.className='note '+(ok&&approve?'ok':'bad');
  out.textContent=ok?(approve?T.approved:T.refused):(j.error==='ja_decidido'?T.decided:T.error);
  if(!ok)for(const b of document.querySelectorAll('button'))b.disabled=false;}
 catch(e){out.className='note bad';out.textContent=T.error;for(const b of document.querySelectorAll('button'))b.disabled=false}}
</script>`;
  const body = `<h1>${esc(t.quote)} · ${esc(q.title)}</h1><div class="muted">${esc(t.for)}: ${esc(q.clientName)}</div>
<table><thead><tr><th>${esc(t.item)}</th><th class="n">${esc(t.qty)}</th><th class="n">${esc(t.price)}</th></tr></thead>
<tbody>${rows}</tbody><tfoot><tr><td colspan="2">${esc(t.total)}</td><td class="n">${esc(money(q.totalCents, lang))}</td></tr></tfoot></table>${actions}${script}`;
  return shell(lang, t.quote!, q.companyName, q.companyLogo, body);
}

export function resetPage(lang: Lang, token: string): string {
  const t = T[lang];
  const body = `<h1>${esc(t.reset)}</h1>
<label for="p">${esc(t.newPassword)}</label><input id="p" type="password" autocomplete="new-password" minlength="8">
<div class="row"><button class="primary" id="s">${esc(t.save)}</button></div><div id="out" role="status" aria-live="polite"></div>
<script>
const T=${jsonInScript({ done: t.resetDone, invalid: t.resetInvalid, short: t.tooShort, error: t.error })};
const out=document.getElementById('out'),s=document.getElementById('s');
s.onclick=async()=>{const p=document.getElementById('p').value;
 if(p.length<8){out.className='note bad';out.textContent=T.short;return}
 s.disabled=true;
 try{const r=await fetch('/api/auth/reset',{method:'POST',headers:{'content-type':'application/json'},
  body:JSON.stringify({token:${jsonInScript(token)},password:p})});
  out.className='note '+(r.ok?'ok':'bad');out.textContent=r.ok?T.done:(r.status===400?T.invalid:T.error);
  if(!r.ok)s.disabled=false}catch(e){out.className='note bad';out.textContent=T.error;s.disabled=false}};
</script>`;
  return shell(lang, t.reset!, 'Orvik', null, body);
}
