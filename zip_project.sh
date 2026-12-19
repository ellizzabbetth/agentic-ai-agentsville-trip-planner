#!/usr/bin/env bash
# Usage: ./zip_project.sh path/to/project
set -e
PROJECT="${1:?Usage: $0 project_folder}"
PROJECT="$(cd "$PROJECT" 2>/dev/null && pwd)" || { echo "Folder not found: $1"; exit 1; }
NAME="$(basename "$PROJECT")"
OUT="$PWD/$NAME.zip"

cd "$(dirname "$PROJECT")"

if command -v zip >/dev/null 2>&1; then
  zip -r "$OUT" "$NAME" \
    -x "*/.venv/*" "*/__pycache__/*" "*/.ipynb_checkpoints/*" "*/.git/*" "*/.env"
else
  python3 - "$NAME" "$OUT" <<'EOF'
import os, sys, zipfile
src, out = sys.argv[1], sys.argv[2]
skip = {".venv", "__pycache__", ".ipynb_checkpoints", ".git"}
count = 0
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for root, dirs, files in os.walk(src):
        dirs[:] = [d for d in dirs if d not in skip]
        for f in files:
            if f == ".env":
                continue
            z.write(os.path.join(root, f))
            count += 1
print(f"Added {count} files")
if count == 0:
    sys.exit("No files found, nothing zipped")
EOF
fi

echo "Created $OUT"