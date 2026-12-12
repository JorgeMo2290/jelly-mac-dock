# 🍬 Jelly Mac Dock

**Turn Windows 11 into a refined, modern Mac — with glossy candy-jelly icons.**
A light glass dock, a working Mac-style menu bar with live FPS/GPU/CPU/temperature,
a fast Launchpad, Spotlight search, hot corners and an Apple boot/shutdown splash.
Everything is free, reversible, and built from tools you already can download.

> 📸 Screenshots of the jelly dock, Launchpad, menu bar and boot splash are
> coming in the v0.1.0 release assets. / Capturas del dock gelatina, Launchpad,
> barra de menú y pantalla de arranque: en camino con la release v0.1.0.

## ✨ Features

- **Jelly dock** — translucent light-glass dock (Winstep Nexus, free) with uniform
  squircle icons that look like transparent Candy Crush jellies: vivid color,
  strong top highlight, soft 3D volume, real app logo floating inside.
  Smooth magnification, clean tooltips, running-app dots, fine separators,
  white Mac trash. Auto-hides when idle and never appears over fullscreen games.
- **Menu bar that actually works** — Rainmeter skin: Launchpad, Finder,
  Spotlight, Settings, Wi-Fi, Bluetooth, volume, clock/calendar, and live
  **FPS / GPU % / GPU °C / CPU %** integrated in the bar. No fake decoration:
  every click does something. Maximized windows open *below* the bar, so the
  close **X is always visible**.
- **Launchpad** — fullscreen app grid over a blurred wallpaper, glass search
  pill, big jelly icons, hover zoom. Preloaded resident process: opens in
  well under half a second. The **Windows key opens Launchpad** (Win+key
  shortcuts keep working; classic Start stays on Ctrl+Esc).
- **Spotlight** — Flow Launcher (free) on Alt+Space, light theme.
- **Hot corner** — bottom-right corner opens Mission Control (Task View).
- **Apple splash** — black screen, white apple and progress bar at sign-in,
  plus a "Shut down Mac style" shortcut (Esc cancels). No EFI/Secure Boot
  tampering: the motherboard logo stays, everything after it is Mac.
- **Sound button** — jelly dock button that opens the Windows quick-settings
  panel (Win+A) to switch output between TV and headphones.
- **No black console flashes** — every click fires hidden, no PowerShell
  window ever pops up.

## 📋 Requirements

