// Measures how long the browser's main thread works per frame of a web build:
//
//     node tool/measure_frames.js new=build/web?lang=ar old=https://solar-system-3d-viz.web.app/
//
// Each argument is a name and a folder with a web build, or an address. Give
// every version that you want to compare in one call: the numbers change with
// the computer, its power plan and what else is running, so numbers from
// different sessions can't be compared.
//
// For each window size there are three rounds. A round opens each version once,
// in a new tab, waits 12 seconds for the textures, and then measures 8 seconds
// with the whole system in view. The number is Chrome's TaskDuration, the time
// of all main-thread work, divided by the frames drawn in that time. Work on
// the graphics card and in other threads is not in it.
//
// Needs Node 22 or newer and Chrome, no packages. Set CHROME to the program if
// it is not found. Leave the window that opens visible and the computer alone.

const { spawn } = require('node:child_process');
const { existsSync, mkdtempSync, readFileSync, rmSync, statSync } = require('node:fs');
const { createServer } = require('node:http');
const { tmpdir } = require('node:os');
const { extname, join, normalize, sep } = require('node:path');

const SIZES = [[390, 844], [1440, 900]];
const ROUNDS = 3;
const WAIT = 12_000;
const MEASURE = 8_000;

const CHROME = [
  process.env.CHROME,
  'C:/Program Files/Google/Chrome/Application/chrome.exe',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
  '/usr/bin/google-chrome',
].find((path) => path && existsSync(path));

const TYPES = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
};

const sleep = (time) => new Promise((resolve) => setTimeout(resolve, time));

/** Serves [folder] on a free port and returns the address. */
async function serve(folder, servers) {
  const root = normalize(folder);
  const server = createServer((request, response) => {
    const path = decodeURIComponent(new URL(request.url, 'http://localhost').pathname);
    const file = normalize(join(root, path.endsWith('/') ? `${path}index.html` : path));
    if (!file.startsWith(root + sep) || !existsSync(file) || !statSync(file).isFile()) {
      response.writeHead(404).end();
      return;
    }
    response.writeHead(200, { 'Content-Type': TYPES[extname(file)] ?? 'application/octet-stream' });
    response.end(readFileSync(file));
  });
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  servers.push(server);
  return `http://127.0.0.1:${server.address().port}/`;
}

/** A connection to Chrome's DevTools protocol. */
async function connect(address) {
  const socket = new WebSocket(address);
  await new Promise((resolve, reject) => {
    socket.onopen = resolve;
    socket.onerror = () => reject(new Error('Chrome did not accept the connection'));
  });
  const waiting = new Map();
  let last = 0;
  socket.onmessage = ({ data }) => {
    const { id, result, error } = JSON.parse(data);
    if (!waiting.has(id)) return;
    const { resolve, reject } = waiting.get(id);
    waiting.delete(id);
    if (error) reject(new Error(error.message));
    else resolve(result);
  };
  return (method, params = {}, sessionId) =>
    new Promise((resolve, reject) => {
      const id = ++last;
      waiting.set(id, { resolve, reject });
      socket.send(JSON.stringify({ id, method, params, sessionId }));
    });
}

/** Starts Chrome with an empty profile. Returns the program and the address of its DevTools protocol. */
async function startChrome(profile) {
  const chrome = spawn(CHROME, [
    '--remote-debugging-port=0',
    `--user-data-dir=${profile}`,
    '--no-first-run',
    '--no-default-browser-check',
    '--disable-extensions',
    // Chrome draws fewer frames in a window that it thinks nobody sees.
    '--disable-backgrounding-occluded-windows',
    '--disable-renderer-backgrounding',
    '--window-size=1500,1000',
    'about:blank',
  ]);
  const address = await new Promise((resolve, reject) => {
    let text = '';
    chrome.stderr.on('data', (data) => {
      text += data;
      const found = /DevTools listening on (ws:\S+)/.exec(text);
      if (found) resolve(found[1]);
    });
    chrome.on('error', reject);
    chrome.on('exit', () => reject(new Error(`Chrome closed: ${text}`)));
  });
  return { chrome, address };
}

