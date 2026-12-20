const { app, BrowserWindow, ipcMain, session, shell, Tray, Menu, globalShortcut } = require('electron');
const path = require('path');
const os = require('os');
const fs = require('fs');

let prevCpu = os.cpus();
function getCpuUsagePct() {
  const cur = os.cpus();
  let idleDiff = 0, totalDiff = 0;
  for (let i = 0; i < cur.length; i++) {
    const p = prevCpu[i]?.times || cur[i].times;
    const c = cur[i].times;
    const pTot = p.user + p.nice + p.sys + p.idle + p.irq;
    const cTot = c.user + c.nice + c.sys + c.idle + c.irq;
    idleDiff += (c.idle - p.idle);
    totalDiff += (cTot - pTot);
  }
  prevCpu = cur;
  if (totalDiff <= 0) return 0;
  return Math.max(0, Math.min(100, Math.round(100 - (idleDiff / totalDiff) * 100)));
}

function fmtUp(sec) {
  const h = Math.floor(sec / 3600), m = Math.floor((sec % 3600) / 60), s = Math.floor(sec % 60);
  return `${h}h ${m}m ${s}s`;
}

let mainWin = null;
function createWindow() {
  mainWin = new BrowserWindow({
    width: 1280,
    height: 760,
    minWidth: 800,
    minHeight: 540,
    title: 'CRYPTED OS 9.0 — Native Desktop Edition',
    autoHideMenuBar: true,
    fullscreen: true,
    icon: path.join(__dirname, 'build', 'icon.ico'),
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
      webviewTag: true
    }
  });
  // Auto-grant microphone permission for Skydive AI voice input
  session.defaultSession.setPermissionRequestHandler((_, permission, callback) => {
    callback(permission === 'media' || permission === 'microphone' || permission === 'audioCapture' || permission === 'notifications');
  });
  mainWin.loadFile('index.html');

  // Real downloads from browser/YouTube saved straight to PC Downloads folder
  session.defaultSession.on('will-download', (event, item) => {
    const filename = item.getFilename();
    const savePath = path.join(app.getPath('downloads'), filename);
    item.setSavePath(savePath);
    item.on('updated', (_, state) => {
      if (mainWin && !mainWin.isDestroyed()) {
        mainWin.webContents.send('download-progress', {
          filename,
          received: item.getReceivedBytes(),
          total: item.getTotalBytes(),
          state
        });
      }
    });
    item.once('done', (_, state) => {
      if (mainWin && !mainWin.isDestroyed()) {
        mainWin.webContents.send('download-progress', {
          filename,
          savePath,
          state
        });
      }
    });
  });
}

ipcMain.handle('get-real-specs', async () => {
  const cpus = os.cpus();
  const total = os.totalmem(), free = os.freemem(), used = total - free;
  let gpuName = 'GPU';
  try {
    const info = await app.getGPUInfo('basic');
    const dev = info.gpuDevice?.[0];
    if (dev) gpuName = dev.description || dev.deviceString || `Vendor ${dev.vendorId}`;
  } catch {}
  return {
    cpuModel: cpus[0]?.model?.trim() || 'Processor',
    cpuSpeedGhz: ((cpus[0]?.speed || 0) / 1000).toFixed(2),
    cpuPct: getCpuUsagePct(),
    cores: cpus.length,
    ramTotalGB: Number((total / 1073741824).toFixed(1)),
    ramUsedGB: Number((used / 1073741824).toFixed(1)),
    ramFreeGB: Number((free / 1073741824).toFixed(1)),
    ramPct: Math.round((used / total) * 100),
    hostname: os.hostname(),
    platform: os.platform(),
    arch: os.arch(),
    release: os.release(),
    username: (() => { try { return os.userInfo().username; } catch { return 'User'; } })(),
    uptime: fmtUp(os.uptime()),
    gpuName
  };
});

ipcMain.handle('open-downloads-folder', () => shell.openPath(app.getPath('downloads')));
ipcMain.handle('open-file', (_, p) => shell.openPath(p));
ipcMain.handle('show-in-folder', (_, p) => shell.showItemInFolder(p));
ipcMain.handle('list-downloads', () => {
  try {
    const dir = app.getPath('downloads');
    return fs.readdirSync(dir).slice(0, 40).map(name => {
      const full = path.join(dir, name);
      const st = fs.statSync(full);
      return { name, path: full, size: st.size, isDir: st.isDirectory(), mtime: st.mtimeMs };
    }).sort((a, b) => b.mtime - a.mtime);
  } catch { return []; }
});

let tray = null;
app.whenReady().then(() => {
  createWindow();
  try {
    tray = new Tray(path.join(__dirname, 'build', 'icon.png'));
    tray.setToolTip('CRYPTED OS 11.0');
    tray.setContextMenu(Menu.buildFromTemplate([
      { label: 'Show CRYPTED OS', click: () => { mainWin?.show(); mainWin?.focus(); } },
      { label: 'Toggle Fullscreen', click: () => mainWin?.setFullScreen(!mainWin.isFullScreen()) },
      { type: 'separator' },
      { label: 'Quit', click: () => app.quit() }
    ]));
    tray.on('click', () => { mainWin?.show(); mainWin?.focus(); });
  } catch {}
  try {
    globalShortcut.register('Alt+Space', () => {
      if (!mainWin) return;
      mainWin.show(); mainWin.focus();
      mainWin.webContents.executeJavaScript("typeof openApp==='function' && openApp('skydive');").catch(()=>{});
    });
  } catch {}
});
app.on('will-quit', () => { try { globalShortcut.unregisterAll(); } catch {} });
app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});
app.on('activate', () => {
  if (BrowserWindow.getAllWindows().length === 0) createWindow();
});
