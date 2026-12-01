// Every folder named by a BLAKE3 label holds a listing.json whose own label is that name, and each file it lists has
// the label listed. Refuses (exit 1) on anything else. Uses prism-code's BLAKE3 (npx prism-code is not needed: the
// package's own, from its main export, at the version CI installs).
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

const { blake3Hex } = await import(process.env.PRISM_BLAKE3 ?? 'prism-code');
const label = (bytes) => `blake3:${blake3Hex(bytes)}`;
let bad = 0;
for (const name of readdirSync('.').filter((n) => /^[0-9a-f]{64}$/.test(n))) {
  const listingBytes = new Uint8Array(readFileSync(join(name, 'listing.json')));
  if (label(listingBytes) !== `blake3:${name}`) { console.error(`${name}: listing.json is not the folder's label`); bad += 1; continue; }
  const listing = JSON.parse(new TextDecoder().decode(listingBytes));
  const present = readdirSync(name).filter((f) => f !== 'listing.json').sort();
  if (present.join() !== Object.keys(listing).sort().join()) { console.error(`${name}: holds ${present} and lists ${Object.keys(listing)}`); bad += 1; }
  for (const [file, want] of Object.entries(listing)) {
    const got = label(new Uint8Array(readFileSync(join(name, file))));
    if (got !== want) { console.error(`${name}/${file}: ${got}, not ${want}`); bad += 1; }
  }
  console.log(`${name}: ${Object.keys(listing).length} files, each its label`);
}
process.exit(bad ? 1 : 0);
