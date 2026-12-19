# CRYPTED OS

**Your Digital Space. Your Rules.**

A Windows × Linux inspired desktop operating system built for both the **Web** and **Windows Desktop (`.exe` via Electron)**—featuring 31 apps, offline 3D games, live wallpapers, Web Audio sound effects, UEFI/BIOS & GRUB menus, and a Groq-powered voice assistant (**Skydive AI**).

## Download (Windows `.exe` — No Node.js Needed)

1. Go to the **Actions** tab of this repository.
2. Open the latest green **Build Windows EXE** workflow run.
3. Scroll down to **Artifacts** and download **`CRYPTED-OS-Windows-EXE`**.
4. Extract the zip and launch:
   - **`CRYPTED OS 8.0.0.exe`** (portable)
   - **`CRYPTED OS Setup 8.0.0.exe`** (installer)

## Highlights

- **Desktop Shell & Window Manager:** Glassmorphic taskbar, Start Menu, Quick Settings, Notification Center, Virtual Desktops (Task View), Snap Layouts, Compiz-style drag/minimize motion, and multi-window support.
- **Boot, Firmware & Recovery:** Hybrid Windows × Linux boot screen (rolling `[  OK  ]` logs), post-boot **`Welcome, Kim`** splash, **UEFI / BIOS Setup** (`F2`/`Del`), **GRUB Boot Menu** (`Shift`), **Sleep Mode**, and PIN **Lock Screen**.
- **Skydive AI (Groq Voice Assistant):**
  - Powered by **Groq API** (default model: **`openai/gpt-oss-20b`** — add your own `gsk_...` key inside `Skydive AI → ⚙`, stored locally on your device).
  - Background wake word listener: say **`"Krypt"`** or **`"Crypt"`** followed by any command (e.g., *"Krypt open terminal"*, *"Crypt dark mode"*).
  - Works offline for direct OS tasks even without an API key.
- **Real PC Integration (Electron `.exe`):**
  - **Windows-style Task Manager** with live 60s sparklines (`Processes` & `Performance` tabs) reading real CPU, RAM, and GPU info.
  - **Settings → Specs & Hz** with live refresh rate (`Hz`) measurement.
  - **Web Browser** with native Chromium `<webview>` (persistent logins), auto YouTube embedder, and downloads saved directly to your PC `Downloads` folder.
- **Personalization:** Theme Studio (Dark, Light, High Contrast, blur, opacity, auto Day/Night theme), **local photo & video wallpapers** (`.mp4`, `.webm`, `.mov`), 4 real-time Canvas live wallpapers, Matrix Rain overlay, Konami Code RGB mode, and 3 synthesized Web Audio sound packs.
- **31 Built-In & App Store Apps:**
  - *Productivity & System:* File Explorer, Notes (Markdown), Calendar (`.ics`), Clock, Calculator, OS Docs Wiki, Settings (Home grid + search), App Store, System Monitor, Registry Editor, Disk Defrag, Achievements, Skydive AI.
  - *Developer & Media:* Terminal (with `neofetch`, `uname`, `specs`, `free`, `htop`, `tree`, `cmatrix`, `cowsay`, `ping`, `sudo`, `bios`, `grub`), Split Terminal, Code Editor (live preview), Media Player, Image Viewer, Paint Studio, Beat Studio, Screen Recorder.
  - *Stress Test:* **Virus Test** (harmless in-app failure sequence → 10s attack HUD → Blue Screen → `No System32` recovery shell → type `do-restore` to recover & reboot).
  - *2D Games:* 2048, Minesweeper, Neon Snake, Flappy Cyber, Neon Tetris.
  - *3D Games (60 FPS offline Canvas 3D):* **Cyber Maze 3D**, **Star Drift 3D**, **Neon Racer 3D**.

## Keyboard Shortcuts

| Shortcut | Action |
|---|---|
| `Right-Click + E` / `F5` | Refresh desktop |
| `Alt + ← / →` | Snap window left / right (50%) |
| `Alt + ↑ / ↓` | Maximize / minimize window |
| `Alt + Tab` | Switch open apps |
| `Ctrl + K` | Universal Search |
| `Ctrl + Shift + A` | Open Skydive AI |
| `Ctrl + Shift + V` | Clipboard History |
| `Ctrl + Shift + Esc` | Task Manager |
| `Ctrl + L` | Lock Screen |
| `F2 / Del` (during boot) | UEFI / BIOS Setup |
| `Shift` (during boot) | GRUB Boot Menu |
| `↑↑↓↓←→←→BA` | Toggle RGB Rainbow Mode |

## Build Locally (Optional)

Requires **Node.js LTS**:

```bash
npm install
npm run dist