/** Opens [url] in a new tab and returns the milliseconds per frame and the frames per second. */
async function measure(send, url, [width, height]) {
  const { targetId } = await send('Target.createTarget', { url: 'about:blank' });
  const { sessionId } = await send('Target.attachToTarget', { targetId, flatten: true });
  const page = (method, params) => send(method, params, sessionId);
  const evaluate = async (expression) => (await page('Runtime.evaluate', { expression })).result.value;
  const taskSeconds = async () =>
    (await page('Performance.getMetrics')).metrics.find(({ name }) => name === 'TaskDuration').value;

  await page('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 1, mobile: false });
  await page('Performance.enable');
  await page('Page.navigate', { url });
  await sleep(WAIT);
  if (!(await evaluate("!!document.querySelector('flutter-view, flt-glass-pane')"))) {
    throw new Error(`${url} did not start`);
  }
  await evaluate('{ window.frames_ = 0; const count = () => { frames_++; requestAnimationFrame(count); }; count(); }');

  const [frames, seconds, start] = [await evaluate('frames_'), await taskSeconds(), performance.now()];
  await sleep(MEASURE);
  const [framesAfter, secondsAfter, end] = [await evaluate('frames_'), await taskSeconds(), performance.now()];
  await send('Target.closeTarget', { targetId });

  const drawn = framesAfter - frames;
  if (drawn === 0) throw new Error('No frame was drawn: is the window visible?');
  return { perFrame: ((secondsAfter - seconds) * 1000) / drawn, fps: (drawn * 1000) / (end - start) };
}

async function main() {
  const versions = process.argv.slice(2).map((argument) => {
    const split = argument.indexOf('=');
    return { name: argument.slice(0, split), target: argument.slice(split + 1) };
  });
  if (versions.length === 0 || versions.some(({ name, target }) => !name || !target)) {
    throw new Error('Usage: node tool/measure_frames.js <name>=<folder or address> ...');
  }
  if (!CHROME) throw new Error('Chrome was not found. Set CHROME to its program file.');

  const servers = [];
  const profile = mkdtempSync(join(tmpdir(), 'measure-frames-'));
  let chrome;
  try {
    for (const version of versions) {
      const [folder, query] = version.target.split('?');
      version.url = /^https?:/.test(version.target)
        ? version.target
        : (await serve(folder, servers)) + (query ? `?${query}` : '');
    }
    const started = await startChrome(profile);
    chrome = started.chrome;
    const send = await connect(started.address);
    console.log(`${(await send('Browser.getVersion')).product}, ${ROUNDS} rounds of ${MEASURE / 1000} s`);

    for (const size of SIZES) {
      const results = new Map(versions.map(({ name }) => [name, []]));
      for (let round = 0; round < ROUNDS; round++) {
        for (const { name, url } of versions) results.get(name).push(await measure(send, url, size));
      }
      console.log(`\n${size.join(' × ')}`);
      for (const [name, runs] of results) {
        const times = runs.map(({ perFrame }) => perFrame);
        const median = [...times].sort((a, b) => a - b)[Math.floor(times.length / 2)];
        const fps = Math.min(...runs.map((run) => run.fps));
        console.log(
          `  ${name.padEnd(16)} median ${median.toFixed(2)} ms   ` +
            `runs ${times.map((time) => time.toFixed(2)).join(', ')}   at least ${fps.toFixed(0)} frames/s`,
        );
      }
    }
  } finally {
    if (chrome) {
      const closed = new Promise((resolve) => chrome.once('exit', resolve));
      chrome.kill();
      await closed;
    }
    for (const server of servers) {
      server.closeAllConnections();
      server.close();
    }
    rmSync(profile, { recursive: true, force: true, maxRetries: 10, retryDelay: 300 });
  }
}

main().then(
  () => process.exit(0),
  (error) => {
    console.error(error.message);
    process.exit(1);
  },
);
