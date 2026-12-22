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
