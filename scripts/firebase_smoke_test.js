const assert = require('node:assert/strict');

const authBase = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:';
const db = 'projects/demo-prove-it/databases/(default)/documents';
const dbUrl = 'http://127.0.0.1:8080/v1/' + db;

async function post(url, data, token) {
  const response = await fetch(url, {
    method: 'POST',
    headers: { 'content-type': 'application/json', ...(token ? { Authorization: 'Bearer ' + token } : {}) },
    body: JSON.stringify(data),
  });
  return { status: response.status, body: await response.json() };
}

const auth = (action, data) => post(authBase + action + '?key=demo-api-key', data);
const value = (v) => typeof v === 'boolean' ? { booleanValue: v } :
  Array.isArray(v) ? { arrayValue: { values: v.map(value) } } :
  v instanceof Date ? { timestampValue: v.toISOString() } : { stringValue: v };
const set = (path, data) => ({ update: {name: db + '/' + path,
  fields: Object.fromEntries(Object.entries(data).map(([k, v]) => [k, value(v)]))} });
const del = (path) => ({ delete: db + '/' + path });
const commit = (user, ...writes) => post(dbUrl + ':commit', { writes }, user.idToken);
const pair = (from, to) => 'friendships/' + from + '~' + to;

async function newUser(name) {
  const email = name + '@example.test';
  const password = 'demo-password-123';
  const created = await auth('signUp', { email, password, returnSecureToken: true });
  assert.equal(created.status, 200);
  const profile = set('profiles/' + created.body.localId, { username: name });
  const directory = set('usernames/' + name, { uid: created.body.localId });
  assert.equal((await commit(created.body, profile, directory)).status, 403);
  assert.equal((await auth('sendOobCode', { requestType: 'VERIFY_EMAIL', idToken: created.body.idToken })).status, 200);
  const codes = await (await fetch('http://127.0.0.1:9099/emulator/v1/projects/demo-prove-it/oobCodes')).json();
  assert.equal((await auth('update', { oobCode: codes.oobCodes.find(item => item.email === email).oobCode })).status, 200);
  const login = await auth('signInWithPassword', { email, password, returnSecureToken: true });
  assert.equal(login.status, 200);
  assert.equal((await commit(login.body, profile)).status, 403);
  assert.equal((await commit(login.body, profile, directory)).status, 200);
  return login.body;
}

async function run() {
  const suffix = Date.now().toString(36);
  const host = await newUser('host_' + suffix);
  const friend = await newUser('friend_' + suffix);
  const outsider = await newUser('third_' + suffix);
  const sender = host.localId, recipient = friend.localId;
  const pending = { sender, recipient, members: [sender, recipient], accepted: false };
  const path = pair(sender, recipient);
  assert.equal((await commit(host, set(path, pending))).status, 200);
  assert.equal((await commit(host, set(path, {...pending, accepted: true}))).status, 403);
  assert.equal((await commit(friend, set(path, {...pending, accepted: true}))).status, 200);

  const round = '20000000-0000-4000-8000-000000000001';
  const result = { host: sender, round, player: recipient, friendship: path.split('/')[1],
    game: 'bomb', role: 'player', won: false, eliminated: true, crew: [sender, recipient, 'guest-local-token'], createdAt: new Date() };
  const resultPath = 'roundResults/' + sender + '~' + round + '~' + recipient;
  assert.equal((await commit(outsider, set(resultPath, result))).status, 403);
  const invented = {...result, player: outsider.localId, crew: [sender, outsider.localId]};
  assert.equal((await commit(host, set('roundResults/' + sender + '~' + round + '~' + outsider.localId, invented))).status, 403);
  assert.equal((await commit(host, set(resultPath, result))).status, 200);
  assert.equal((await commit(host, set(resultPath, result))).status, 200);
  assert.equal((await commit(host, set(resultPath, {...result, won: true, eliminated: false}))).status, 403);
  const get = (user) => fetch(dbUrl + '/' + resultPath, { headers: {Authorization: 'Bearer ' + user.idToken} });
  assert.equal((await get(friend)).status, 200);
  assert.equal((await get(host)).status, 403);
  assert.equal((await get(outsider)).status, 403);
  assert.equal((await commit(friend, del(resultPath), del(path),
    del('profiles/' + recipient), del('usernames/friend_' + suffix))).status, 200);
  console.log('Spark emulator: verified profiles, friendship acceptance, private scores, safe retries and deletion passed.');
}
run().catch(error => { console.error(error); process.exitCode = 1; });
