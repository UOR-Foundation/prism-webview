<picture>
  <source srcset="assets/readme-banner.webp" type="image/webp">
  <img src="assets/readme-banner.png" alt="Prism Webview project banner">
</picture>

# Prism IDE webview host

Browser service workers need a network-accessible script and a separate origin to preserve the webview isolation boundary. This repository stores the versioned VS Code webview frame files used by Prism IDE at its dedicated origin, [webview.uor.foundation](https://webview.uor.foundation). It is a static hosting repository, not the IDE implementation or a standalone application.

[Hosting design](#hosting-design) · [Verify a snapshot](#verify-a-snapshot) · [Publication boundary](#publication-boundary)

## Hosting design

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

## Verify a snapshot

Use a local checkout and Node.js 22 with npm. The existing [Pages workflow](.github/workflows/pages.yml) installs the pinned dependency and checks the content-addressed directories before publication:

```sh
npm install --no-save prism-code@0.11.13
node tools/check.mjs
```

Installation can fetch a package and write local dependencies. The checker reads the existing label-named directories, verifies each listing against its directory name, and verifies each file against that listing. Success is a zero exit status and a per-directory report that every file matches its label. It does not certify the security or correctness of the browser runtime.

## Publication boundary

The [CNAME](CNAME) identifies the dedicated hosting origin. The Pages workflow qualifies pull requests without publication and deploys only the committed label directories, `CNAME` and `.nojekyll` on pushes to `main`. The repository-only README, artwork, governance files, tools and installed dependencies are excluded from the public artifact. To qualify that exact serving surface locally after installing the pinned dependency, run `bash tools/qualify-pages.sh "$PWD/../webview-pages-test"` with a fresh output directory. The [checker](tools/check.mjs) protects the label-named content directories. Do not modify an existing version directory in place. The README and its presentation assets are not part of any versioned webview frame. No license grant, new webview version, or deployment is established by this documentation update.
