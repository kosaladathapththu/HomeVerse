// HomeVerse private sync service. Node.js 20+; no third-party packages.
// Run one process behind an HTTPS reverse proxy. Never expose this HTTP port.
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { createHash, randomUUID } from 'node:crypto';

const hash = value => createHash('sha256').update(value).digest('hex');
const allowed = new Set((process.env.HOMEVERSE_SYNC_KEYS ?? '').split(',')
  .map(k => k.trim().toLowerCase()).filter(k => /^[a-f0-9]{64}$/.test(k)).map(hash));
if (!allowed.size) throw new Error('Configure at least one random 64-hex sync key.');
const dir = path.resolve(process.env.HOMEVERSE_SYNC_DATA ?? './private-data');
fs.mkdirSync(dir, { recursive: true, mode: 0o700 });
const limit = 5 * 1024 * 1024;
const backupLimit = 2 * 1024 * 1024;

function reply(res, code, body) {
  res.writeHead(code, {'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store', 'X-Content-Type-Options': 'nosniff'});
  res.end(JSON.stringify(body));
}
function validBackup(backup) {
  if (typeof backup !== 'string' || Buffer.byteLength(backup) > backupLimit) return false;
  try {
    const b = JSON.parse(backup);
    if (b.format !== 'HomeVerse-progress' || b.version !== 1 ||
        typeof b.payload !== 'string' || hash(b.payload) !== b.sha256) return false;
    const state = JSON.parse(b.payload);
    return state.saveVersion === 2 && Array.isArray(state.rooms) &&
      Array.isArray(state.appliances) && state.appliances.every(a => !a.photo) &&
      state.notifications === false && state.sound === true && state.haptics === true &&
      Array.isArray(state.alerts) && state.alerts.length === 0 &&
      state.habits && state.calendar;
  } catch { return false; }
}
function read(file) {
  try { return JSON.parse(fs.readFileSync(file, 'utf8')); }
  catch (e) { if (e.code === 'ENOENT') return {revision: 0, backup: null}; throw e; }
}
function write(file, value) {
  const tmp = file + '.' + randomUUID() + '.tmp';
  try {
    fs.writeFileSync(tmp, JSON.stringify(value), {mode: 0o600, flag: 'wx'});
    fs.renameSync(tmp, file);
  } finally {
    if (fs.existsSync(tmp)) fs.unlinkSync(tmp);
  }
}
const server = http.createServer(async (req, res) => {
  if (req.url !== '/v1/save') return reply(res, 404, {error: 'not found'});
  if (!['GET', 'PUT'].includes(req.method)) return reply(res, 405, {error: 'method'});
  const auth = /^Bearer ([a-f0-9]{64})$/.exec(req.headers.authorization ?? '');
  const digest = auth ? hash(auth[1]) : '';
  if (!allowed.has(digest)) return reply(res, 401, {error: 'unauthorized'});
  const file = path.join(dir, digest + '.json');
  try {
    if (req.method === 'GET') return reply(res, 200, read(file));
    if (!/^application\/json(?:;|$)/i.test(req.headers['content-type'] ?? '')) {
      return reply(res, 415, {error: 'content type'});
    }
    const chunks = [];
    let length = 0;
    for await (const chunk of req) {
      length += chunk.length;
      if (length > limit) {
        reply(res, 413, {error: 'too large'});
        return;
      }
      chunks.push(chunk);
    }
    let input;
    try { input = JSON.parse(Buffer.concat(chunks).toString('utf8')); }
    catch { return reply(res, 400, {error: 'invalid JSON'}); }
    if (!input || !Number.isSafeInteger(input.expectedRevision) ||
        input.expectedRevision < 0 || !validBackup(input.backup)) {
      return reply(res, 400, {error: 'invalid snapshot'});
    }
    // Single process: no await between compare and atomic replacement.
    const current = read(file);
    if (input.expectedRevision !== current.revision) {
      return reply(res, 409, {error: 'revision conflict'});
    }
    const next = {revision: current.revision + 1, backup: input.backup};
    write(file, next);
    return reply(res, 200, next);
  } catch {
    return reply(res, 500, {error: 'server error'});
  }
});
server.requestTimeout = 30000;
server.headersTimeout = 10000;
server.listen(Number(process.env.PORT ?? 8787), '127.0.0.1', () => {
  console.log('HomeVerse sync listening on loopback port ' + server.address().port + '; HTTPS proxy required.');
});
