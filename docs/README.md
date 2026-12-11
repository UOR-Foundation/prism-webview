# Architecture and ownership register

| Surface | Source and responsibility |
| --- | --- |
| Webview origin and isolation | [README](../README.md); separate origin and immutable versions |
| Payload integrity | [tools/check.mjs](../tools/check.mjs); listing and file BLAKE3 verification |
| Public artifact | [tools/qualify-pages.sh](../tools/qualify-pages.sh); committed label directories, CNAME and .nojekyll only |
| Publication | [Pages workflow](../.github/workflows/pages.yml); main-only deployment and GitHub Pages environment |
| Governance and evidence | [GOVERNANCE.md](../GOVERNANCE.md), [SECURITY.md](../SECURITY.md), [VERIFICATION.md](../VERIFICATION.md) |

The upstream producer is PrismPM's webview host generator, identified in the README. Repository-local accountable appointments have not been verified. Existing host assets remain immutable.
