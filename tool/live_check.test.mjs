import assert from 'node:assert/strict';
import { test } from 'node:test';
import { ORIGIN, report, runChecks } from './live_check.mjs';

const NOW = Date.parse('2026-12-11T12:00:00Z');
const entry = {
  title: 'A nebula', date: '2026-12-11', explanation: 'Gas.', media_type: 'image', permalink: 'https://a', hdurl: 'https://b',
};

const allowSite = { 'Access-Control-Allow-Origin': ORIGIN };

/** A fetch where everything works, apart from [overrides], keyed by a part of the URL. */
function fakeFetch(overrides = {}) {
  const calls = [];
  const answers = {
    'main.dart.js': () => new Response('x'.repeat(600_000), { headers: { 'content-type': 'text/javascript' } }),
    'web.app/': () => new Response('<script src="flutter_bootstrap.js">'),
    'apod-basic': () => Response.json([entry], { headers: allowSite }),
    'dev/translate': () => Response.json({ title: 'سديم', explanation: 'غاز.' }, { headers: allowSite }),
    'workers.dev': () => Response.json({ reply: 'Mercury.' }, { headers: allowSite }),
  };
  const fetch = async (url, init = {}) => {
    calls.push(url);
    if (url.includes('apod-basic') || url.includes('workers.dev')) assert.equal(init.headers.Origin, ORIGIN);
    const key = Object.keys(answers).find((part) => url.includes(part));
    return (overrides[key] ?? answers[key])();
  };
  return { fetch, calls };
}

const failures = async (overrides) =>
  (await runChecks(fakeFetch(overrides).fetch, NOW)).filter((r) => !r.ok).map((r) => `${r.name}: ${r.note}`);

test('passes when everything answers, with one chat message and one translation', async () => {
  const { fetch, calls } = fakeFetch();
  const results = await runChecks(fetch, NOW);
  assert.deepEqual(results.map((r) => r.ok), [true, true, true, true]);
  const asked = calls.filter((url) => url.includes('workers.dev')).map((url) => new URL(url).pathname);
  assert.deepEqual(asked, ['/', '/translate']);
});

test('one broken service does not hide the others', async () => {
  const failed = await failures({
    'main.dart.js': () => new Response('<html>', { headers: { 'content-type': 'text/html' } }),
    'workers.dev': () => Response.json({ error: 'unavailable' }, { status: 502 }),
  });
  assert.equal(failed.length, 2);
  assert.match(failed[0], /main\.dart\.js is missing/);
  assert.match(failed[1], /HTTP 502.*unavailable/);
});

test('reports that only the fallback model answered', async () => {
  const headers = { ...allowSite, 'X-Chat-Model': 'fallback; @cf/b' };
  const failed = await failures({ 'workers.dev': () => Response.json({ reply: 'Mercury.' }, { headers }) });
  assert.match(failed[0], /only through the fallback model/);
});

test('a chat failure is not retried', async () => {
  const { fetch, calls } = fakeFetch({ 'workers.dev': () => { throw new TypeError('fetch failed'); } });
  await runChecks(fetch, NOW);
  assert.equal(calls.filter((url) => url.endsWith('workers.dev/')).length, 1);
});

test('notices a translation that fails or is not in Arabic', async () => {
  const gone = () => Response.json({ error: 'No translation', code: 'unavailable' }, { status: 502 });
  assert.match((await failures({ 'dev/translate': gone }))[0], /Arabic translation: HTTP 502.*unavailable/);
  const english = () => Response.json({ title: 'A nebula', explanation: 'Gas.' }, { headers: allowSite });
  assert.match((await failures({ 'dev/translate': english }))[0], /not in Arabic/);
  assert.match((await failures({ 'apod-basic': () => Response.json([], { headers: allowSite }) }))[1], /no entry to translate/);
});

test('notices a missing field, an old entry and an empty reply', async () => {
  assert.match((await failures({ 'apod-basic': () => Response.json([{ ...entry, hdurl: null }], { headers: allowSite }) }))[0], /hdurl/);
  assert.match((await failures({ 'apod-basic': () => Response.json([{ ...entry, date: '2026-11-01' }], { headers: allowSite }) }))[0], /2026-11-01/);
  assert.match((await failures({ 'apod-basic': () => Response.json([{ ...entry, date: 'soon' }], { headers: allowSite }) }))[0], /soon/);
  assert.match((await failures({ 'workers.dev': () => Response.json({ reply: ' ' }, { headers: allowSite }) }))[0], /empty/);
});

test('a video needs no picture file', async () => {
  const video = { ...entry, media_type: 'video', hdurl: undefined };
  assert.deepEqual(await failures({ 'apod-basic': () => Response.json([video], { headers: allowSite }) }), []);
});

test('notices when browsers on the site may not read an answer', async () => {
  const other = { 'Access-Control-Allow-Origin': 'https://example.com' };
  assert.match((await failures({ 'apod-basic': () => Response.json([entry]) }))[0], /Allow-Origin: missing/);
  assert.match((await failures({ 'workers.dev': () => Response.json({ reply: 'Mercury.' }, { headers: other }) }))[0], /example\.com/);
  const any = { 'Access-Control-Allow-Origin': '*' };
  assert.deepEqual(await failures({ 'apod-basic': () => Response.json([entry], { headers: any }) }), []);
});

test('notices that Hosting answered index.html for a missing script', async () => {
  const page = () => new Response('<html>', { headers: { 'content-type': 'text/html' } });
  assert.match((await failures({ 'main.dart.js': page }))[0], /main\.dart\.js is missing/);
});

test('the report is one table row per check', () => {
  const text = report([{ name: 'A', ok: false, note: 'x | y\nz' }]);
  assert.match(text, /\| A \| \*\*fails\*\* \| x y z \|/);
});
