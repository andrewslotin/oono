# Oono

A macOS menu bar app that gives you natural scrolling on the trackpad and standard
scrolling on the mouse, at the same time.

macOS has one scroll direction setting for both devices. Oono leaves it on Natural and
reverses only mouse wheel events, so there's nothing to switch when you change devices.

Requires macOS 14 or later, on Apple silicon or Intel.

## Install

1. Download the DMG from the [latest release](https://github.com/andrewslotin/oono/releases/latest).
2. Open it and drag **Oono** to **Applications**.
3. Open Oono. When macOS asks, allow it under **Privacy & Security > Accessibility**.
   Oono needs this permission to change scroll events. It doesn't record them or connect
   to the internet.
4. In System Settings, under **Mouse** or **Trackpad**, make sure **Natural scrolling** is on.

Click the mouse icon in the menu bar to see the status, pause Oono, or launch it at login.

## Uninstall

Turn off **Launch at login** in the menu, quit Oono, and delete it from **Applications**.

## Limitations

- Oono treats a Magic Mouse as a trackpad, because both send continuous scroll events.
- Software that smooths wheel scrolling can make a mouse look like a trackpad.
- Other apps that reverse scrolling can cancel out Oono. Use only one at a time.

## Develop

You need Xcode with Swift 6.2 or later, and an **Apple Development** certificate, which you
can create in **Xcode > Settings > Accounts > Manage Certificates**.

- `make build` compiles the app.
- `make test` runs the tests.
- `make install` builds and signs the app, then installs and opens it.

If several certificates match, choose one with `SIGN_IDENTITY="<certificate name or hash>"`.
Use `SIGN_IDENTITY=-` to build without a certificate. macOS then asks for the Accessibility
permission again after each rebuild.

## Release

You need a **Developer ID Application** certificate and a stored notary profile:

```
xcrun notarytool store-credentials oono --apple-id <Apple ID> --team-id <team ID>
```

1. Update both version numbers in `Resources/Info.plist`.
2. Run `make dmg` to build and sign `build/Oono-<version>.dmg`.
3. Run `make notarize` to have Apple notarize it.
4. Attach the DMG to a GitHub release.

## License

[MIT](LICENSE)
