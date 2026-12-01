# Prism IDE webview host

The origin Prism IDE's webviews run on (https://webview.uor.foundation), and nothing else. It holds VS Code's webview
frame (pre/index.html, service-worker.js, fake.html) exactly as the pinned monaco-vscode ships them, one folder per
version, named by the BLAKE3 label of its listing (`listing.json`: each file's own label).

Why an origin of its own: Prism IDE runs from `/b/<label>/`, which only its site's service worker serves, and a browser
always fetches a service worker's own script from the network, so a webview's service worker cannot start there. Here
the files are plain files, and the origin is neither the IDE's (uor-foundation.github.io) nor any holospace's
(hologram-technologies.github.io, uor.foundation), so a webview keeps VS Code's isolation from the IDE.

A folder is written by PrismPM's `sdk/npm/prism-code/ide/tools/webview-host.mjs` and copied here unchanged.
`node tools/check.mjs` holds every file to the label its folder's listing gives it, and every listing to its folder's
name; CI runs it before Pages publishes. A folder is never changed: a new monaco-vscode is a new folder.
