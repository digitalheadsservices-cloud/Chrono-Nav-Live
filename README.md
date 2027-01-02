# Chrono·Nav Live

A futuristic HUD-style Pomodoro timer that works live where you are.

- **Timer:** 25 / 5 / 15 minute focus and break sessions, cycles, auto-start, chime, keyboard shortcuts.
- **Live location:** latitude, longitude, altitude and GPS accuracy, updated as you move (tap **Go live · location + compass**).
- **Local time:** clock, date and time zone of the device.
- **Sun:** today's sunrise, sunset and daylight for your position.
- **Compass:** real heading on phones and tablets.
- **Signal:** connection type and speed where the browser supports it.

Everything runs in the browser. Location never leaves the device.

## One screen, four tabs

The app is split into groups across the top, each with its own pages: **Live Nav** (the clock, timer and live readouts), **Work** (Tracker, Team, Meetings, Shifts, Projects), **Faith** (Salah, Ramadan, Qibla & Hijri), **Life** (Sports, Focus, Habits, Sleep), **Clocks** (World Clock, Alarms, Countdowns) and **Download**. Keys `1`–`6` open the groups, and each group remembers the page you last used. On a computer each tab fills exactly one screen, and the Live Nav dial scales to the screen height so it never scrolls.

- Each tab shows a live status: the timer or local time, the countdown to the next prayer, and the time being tracked.
- Switch with a click, the keys **1–4**, the arrow keys on the tab bar, or a left/right swipe on phones.
- Every tab has its own address (for example `#salah` or `#tracker`) for bookmarks and links.

## Sports timer

The **Sports** tab (`#sports`, key `4`) has four modes:

- **Stopwatch** with laps: lap and total times, fastest lap in green, slowest in red.
- **Intervals** for HIIT and circuits: work, rest, rounds and a get-ready countdown, with presets for Tabata (20/10 × 8), HIIT 40/20, EMOM, Boxing (3 min / 1 min × 12) and Run / walk. The ring turns red for work and green for rest.
- **Countdown** with quick presets from 30 seconds to 20 minutes, and +1 min while it runs.
- **Match** clock with a scoreboard: team names, scores, periods, count up or down, and presets for football, basketball, hockey, futsal, T20 cricket and kabaddi.

Beeps count down the last three seconds of every phase, a buzzer sounds at the end, phones vibrate, and the screen stays awake while a timer runs. Timers keep running if you switch tabs or reload the page. Keys: `Space` start / pause, `L` lap or next, `R` reset.

## Meetings: live meeting cost

The **Meetings** page (`#meetings`, in Work) shows what a meeting is costing as it runs: people in the room × average hourly rate, with currencies including $, €, £, Rs, ₹, AED and SAR. It also has:

- A planned length, with a chime and a red display when the meeting runs over.
- An agenda with minutes per item, a countdown for the current item, a chime when it's time to move on, and **Next item**.
- Speaking time: tap whoever is talking to see each person's minutes and share of the airtime.
- **End & save** keeps a history of meetings (length, cost, top speakers) with CSV export.

## Focus, Habits and Alarms

- **Focus** (`#focus`, in Life): deep-work sessions of 25, 50, 90 minutes or a custom length, with a task name, a distraction counter, a daily goal, a streak, today's sessions and a 16-week heat-map. Press `Space` to start or pause.
- **Habits** (`#habits`, in Life): tap to check off habits once or several times a day (for example 8 glasses of water or 5 prayers). It has chosen weekdays, streaks, the last 7 days, a 30-day rate, perfect days, optional daily reminders and one-tap ideas.
- **Alarms** (`#alarms`, in Clocks): alarms that repeat on chosen days or ring once, with three sounds and a full-screen alert on any page, **Snooze 5 min**, quick reminders (+5 min to +2 h) and a "next alarm" countdown. They ring while the app is open, and notifications cover a background window.

## Ramadan, Qibla & Hijri, Sleep and Countdowns

