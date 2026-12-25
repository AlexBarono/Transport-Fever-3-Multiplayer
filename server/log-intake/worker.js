// Nimmt Fehlerberichte des Launchers an und legt sie als einen Commit im privaten Log-Repo ab.
// Der GitHub-Schluessel bleibt hier (Secret GITHUB_TOKEN); der Launcher kennt nur die Adresse.
const MAX_BODY = 3 * 1024 * 1024;
const FILES = ['bridge.log', 'launcher.log', 'status.log', 'stdout.log', 'internet.log', 'transfer.log'];

const answer = (status, message) =>
  new Response(JSON.stringify({ message }), { status, headers: { 'content-type': 'application/json' } });

export function validate(report) {
  if (!report || report.format !== 1) return 'format';
  if (!/^[0-9a-f]{16}$/.test(report.session)) return 'session';
  if (report.role !== 'host' && report.role !== 'client') return 'role';
  if (!/^\d+\.\d+\.\d+$/.test(report.launcher)) return 'launcher';
  if (typeof report.errors !== 'boolean') return 'errors';
  const names = report.files && typeof report.files === 'object' ? Object.keys(report.files) : [];
  if (!names.length) return 'files';
  if (names.some((n) => !FILES.includes(n) || typeof report.files[n] !== 'string')) return 'files';
  return '';
}

export async function store(report, env, now = new Date(), id = crypto.randomUUID().slice(0, 8)) {
  const api = async (method, path, body) => {
    const response = await fetch(`https://api.github.com/repos/${env.REPO}/${path}`, {
      method,
      headers: {
        authorization: `Bearer ${env.GITHUB_TOKEN}`,
        accept: 'application/vnd.github+json',
        'user-agent': 'tf3mp-log-intake',
      },
      body: body && JSON.stringify(body),
    });
    if (!response.ok) throw Object.assign(new Error(`GitHub ${response.status}`), { status: response.status });
    return response.json();
  };
  const stamp = now.toISOString();
  const folder = `reports/${stamp.slice(0, 10)}/${report.session}/${report.role}-${stamp.slice(11, 19).replace(/:/g, '')}-${id}`;
  const meta = { received: stamp, role: report.role, launcher: report.launcher, errors: report.errors };
  const entry = (name, content) => ({ path: `${folder}/${name}`, mode: '100644', type: 'blob', content });
  const tree = [entry('meta.json', JSON.stringify(meta, null, 2) + '\n')];
  for (const name of Object.keys(report.files)) tree.push(entry(name, report.files[name]));

  // Beide Spieler senden oft gleichzeitig: bei einem verschobenen Branch neu aufsetzen.
  for (let attempt = 1; ; attempt++) {
    const head = (await api('GET', 'git/ref/heads/main')).object.sha;
    const base = (await api('GET', `git/commits/${head}`)).tree.sha;
    const created = await api('POST', 'git/trees', { base_tree: base, tree });
    const commit = await api('POST', 'git/commits', {
      message: `Bericht ${report.session} ${report.role}${report.errors ? ' (Fehler)' : ''}`,
      tree: created.sha,
      parents: [head],
    });
    try {
      await api('PATCH', 'git/refs/heads/main', { sha: commit.sha });
      return folder;
    } catch (error) {
      if (error.status !== 422 || attempt >= 4) throw error;
    }
  }
}

export default {
  async fetch(request, env) {
    if (request.method !== 'POST' || new URL(request.url).pathname !== '/v1/report') return answer(404, 'not found');
    if (env.LIMIT) {
      const key = request.headers.get('cf-connecting-ip') || 'unknown';
      if (!(await env.LIMIT.limit({ key })).success) return answer(429, 'too many reports');
    }
    if (Number(request.headers.get('content-length') || 0) > MAX_BODY) return answer(413, 'too large');
    const raw = await request.arrayBuffer();
    if (raw.byteLength > MAX_BODY) return answer(413, 'too large');
    let report;
    try { report = JSON.parse(new TextDecoder().decode(raw)); } catch { return answer(400, 'json'); }
    const problem = validate(report);
    if (problem) return answer(400, problem);
    try {
      await store(report, env);
    } catch (error) {
      console.log(error.message);
      return answer(502, 'storage failed');
    }
    return answer(201, 'stored');
  },
};