- Windows 11 (tested on build 26300; Windows 10 mostly works)
- Free tools, installed by you or via winget:
  - [Winstep Nexus](https://www.winstep.net/nexus.asp) (dock, free for personal use)
  - [Rainmeter](https://www.rainmeter.net/) (menu bar + widgets)
  - [AutoHotkey v2](https://www.autohotkey.com/) (hotkeys, auto-hide, triggers)
  - [Flow Launcher](https://www.flowlauncher.com/) (Spotlight, optional)
- Python 3 + Pillow only if you want to generate your own jelly icons
- NVIDIA GPU only for the GPU temperature readout (`nvidia-smi`)

## 🚀 Install

```powershell
winget install Rainmeter.Rainmeter AutoHotkey.AutoHotkey Flow-Launcher.Flow-Launcher
# Install Winstep Nexus from winstep.net (free version)
git clone https://github.com/JorgeMo2290/jelly-mac-dock.git
cd jelly-mac-dock
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

`install.ps1` copies everything to `%USERPROFILE%\jelly-mac-dock`, replaces the
`__INSTALL_DIR__` placeholder with your real path, creates Startup shortcuts
and scheduled tasks, and backs up your current Nexus/Rainmeter config first.
Then pick your dock apps in Nexus and generate jelly icons for them:

```powershell
python tools\jelly_icon.py logo.png --color "#7c3aed" --out assets\icons\myapp_jelly.png
```

Edit `scripts\Launchpad.ps1` (the `$apps` list) with your own apps and icons.

## 🧹 Uninstall / revert

```powershell
powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
```

Removes Startup shortcuts, scheduled tasks and the install folder, and tells
you where your backed-up Nexus/Rainmeter config lives. Nexus, Rainmeter,
AutoHotkey and Flow Launcher stay installed (remove them yourself if you want).
Nothing touches EFI, Secure Boot or system files.

## ❓ FAQ

**Is the menu bar just decoration?** No. Every element is wired to a real
action and was click-tested: open → Esc → reopen.

**Will the dock cover my games?** No. In fullscreen it never appears, not
even touching the bottom edge. Same for the menu bar and widget.

**Why is FPS sometimes "-"?** On an idle desktop there are no frames to
count. In games it reads continuously.

**CPU temperature?** Not shown on purpose: Windows' ACPI thermal zone reports
a fake fixed value. GPU temperature (the one that matters in games) is real.

**Can I keep my desktop icons?** Yes. Clean desktop is optional.

**Start menu?** Windows key opens Launchpad; Win+E, Win+D etc. still work;
classic Start is Ctrl+Esc.

## 📄 License

MIT — see [LICENSE](LICENSE). App names and logos belong to their owners;
generate icons from logos of apps you own. Not affiliated with Apple Inc.

---

# 🍬 Jelly Mac Dock (español)

**Convierte Windows 11 en un Mac moderno y refinado, con iconos gelatina
transparentes tipo Candy Crush.** Dock de cristal claro, barra superior Mac
funcional con FPS/GPU/CPU/temperatura en vivo, Launchpad rápido, Spotlight,
esquina caliente y manzanita de arranque/apagado. Todo gratis y reversible.

## ✨ Qué incluye

- **Dock gelatina**: cristal claro translúcido, iconos squircle uniformes
  tipo gelatina (color vivo, brillo fuerte, logo real dentro), magnificación
  suave, separadores finos, papelera blanca. Se auto-oculta sin mouse y
  nunca sale sobre juegos a pantalla completa.
- **Barra superior funcional**: Launchpad, Finder, Spotlight, Ajustes,
  Wi-Fi, Bluetooth, volumen, reloj/calendario y **FPS/GPU/°C/CPU** en vivo.
  Nada de adorno: cada clic funciona y la **X de las ventanas siempre se ve**.
- **Launchpad**: apps a pantalla completa con fondo difuminado e iconos
  gelatina grandes; pre-cargado, abre casi instantáneo. La **tecla Windows
  abre el Launchpad** (Win+tecla sigue normal; Inicio clásico en Ctrl+Esc).
- **Spotlight** con Alt+Espacio, **esquina caliente** para Mission Control,
  **manzanita** al iniciar sesión y acceso «Apagar estilo Mac» (Esc cancela),
  botón de sonido que abre Win+A para cambiar TV/audífonos, y **cero
  ventanas negras** en todos los clics.

## 📋 Requisitos

Windows 11; Winstep Nexus, Rainmeter, AutoHotkey v2 y Flow Launcher
(gratuitos). Python + Pillow solo para generar tus iconos. GPU NVIDIA solo
para la temperatura.

## 🚀 Instalación

```powershell
winget install Rainmeter.Rainmeter AutoHotkey.AutoHotkey Flow-Launcher.Flow-Launcher
# Instala Winstep Nexus desde winstep.net (versión gratuita)
git clone https://github.com/JorgeMo2290/jelly-mac-dock.git
cd jelly-mac-dock
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

El instalador copia todo a `%USERPROFILE%\jelly-mac-dock`, reemplaza las
rutas, crea accesos de arranque y respalda tu configuración anterior.
Genera iconos con `python tools\jelly_icon.py logo.png --color "#7c3aed"`.

## 🧹 Desinstalar

`powershell -ExecutionPolicy Bypass -File .\uninstall.ps1` — quita accesos,
tareas y la carpeta; no toca EFI ni Secure Boot.

## ❓ Preguntas

**¿La barra es solo adorno?** No, cada clic hace algo real.
**¿El dock tapa los juegos?** No, en pantalla completa desaparece.
**¿Por qué FPS a veces marca "-"?** En escritorio quieto no hay frames;
en juego marca continuo. **¿Temperatura CPU?** No se muestra porque el
dato de Windows es falso; la de GPU sí es real.

Licencia MIT. Sin afiliación con Apple Inc.