- **Ramadan** (`#ramadan`, in Faith): a live countdown to suhoor's end and to iftar, and a full-month timetable (CSV and print). It also has a fasting log (fasted, or missed to make up), a "stop eating" margin before Fajr, chimes and notifications, and the iftar dua. Times come from the Salah page's location and method. Before Ramadan, it counts down to 1 Ramadan.
- **Qibla & Hijri** (`#qibla`, in Faith): the Qibla bearing and the distance to Makkah, with a live compass on phones (it tells you to turn left or right and buzzes when you're aligned). It also has a Hijri month calendar (Fridays, the White Days and special dates), upcoming Islamic dates and a Gregorian-to-Hijri converter. It uses the Umm al-Qura calendar.
- **Sleep** (`#sleep`, in Life): a 90-minute sleep-cycle calculator (wake-up time, bedtime or "sleep now") where one tap sets an alarm. It also has a sleep log with a 14-night chart, average, sleep debt and quality stars, a bedtime from your goal and wake-up time with an optional reminder, and a wind-down timer with 4-7-8 breathing.
- **Countdowns** (`#countdowns`, in Clocks): event cards that count down live, with an icon, a colour, a yearly repeat (for birthdays) and progress bars. **Share** copies the text, and a chime plays when an event arrives. Quick add covers New Year, Ramadan, both Eids, the Islamic New Year, Friday, end of month and end of quarter.

## Shifts: rota and timesheet

The **Shifts** page (`#shifts`, in Work) plans a weekly rota for the employees on the Team page:

- Tap a day to set a shift, or use the Morning, Day, Evening, Night and Half-day templates, **Mon–Fri** and **Copy last week**. Overnight shifts are supported.
- Under each shift it shows ✓ worked, short, missed or on now, from the Team clock-ins.
- Weekly planned and worked hours and overtime past a limit you set (default 40 h).
- **On shift now**: who is clocked in, not in yet or late (over 10 minutes).
- Weekly **Timesheet CSV**: planned and worked hours per person per day.

## Projects: clients and invoices

The **Projects** page (`#projects`, in Work) turns tracked time into invoices:

- Add a project with the same name used on the Tracker page, with its client, hourly rate and an optional budget. Tracker time is picked up automatically, and Tracker projects not yet set up appear as one-tap chips.
- Add manual hours for work done away from the computer.
- Unbilled hours and amount, hours this month and a budget bar per project.
- **Create invoice**: choose the client, the period (all unbilled, this month or last month), tax % and your business details. **Print / Save PDF** or CSV, then **Mark as billed**, which numbers the next invoice automatically.

## World Clock

The **World Clock** page (`#world`, in Clocks) pins cities or colleagues, with:

- Local time, day, difference from you and UTC offset for each, with daylight saving handled automatically.
- Working hours, off hours or night status, plus a 24-hour bar of their day.
- A time slider to see any moment up to 24 hours ahead or back in every city.
- **Best time to meet**: for each of your hours, how many cities are in working hours (green = everyone). Tap an hour to see it everywhere.

## Team: employee performance timer

The **Team** tab (`#team`, key `5`) is for a supervisor or shift lead timing a team from one screen:

- Add employees with a role, a daily hours target and a daily task goal.
- Each person has **Clock in**, **Break**, **Back to work** and **Clock out** buttons, a live work timer, break time, a current-task note and a +1 tasks counter.
- A live **performance score** out of 100: 60% hours worked against the target plus 40% tasks done against the goal.
- Team totals (on duty now, team hours, tasks done, average score) and a leaderboard for today or the last 7 days.
- **Export performance report (CSV)** gives one row per person per day for the last 31 days, ready for Excel or payroll.

Data stays on the device, like the rest of the app: no accounts, no screenshots, no tracking. Timers keep running across reloads and past midnight.

## Time tracker for work and clients

Below the clock is a work-time tracker for desktops and laptops (it also works on phones):

- A live **H:MM:SS counter that ticks every second** while you work. Press **Start tracking** or the **T** key.
- Client/project, task, hourly rate and billable toggle. Rates are remembered per project.
- Today's log with **Continue** and delete for each entry, plus totals for the day.
- Weekly chart, billable hours, earnings in your currency, and time per project.
- **Export a CSV timesheet** (this week, last week, this month or all time) that opens in Excel or Google Sheets.
- Optional **idle detection** (Chrome/Edge): when you come back from being away, it asks whether to keep or discard that time.
- Keeps running across reloads and stays in sync across tabs. It counts only the time you start and stop. It doesn't watch or record the screen, and all data stays in the browser on that device.

## Salah: the five daily prayer times and the Adhan

The **Salah** section shows the five obligatory prayers (Fajr, Dhuhr, Asr, Maghrib and Isha) plus sunrise:

- Times are calculated live for your exact location when **Go live** is on. Otherwise they use a city you choose, or your time zone's main city.
- The next prayer has a countdown to the second. The current prayer is marked **Now**, and Dhuhr is shown as Jumu'ah on Fridays.
- **Qibla direction** in degrees, with a compass that turns with the phone when it reports a heading. The Islamic (Hijri) date is shown too.
- **The Adhan plays at each prayer time**: turn on *Play Adhan at prayer times*, and use the bell on each prayer to switch it on or off. There are also optional desktop notifications.
- Choose the voice: a recording by Aaqib Azeez, a soft chime, silent, or **your own Adhan file** (for example a recording from your local mosque), which stays only on your device.
- 12 calculation methods (Muslim World League, Umm al-Qura, ISNA, Egyptian, Karachi, Dubai, Qatar, Kuwait, Moonsighting Committee, Singapore, Turkey and Tehran), each picked automatically for your region. Asr can be standard (Shafi'i, Maliki, Hanbali) or Hanafi. Far-north locations get a high-latitude rule automatically.
- Browsers play sound only while the page is open, so keep a tab, the installed app or the desktop app open, and click the page once after opening it. Please confirm times with your local mosque.

Credits: prayer times are calculated with [adhan-js](https://github.com/batoulapps/adhan-js) (MIT License, Batoul Apps). The Adhan recording by Aaqib Azeez is in the public domain (CC0), from [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:The_Adhan_-_Muslim_Call_to_Prayer_-_Aaqib_Azeez.mp3).

## Download the desktop app

Open **https://chrononavlive.com/#download**. The page detects Windows, Mac, Linux or Chromebook and shows the right steps:

- **Chrome or Edge (Windows, Mac, Linux, Chromebook):** click **Download for …**, then **Install**. Chrono·Nav gets its own window and an icon in the Start menu, taskbar, Dock or launcher.
- **Safari on Mac:** **File → Add to Dock**.
- **Firefox:** it can't install apps yet; use **Copy link** and open the page in Chrome or Edge.

The app is free, works offline after the first launch, and updates itself.

### Mac and Linux software

Prefer a program you download and keep? Get it from the same section, or directly:

| Computer | Download |
|---|---|
| Windows 10 / 11 (64-bit), installer | [Chrono-Nav-windows-x64-Setup.zip](https://github.com/digitalheadsservices-cloud/Chrono-Nav-Live/releases/latest/download/Chrono-Nav-windows-x64-Setup.zip) (open it and run the Setup.exe inside) |
| Windows, portable (no install) | [Chrono-Nav-windows-x64-portable.zip](https://github.com/digitalheadsservices-cloud/Chrono-Nav-Live/releases/latest/download/Chrono-Nav-windows-x64-portable.zip) |
| Mac with Apple silicon (M1–M4) | [Chrono-Nav-mac-apple-silicon.zip](https://github.com/digitalheadsservices-cloud/Chrono-Nav-Live/releases/latest/download/Chrono-Nav-mac-apple-silicon.zip) |
| Mac with Intel | [Chrono-Nav-mac-intel.zip](https://github.com/digitalheadsservices-cloud/Chrono-Nav-Live/releases/latest/download/Chrono-Nav-mac-intel.zip) |
| Linux, any distribution (x86-64) | [Chrono-Nav-linux-x86_64.AppImage](https://github.com/digitalheadsservices-cloud/Chrono-Nav-Live/releases/latest/download/Chrono-Nav-linux-x86_64.AppImage) |
| Ubuntu, Debian, Mint (x86-64) | [Chrono-Nav-linux-amd64.deb](https://github.com/digitalheadsservices-cloud/Chrono-Nav-Live/releases/latest/download/Chrono-Nav-linux-amd64.deb) |

- **Mac, first launch:** unzip, drag **Chrono Nav** to Applications, right-click it and choose **Open**. If macOS still blocks it: **System Settings → Privacy & Security → Open Anyway**. Needed once, because the app isn't from the App Store. macOS 11 or later.
- **Linux:** make the AppImage executable (`chmod +x`) and run it, or install the .deb with `sudo apt install ./Chrono-Nav-linux-amd64.deb`.
- The software loads the latest Chrono·Nav when online and its built-in copy when offline, with the same settings and time log either way. Live GPS may not work in the Linux version; the browser install supports it.
- Version 1.4 adds the Sports tab (stopwatch, intervals, countdown, match clock), the Team tab (employee performance timer) and a native Windows app, on top of the new app icon, the one-screen tabs (Live Nav, Salah, Tracker, Sports, Team, Download) and the Salah prayer times with the Adhan in the built-in copy, so everything works offline too. The Adhan plays at prayer times without a click. If you have an older version, download it again and replace it.
- Checksums: [SHA256SUMS.txt](https://github.com/digitalheadsservices-cloud/Chrono-Nav-Live/releases/latest/download/SHA256SUMS.txt).

## Install it as an app

Live: https://chrononavlive.com/ (the old address https://digitalheadsservices-cloud.github.io/Chrono-Nav-Live/ redirects there and brings each browser's saved data along once)

- **Android (Chrome):** tap **Install app** in the side panel, or ⋮ → **Install app**.
- **iPhone / iPad (Safari):** tap **Share** → **Add to Home Screen**.
- **Windows / Mac / Chromebook (Chrome or Edge):** click **Install app**, or the install icon in the address bar.
- **Mac (Safari):** **File → Add to Dock**.

After the first visit it also works offline (location and signal need a connection or GPS, of course).

Open `index.html` over **https** (e.g. GitHub Pages): phones only allow location and compass on secure pages.

## Privacy and terms

- [Privacy Policy](privacy.html): accounts are optional, no analytics or ads, and without an account everything stays on your own device.
- [Terms of Use](terms.html): free licence for the standard app, accuracy limits (prayer times, alarms, wellbeing) and liability.

Both pages are linked from Live Nav and the Download tab, and work offline.

## Company accounts

The **Work → Company** tab adds optional sign-in and a shared company workspace, backed by Supabase (region: South Asia, Mumbai).

- Sign in with a one-time email link or code. No passwords.
- Create a company (you become Owner), invite people by email with a role (Admin, Manager, Employee), change roles, remove people. Invite links work once, for the invited email only, for 14 days.
- Seats: set by the company's plan (50 during the free trial). Seats and billing details can only be changed by billing, never from the app.
- `schema.sql` creates the tables, functions and row-level security rules, then `billing.sql` adds the trial and plan rules. Both are safe to run again.
- **Team** and **Tracker** are shared live with the company. Managers, admins and owners see and edit every team card and see everyone's tracked time ("Team time today"). Employees clock in only on the card linked to their account (created for them automatically) and see only their own time entries.
- Offline-first: changes are queued on the device and sent when the connection returns; other devices get them within seconds, or at the next minute's check.
- **Bring my data** (Company tab) copies this device's existing Team cards and Tracker entries into the company once. Signing out brings back the personal, device-only copy.
- **Shifts**: managers plan the rota once; everyone sees their own and their colleagues' shifts. Employees can view but not change them.
- **Meetings**: saved meeting summaries (cost, length, agenda, speakers, who ran it) are shared with managers, admins and the owner. Employees see only the meetings they ran. Each past meeting can be downloaded on its own as a CSV.
- **Projects**: clients, rates, manual hours and invoice settings are shared with managers, admins and the owner only, and invoices include everyone's Tracker time. Employees keep a private, device-only copy.
- Personal tabs (Focus, Habits, Alarms, Sleep, Faith and so on) never leave the device.

## Team plans and billing (Paddle)

- Every new company gets a **14-day free trial** with up to 50 seats and no card.
- The owner or an admin chooses a plan in **Work → Company → Plan & billing**: monthly or yearly, per seat. Checkout, invoices, VAT/GST/sales tax and refunds are handled by **Paddle** as Merchant of Record.
- After the trial (or if a plan lapses) the workspace is **read-only**: shared data stays visible, the database refuses new shared changes, and each device keeps its changes until a plan is active, then sends them automatically.
- Owners and admins can change seats (charged or credited pro rata) and open Paddle's portal for invoices, card and cancellation.
- Prices are set in Paddle, not in the code. `billing.json` holds only public values: environment (`sandbox` or `live`), the client-side token and the two price IDs. The [pricing page](https://chrononavlive.com/pricing.html) and the app read prices live from Paddle.

Setup, once:
1. Run `billing.sql` in Supabase (SQL Editor).
2. Create two Supabase Edge Functions from the dashboard: `paddle-webhook` from `edge-paddle-webhook.ts` (Verify JWT **off**) and `billing` from `edge-billing.ts` (Verify JWT **on**).
3. Add the Edge Function secrets `PADDLE_WEBHOOK_SECRET`, `PADDLE_API_KEY` and `PADDLE_ENV` (`sandbox` or `live`). Secrets are never put in the repository.
4. In Paddle, create the product and a monthly and a yearly per-seat price, a client-side token, and a notification destination pointing to `https://zozhrizfstygtkkacoss.supabase.co/functions/v1/paddle-webhook` for the `subscription.*` events.
5. Put the client-side token and the two price IDs in `billing.json`.
