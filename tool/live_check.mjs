// Checks that everything the live app depends on still answers:
//
//     node tool/live_check.mjs [report.md]
//
// .github/workflows/live-check.yml runs it every week and opens an issue when
// it fails. It sends exactly one chat message and asks for one translation,
// because both use the free daily allowance. Needs Node 22 or newer, no packages.

import { writeFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

const SITE = 'https://solar-system-3d-viz.web.app/';
const APOD = 'https://science.nasa.gov/wp-json/wp/v2/apod-basic?per_page=1';
const CHAT = 'https://solar-system-chat.belalsaqer.workers.dev/';
const DAY = 24 * 60 * 60 * 1000;

/** The site's address, sent as a browser would, because both services must allow it. */
export const ORIGIN = 'https://solar-system-3d-viz.web.app';

/** Throws unless a browser on the site may read [response]. */
function expectBrowserAccess(response) {
  const allowed = response.headers.get('access-control-allow-origin');
  if (allowed !== '*' && allowed !== ORIGIN) {
    throw new Error(`browsers on the site may not read the answer (Access-Control-Allow-Origin: ${allowed ?? 'missing'})`);
  }
}

/** Each check throws with a readable reason, or returns a short note. */
export const checks = {
  'Live site': async (fetch) => {
    const page = await (await get(fetch, SITE)).text();
    if (!page.includes('flutter_bootstrap.js')) throw new Error('the page does not load the app');

    // Firebase Hosting answers 200 with index.html for a missing file, so the
    // status alone proves nothing.
    const script = await get(fetch, `${SITE}main.dart.js`);
    const type = script.headers.get('content-type') ?? '';
    if (!type.includes('javascript')) throw new Error(`main.dart.js is missing (the answer is ${type || 'untyped'})`);
    const size = (await script.text()).length;
    if (size < 500_000) throw new Error(`main.dart.js has only ${size} characters`);
    return `main.dart.js loads, ${(size / 1e6).toFixed(1)} MB`;
  },

  'NASA picture of the day': async (fetch, now) => {
    const response = await get(fetch, APOD, { Origin: ORIGIN });
    expectBrowserAccess(response);
    const [entry] = await response.json();
    if (!entry) throw new Error('the list is empty');
    // A video has no picture file; the app shows a link to it instead.
    const needed = ['title', 'date', 'explanation', 'media_type', 'permalink'];
    if (entry.media_type === 'image') needed.push('hdurl');
    for (const field of needed) {
      if (typeof entry[field] !== 'string' || entry[field] === '') throw new Error(`the field "${field}" is missing`);
    }
    const age = now - Date.parse(entry.date);
    if (!(age < 7 * DAY)) throw new Error(`the newest entry is from ${entry.date}`);
    return `${entry.date}: ${entry.title}`;
  },

  'Chat Worker': async (fetch) => {
    const response = await fetch(CHAT, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Origin: ORIGIN },
      body: JSON.stringify({ message: 'In one short sentence: which planet is closest to the Sun?' }),
      signal: AbortSignal.timeout(60_000),
    });
    const text = await response.text();
    if (response.status !== 200) throw new Error(`HTTP ${response.status}: ${text.slice(0, 200)}`);
    expectBrowserAccess(response);
    const { reply } = JSON.parse(text);
    if (typeof reply !== 'string' || reply.trim() === '') throw new Error('the reply is empty');
    const model = response.headers.get('x-chat-model') ?? '';
    if (model.startsWith('fallback')) {
      throw new Error(`chat still works, but only through the fallback model (${model}): replace CHAT_MODEL`);
    }
    return 'the model answered one message';
  },

  // Also shows whether NASA answers Cloudflare's servers: the Worker reads the text itself.
  'Arabic translation': async (fetch) => {
    const [entry] = await (await get(fetch, APOD, { Origin: ORIGIN })).json();
    if (!entry) throw new Error('NASA has no entry to translate');
    const date = entry.date.slice(0, 10);
    const response = await fetch(`${CHAT}translate`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Origin: ORIGIN },
      body: JSON.stringify({ date }),
      signal: AbortSignal.timeout(90_000),
    });
    const text = await response.text();
    if (response.status !== 200) throw new Error(`HTTP ${response.status}: ${text.slice(0, 200)}`);
    expectBrowserAccess(response);
    const { title, explanation } = JSON.parse(text);
    for (const part of [title, explanation]) {
      if (typeof part !== 'string' || !/[\u0621-\u064A]/.test(part)) throw new Error('the translation is not in Arabic');
    }
    return `${date}: ${title}`;
  },
};

/** GET with one retry after a network error or a 5xx, which are often over in seconds. */
async function get(fetch, url, headers = {}, retryDelay = 10_000) {
  const attempt = () => fetch(url, { headers, signal: AbortSignal.timeout(60_000) });
  let response = await attempt().catch(() => null);
  if (response === null || response.status >= 500) {
    await new Promise((resolve) => setTimeout(resolve, retryDelay));
    response = await attempt();
  }
  if (response.status !== 200) throw new Error(`HTTP ${response.status} from ${url}`);
  return response;
}

export async function runChecks(fetch, now = Date.now()) {
  const results = [];
  for (const [name, check] of Object.entries(checks)) {
    try {
      results.push({ name, ok: true, note: await check(fetch, now) });
    } catch (error) {
      const cause = error.cause?.message ? ` (${error.cause.message})` : '';
      results.push({ name, ok: false, note: `${error.message}${cause}` });
    }
  }
  return results;
}

export function report(results) {
  const rows = results.map(({ name, ok, note }) => `| ${name} | ${ok ? 'works' : '**fails**'} | ${note.replace(/[|\s]+/g, ' ')} |`);
  return ['| Check | Result | Details |', '|---|---|---|', ...rows, ''].join('\n');
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const results = await runChecks(globalThis.fetch);
  const text = report(results);
  console.log(text);
  if (process.argv[2]) writeFileSync(process.argv[2], text);
  process.exitCode = results.every((result) => result.ok) ? 0 : 1;
}
