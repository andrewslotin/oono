# Uno

A macOS menu bar app that gives you natural scrolling on the trackpad and standard
scrolling on the mouse. It leaves the system setting on Natural and reverses only
mouse wheel events.

## Set up

1. Create a signing certificate, if you don't have one: **Xcode > Settings > Accounts >
   Manage Certificates > + > Apple Development**.
2. In System Settings, under **Mouse** or **Trackpad**, turn on **Natural scrolling**.
3. Run `make install`. This builds, signs, and opens `/Applications/Uno.app`.
4. When macOS asks, allow Uno under **Privacy & Security > Accessibility**. Uno starts
   working within a few seconds.

If you have several matching certificates, choose one:
`make install SIGN_IDENTITY="<certificate name or hash>"`.

Use `SIGN_IDENTITY=-` to build without a certificate. macOS then asks for the
Accessibility permission again after each rebuild.

## Develop

- `make build` compiles the app.
- `make test` runs the tests.
- `make app` assembles and signs `build/Uno.app`.

## Limitations

- Uno treats a Magic Mouse as a trackpad, because both send continuous scroll events.
- Software that smooths wheel scrolling can make a mouse look like a trackpad.
