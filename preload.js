const { contextBridge, ipcRenderer } = require('electron');
contextBridge.exposeInMainWorld('cryptedElectron', {
  isElectron: true,
  version: process.versions.electron,
  getRealSpecs: () => ipcRenderer.invoke('get-real-specs'),
  openDownloadsFolder: () => ipcRenderer.invoke('open-downloads-folder'),
  openFile: (p) => ipcRenderer.invoke('open-file', p),
  showInFolder: (p) => ipcRenderer.invoke('show-in-folder', p),
  listDownloads: () => ipcRenderer.invoke('list-downloads'),
  onDownloadProgress: (cb) => ipcRenderer.on('download-progress', (_, data) => cb(data))
});
