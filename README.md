# Chrono·Nav Live

A futuristic HUD-style Pomodoro timer that works live where you are.

- **Timer:** 25 / 5 / 15 minute focus and break sessions, cycles, auto-start, chime, keyboard shortcuts.
- **Live location:** latitude, longitude, altitude and GPS accuracy, updated as you move (tap **Go live · location + compass**).
- **Local time:** clock, date and time zone of the device.
- **Sun:** today's sunrise, sunset and daylight for your position.
- **Compass:** real heading on phones and tablets.
- **Signal:** connection type and speed where the browser supports it.

Everything runs in the browser. Location never leaves the device.

## Time tracker for work and clients

Below the clock is a work-time tracker for desktops and laptops (it also works on phones):

- A live **H:MM:SS counter that ticks every second** while you work. Press **Start tracking** or the **T** key.
- Client/project, task, hourly rate and billable toggle. Rates are remembered per project.
- Today's log with **Continue** and delete for each entry, plus totals for the day.
- Weekly chart, billable hours, earnings in your currency, and time per project.
- **Export a CSV timesheet** (this week, last week, this month or all time) that opens in Excel or Google Sheets.
- Optional **idle detection** (Chrome/Edge): when you come back from being away, it asks whether to keep or discard that time.
- Keeps running across reloads and stays in sync across tabs. It counts only the time you start and stop. It doesn't watch or record the screen, and all data stays in the browser on that device.

## Download the desktop app

Open **https://digitalheadsservices-cloud.github.io/Chrono-Nav-Live/#download**. The page detects Windows, Mac, Linux or Chromebook and shows the right steps:

- **Chrome or Edge (Windows, Mac, Linux, Chromebook):** click **Download for …**, then **Install**. Chrono·Nav gets its own window and an icon in the Start menu, taskbar, Dock or launcher.
- **Safari on Mac:** **File → Add to Dock**.
- **Firefox:** it can't install apps yet; use **Copy link** and open the page in Chrome or Edge.

The app is free, works offline after the first launch, and updates itself.

### Mac and Linux software

Prefer a program you download and keep? Get it from the same section, or directly:

| Computer | Download |
|---|---|
| Mac with Apple silicon (M1–M4) | [Chrono-Nav-mac-apple-silicon.zip](downloads/Chrono-Nav-mac-apple-silicon.zip) |
| Mac with Intel | [Chrono-Nav-mac-intel.zip](downloads/Chrono-Nav-mac-intel.zip) |
| Linux, any distribution (x86-64) | [Chrono-Nav-linux-x86_64.AppImage](downloads/Chrono-Nav-linux-x86_64.AppImage) |
| Ubuntu, Debian, Mint (x86-64) | [Chrono-Nav-linux-amd64.deb](downloads/Chrono-Nav-linux-amd64.deb) |

- **Mac, first launch:** unzip, drag **Chrono Nav** to Applications, right-click it and choose **Open**. If macOS still blocks it: **System Settings → Privacy & Security → Open Anyway**. Needed once, because the app isn't from the App Store. macOS 11 or later.
- **Linux:** make the AppImage executable (`chmod +x`) and run it, or install the .deb with `sudo apt install ./Chrono-Nav-linux-amd64.deb`.
- The software loads the latest Chrono·Nav when online and its built-in copy when offline, with the same settings and time log either way. Live GPS may not work in the Linux version; the browser install supports it.
- Checksums: [SHA256SUMS.txt](downloads/SHA256SUMS.txt).

## Install it as an app

Live: https://digitalheadsservices-cloud.github.io/Chrono-Nav-Live/

- **Android (Chrome):** tap **Install app** in the side panel, or ⋮ → **Install app**.
- **iPhone / iPad (Safari):** tap **Share** → **Add to Home Screen**.
- **Windows / Mac / Chromebook (Chrome or Edge):** click **Install app**, or the install icon in the address bar.
- **Mac (Safari):** **File → Add to Dock**.

After the first visit it also works offline (location and signal need a connection or GPS, of course).

Open `index.html` over **https** (e.g. GitHub Pages): phones only allow location and compass on secure pages.
