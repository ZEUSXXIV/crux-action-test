// Drives Setup's own window, as a person would: accept the terms, Install, then Open Crux.
const port = 9222, sleep = ms => new Promise(r => setTimeout(r, ms));
let target;
for (let i = 0; i < 120 && !target; i++) {
  try { target = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(t => t.type === 'page'); } catch { }
  if (!target) await sleep(500);
}
if (!target) throw new Error('Setup has no window to drive');
const socket = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((r, j) => { socket.onopen = r; socket.onerror = j; });
let id = 0; const waiting = new Map();
socket.onmessage = e => { const m = JSON.parse(e.data); waiting.get(m.id)?.(m); };
const run = expression => new Promise((r, j) => {
  const n = ++id; waiting.set(n, m => m.result?.exceptionDetails ? j(new Error(JSON.stringify(m.result.exceptionDetails))) : r(m.result?.result?.value));
  socket.send(JSON.stringify({ id: n, method: 'Runtime.evaluate', params: { expression, returnByValue: true } }));
});
const text = () => run(`document.getElementById('bar-title').textContent + ' | ' + document.getElementById('stage').innerText.replace(/\\s+/g, ' ')`);
await sleep(3000);
console.log('FIRST SCREEN:', await text());
console.log('TICKS:', await run(`JSON.stringify([...document.querySelectorAll('#stage input')].map(i => [i.dataset.field, i.checked, i.disabled, i.closest('label')?.hidden]))`));
console.log('INSTALL BEFORE ACCEPTING, disabled:', await run(`document.querySelector('[data-action=install]').disabled`));
await run(`(() => { const a = document.getElementById('accept-licence'); if (!a.checked) a.click(); })()`);
await sleep(500);
await run(`document.querySelector('[data-action=install]').click()`);
const began = Date.now();
for (;;) {
  await sleep(500);
  if (await run(`!!document.querySelector('#stage [data-action=launch]')`)) break;
  if (Date.now() - began > 180000) { console.log('STUCK AT:', await text()); process.exit(1); }
}
console.log(`LAST SCREEN after ${Math.round((Date.now() - began) / 1000)} s:`, await text());
await sleep(1500);
if (process.argv[2] === 'open') { run(`document.querySelector('#stage [data-action=launch]').click()`); await sleep(1500); }
process.exit(0);
