// node server/log-intake/worker.test.mjs - ohne Netz, GitHub ist nachgebildet.
import assert from 'node:assert/strict';
import worker, { validate } from './worker.js';

const report = { format: 1, session: '0123456789abcdef', role: 'host', launcher: '0.72.1', errors: true, files: { 'bridge.log': 'x' } };
assert.equal(validate(report), '');
for (const bad of [null, { ...report, session: '../x' }, { ...report, role: 'other' }, { ...report, files: {} },
  { ...report, files: { '../../README.md': 'x' } }, { ...report, files: { 'bridge.log': 1 } }]) {
  assert.notEqual(validate(bad), '');
}

const calls = [];
let conflicts = 1;
globalThis.fetch = async (url, options) => {
  const body = options.body && JSON.parse(options.body);
  calls.push({ url, method: options.method, body });
  if (options.method === 'PATCH' && conflicts-- > 0) return { ok: false, status: 422 };
  return { ok: true, json: async () => ({ sha: 's', object: { sha: 'h' }, tree: { sha: 't' } }) };
};
const env = { REPO: 'owner/logs', GITHUB_TOKEN: 'secret' };
const post = (body, extra = env) => worker.fetch(new Request('https://x/v1/report', { method: 'POST', body }), extra);

assert.equal((await post(JSON.stringify(report))).status, 201);
assert.equal(calls.filter((c) => c.method === 'PATCH').length, 2, 'retries after a moved branch');
const tree = calls.find((c) => c.url.endsWith('git/trees')).body.tree;
for (const entry of tree) assert.match(entry.path, /^reports\/\d{4}-\d\d-\d\d\/0123456789abcdef\/host-\d{6}-[0-9a-f]{8}\/(meta\.json|bridge\.log)$/);
assert.ok(calls.every((c) => c.url.startsWith('https://api.github.com/repos/owner/logs/')));
assert.equal((await post('{')).status, 400);
assert.equal((await post('x'.repeat(3 * 1024 * 1024 + 1))).status, 413);
assert.equal((await post(JSON.stringify(report), { ...env, LIMIT: { limit: async () => ({ success: false }) } })).status, 429);
assert.equal((await worker.fetch(new Request('https://x/other'), env)).status, 404);
console.log('Log intake checks passed.');
