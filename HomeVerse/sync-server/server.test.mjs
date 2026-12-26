import test from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { createHash, randomBytes } from 'node:crypto';
import { mkdtemp, rm } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { once } from 'node:events';

const keyA = randomBytes(32).toString('hex');
const keyB = randomBytes(32).toString('hex');
function snapshot(coins) {
  const payload = JSON.stringify({
    saveVersion: 2, rooms: [], appliances: [], notifications: false,
    sound: true, haptics: true, alerts: [], habits: {}, calendar: {}, coins
  });
  return JSON.stringify({format: 'HomeVerse-progress', version: 1, payload,
    sha256: createHash('sha256').update(payload).digest('hex')});
}

test('authorized clients use revision checks and isolated saves', {timeout: 20000}, async () => {
  const data = await mkdtemp(path.join(os.tmpdir(), 'homeverse-test-'));
  const child = spawn(process.execPath, [fileURLToPath(new URL('./server.mjs', import.meta.url))], {
    env: {...process.env, HOMEVERSE_SYNC_KEYS: keyA + ',' + keyB,
      HOMEVERSE_SYNC_DATA: data, PORT: '0'},
    stdio: ['ignore', 'pipe', 'pipe']
  });
  try {
    const port = await new Promise((resolve, reject) => {
      const timeout = setTimeout(() => reject(new Error('server start timeout')), 5000);
      let output = '';
      child.stdout.on('data', chunk => {
        output += chunk;
        const match = /loopback port (\d+)/.exec(output);
        if (match) { clearTimeout(timeout); resolve(Number(match[1])); }
      });
      child.once('error', error => { clearTimeout(timeout); reject(error); });
      child.once('exit', code => { clearTimeout(timeout); reject(new Error('server exited: ' + code)); });
    });
    const url = 'http://127.0.0.1:' + port + '/v1/save';
    const request = (key, input) => fetch(url, {
      method: input ? 'PUT' : 'GET',
      headers: {authorization: 'Bearer ' + key, 'content-type': 'application/json'},
      ...(input ? {body: JSON.stringify(input)} : {})
    });
    assert.equal((await request('invalid')).status, 401);
    assert.deepEqual(await (await request(keyA)).json(), {revision: 0, backup: null});
    assert.equal((await request(keyA, {expectedRevision: 0, backup: 'broken'})).status, 400);
    const first = snapshot(250);
    const initial = await request(keyA, {expectedRevision: 0, backup: first});
    assert.equal(initial.status, 200);
    assert.deepEqual(await initial.json(), {revision: 1, backup: first});
    assert.deepEqual(await (await request(keyB)).json(), {revision: 0, backup: null});
    const contenders = await Promise.all([
      request(keyA, {expectedRevision: 1, backup: snapshot(300)}),
      request(keyA, {expectedRevision: 1, backup: snapshot(400)})
    ]);
    assert.deepEqual(contenders.map(r => r.status).sort(), [200, 409]);
    const final = await (await request(keyA)).json();
    assert.equal(final.revision, 2);
    assert.ok([snapshot(300), snapshot(400)].includes(final.backup));
    assert.equal((await request(keyA, {expectedRevision: 1, backup: first})).status, 409);
  } finally {
    if (child.exitCode === null && child.signalCode === null) {
      const stopped = once(child, 'exit');
      child.kill();
      await stopped;
    }
    await rm(data, {recursive: true, force: true});
  }
});
