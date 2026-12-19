# CRYPTED OS 8.0 FINAL — Windows `.exe` Build Guide

Credits: **Kim Mendez — Creator Virtual Box**

## Prerequisites
- Install **Node.js LTS** (https://nodejs.org) on Windows.

## Build Your `.exe` (3 Steps)
1. Extract this zip folder and open Command Prompt / PowerShell inside it.
2. Install Electron dependencies:
   ```bash
   npm install
   ```
3. Build the Windows installer & portable `.exe`:
   ```bash
   npm run dist
   ```

Your finished `.exe` files will appear inside the **`dist/`** folder:
- `CRYPTED OS Setup 8.0.0.exe` (installer)
- `CRYPTED OS 8.0.0.exe` (portable)

## Full Chrome-Like Browser
When launched as the Electron `.exe`, the CRYPTED OS Web Browser automatically switches to Chromium's native `<webview>` tag so major websites load directly inside the tab without iframe blocks.
