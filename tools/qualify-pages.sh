#!/usr/bin/env bash
set -euo pipefail
export GIT_NO_REPLACE_OBJECTS=1
root=$(git rev-parse --show-toplevel)
cd "$root"
head=$(git rev-parse HEAD)
out=${1:?fresh artifact directory required}
[[ "$out" = /* ]] || { echo "Output must be absolute" >&2; exit 1; }
check_docs() {
  local tree=$1 file entry metadata path mode kind oid size text_size
  for file in README.md AGENTS.md CLAUDE.md GOVERNANCE.md SECURITY.md ARCHITECTURE_INDEX.md docs/README.md VERIFICATION.md CONTRIBUTING.md CODE_OF_CONDUCT.md; do
    entry=$(git ls-tree "$tree" -- "$file") || return 1
    IFS=$'\t' read -r metadata path <<< "$entry"
    read -r mode kind oid <<< "$metadata"
    [[ "$path" = "$file" && "$kind" = blob && ( "$mode" = 100644 || "$mode" = 100755 ) ]] || { echo "Missing or invalid committed document: $file" >&2; return 1; }
    size=$(git cat-file -s "$oid") || return 1
    (( size > 0 )) || return 1
    text_size=$(git cat-file blob "$oid" | LC_ALL=C tr -d '\000' | wc -c) || return 1
    (( text_size == size )) || return 1
    git cat-file blob "$oid" | iconv -f UTF-8 -t UTF-8 >/dev/null || return 1
    git cat-file blob "$oid" | LC_ALL=C grep -a '[^[:space:]]' >/dev/null || return 1
  done
}
check_docs "$head"
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
GIT_INDEX_FILE="$temp/index" git read-tree "$head"
GIT_INDEX_FILE="$temp/index" git update-index --force-remove GOVERNANCE.md
defect=$(GIT_INDEX_FILE="$temp/index" git write-tree)
if check_docs "$defect"; then echo "Governance deletion was not rejected" >&2; exit 1; fi
echo "Missing GOVERNANCE.md rejected"
label_list=$(git ls-tree -d --name-only "$head" | LC_ALL=C grep -E '^[0-9a-f]{64}$')
mapfile -t labels <<< "$label_list"
(( ${#labels[@]} > 0 ))
# Export only the declared public serving surface, not the checkout or installed dependencies.
mkdir "$out"
git archive "$head" -- CNAME .nojekyll "${labels[@]}" | tar -x -C "$out"
[[ -z "$(find "$out" -type l -print -quit)" ]] || { echo "Artifact contains a link" >&2; exit 1; }
cmp <(git show "$head:CNAME") "$out/CNAME"
cmp <(git show "$head:.nojekyll") "$out/.nojekyll"
for label in "${labels[@]}"; do test -d "$out/$label"; done
(cd "$out" && node "$root/tools/check.mjs")
echo "Qualified committed webview payload and host metadata"
