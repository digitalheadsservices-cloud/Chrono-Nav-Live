# Chrono·Nav desktop software

Electron wrapper that opens the live site in its own window and serves a built-in copy from the same address when offline (same settings and time log either way).

## Build
```bash
npm install
python3 prep-app.py        # copies ../index.html into app/ with local fonts (put fonts.css + fonts/ and ../icons, ../manifest.webmanifest in app/)
npx electron-builder --linux AppImage deb --x64 --publish never
npx @electron/packager . "Chrono Nav" --platform=darwin --arch=arm64,x64 --out=out --icon=build/icon.icns \
  --app-bundle-id=io.github.chrononav.app --asar --extend-info=build/extra.plist
```
Mac apps are ad-hoc signed with `rcodesign sign "Chrono Nav.app"` (crate `apple-codesign`) and zipped with `zip -9 -qry`.
Finished files go in `../downloads/` with an updated `SHA256SUMS.txt`.

## Windows build (no Wine needed)

1. `npx @electron/packager . "Chrono Nav" --platform=win32 --arch=x64 --out=out/win --asar --app-copyright="Chrono-Nav" --ignore='^/(dist|out|build|prep-app\.py|README\.md)'`
2. `node win-resources.mjs "out/win/Chrono Nav-win32-x64/Chrono Nav.exe" build/icon.ico 1.3.0` (embeds the icon and version info; needs `npm i -D resedit pe-library`)
3. Installer: `cd build/win && makensis installer.nsi` (writes `dist/Chrono-Nav-windows-x64-Setup.exe`; per-user install, no admin rights, Start menu and desktop shortcuts, uninstaller in Settings → Apps)
4. Portable: zip the `out/win/Chrono Nav-win32-x64` folder as `Chrono Nav/` into `dist/Chrono-Nav-windows-x64-portable.zip`
