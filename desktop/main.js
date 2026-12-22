// Chrono·Nav desktop: opens the live app in its own window, falls back to the built-in copy offline.
const { app, BrowserWindow, Menu, shell, session, protocol, net } = require('electron');
const path = require('path');
const { pathToFileURL } = require('url');

const REMOTE = 'https://digitalheadsservices-cloud.github.io/Chrono-Nav-Live/';
const APP_DIR = path.join(__dirname, 'app');
const SITE = new URL(REMOTE);
const ALLOWED_PERMISSIONS = new Set(['geolocation', 'notifications', 'idle-detection', 'clipboard-sanitized-write', 'fullscreen']);
const isOurPage = url => url.startsWith(REMOTE);

// Plain-letter name: Electron puts it in every request's User-Agent header, where a '·' is invalid and breaks loading.
app.setName('Chrono Nav');
// keep all app data in its own folder (e.g. ~/.config/Chrono-Nav, ~/Library/Application Support/Chrono-Nav)
app.setPath('userData', path.join(app.getPath('appData'), 'Chrono-Nav'));
if (!app.requestSingleInstanceLock()) app.quit();

let win;
function createWindow(){
  win = new BrowserWindow({
    width: 1360, height: 900, minWidth: 380, minHeight: 560,
    backgroundColor: '#04060b', title: 'Chrono·Nav', show: false,
    icon: path.join(__dirname, 'app', 'icons', 'icon-512.png'),
    webPreferences: { contextIsolation: true, sandbox: true, nodeIntegration: false, spellcheck: false },
  });
  win.webContents.setUserAgent(win.webContents.getUserAgent().replace(/[^\x20-\x7e]/g, '') + ' ChronoNavDesktop/' + app.getVersion());
  win.once('ready-to-show', () => win.show());
  setTimeout(() => { if (win && !win.isDestroyed() && !win.isVisible()) win.show(); }, 1200);   // never leave the window hidden on a slow network

  // links to other sites open in the normal browser; the app window only shows Chrono·Nav
  win.webContents.setWindowOpenHandler(({ url }) => { if (/^https?:/.test(url)) shell.openExternal(url); return { action: 'deny' }; });
  win.webContents.on('will-navigate', (e, url) => { if (!isOurPage(url)){ e.preventDefault(); if (/^https?:/.test(url)) shell.openExternal(url); } });

  win.loadURL(REMOTE);
}

app.whenReady().then(() => {
  // The website's service worker is for browsers; the desktop app has its own offline copy.
  // (Electron's Cache Storage can kill the page when a service worker uses it.)
  session.defaultSession.webRequest.onBeforeRequest({ urls: ['*://*/*sw.js*'] }, (d, cb) => cb({ cancel: /\/sw\.js(\?|$)/.test(new URL(d.url).pathname + new URL(d.url).search) }));
  session.defaultSession.clearStorageData({ storages: ['serviceworkers', 'cachestorage'] }).catch(() => {});

  // Chrono·Nav pages come from the live site when online. If the site can't be reached, the copy built
  // into the app is served from the same address, so settings and tracked time are shared either way.
  protocol.handle('https', async req => {
    const u = new URL(req.url);
    const ours = u.host === SITE.host && u.pathname.startsWith(SITE.pathname);
    if (!ours) return net.fetch(req, { bypassCustomProtocolHandlers: true });
    const ctl = new AbortController(); const t = setTimeout(() => ctl.abort(), 8000);
    try {
      const res = await net.fetch(req.url, { headers: req.headers, signal: ctl.signal, bypassCustomProtocolHandlers: true });
      if (res.status < 500) return res;
    } catch (e) { /* offline or unreachable */ } finally { clearTimeout(t); }
    let rel = decodeURIComponent(u.pathname.slice(SITE.pathname.length)) || 'index.html';
    if (rel.endsWith('/')) rel += 'index.html';
    const file = path.normalize(path.join(APP_DIR, rel));
    if (!file.startsWith(APP_DIR + path.sep)) return new Response('Not found', { status: 404 });
    // Re-wrap the file so the page sees a normal response from its own address (not a file: URL),
    // which scripts and media players need.
    const local = async f => { const r = await net.fetch(pathToFileURL(f).toString());
      return new Response(await r.arrayBuffer(), { status: 200, headers: { 'content-type': r.headers.get('content-type') || 'application/octet-stream', 'cache-control': 'no-cache' } }); };
    try { return await local(file); }
    catch (e) { return rel.includes('.') ? new Response('Not found', { status: 404 }) : local(path.join(APP_DIR, 'index.html')); }
  });
  session.defaultSession.setPermissionRequestHandler((wc, permission, cb) => cb(ALLOWED_PERMISSIONS.has(permission) && isOurPage(wc.getURL())));
  session.defaultSession.setPermissionCheckHandler((wc, permission) => ALLOWED_PERMISSIONS.has(permission));

  const mac = process.platform === 'darwin';
  Menu.setApplicationMenu(Menu.buildFromTemplate([
    ...(mac ? [{ role: 'appMenu' }] : [{ label: 'File', submenu: [{ role: 'quit' }] }]),
    { role: 'editMenu' },
    { label: 'View', submenu: [{ role: 'reload' }, { type: 'separator' }, { role: 'resetZoom' }, { role: 'zoomIn' }, { role: 'zoomOut' }, { type: 'separator' }, { role: 'togglefullscreen' }] },
    { role: 'windowMenu' },
    { role: 'help', submenu: [{ label: 'Open Chrono·Nav website', click: () => shell.openExternal(REMOTE) }] },
  ]));
  createWindow();
  app.on('activate', () => { if (BrowserWindow.getAllWindows().length === 0) createWindow(); });
});
app.on('second-instance', () => { if (win){ if (win.isMinimized()) win.restore(); win.focus(); } });
app.on('window-all-closed', () => { if (process.platform !== 'darwin') app.quit(); });
