#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 2 ]]; then
  echo "Usage: $(basename "$0") <google_symbols|luminous_symbols> <icon_name> [extra glyf args...]" >&2
  exit 1
fi

font_set="$1"
icon_name="$2"
shift 2

case "$font_set" in
  google_symbols)
    font_file="$HOME/src/github.com/deminearchiver/googlesymbols/GoogleSymbols[FILL,GRAD,opsz,ROND,wght].ttf"
    ;;
  luminous_symbols)
    font_file="$HOME/src/github.com/deminearchiver/luminoussymbols/LuminousSymbols[FILL,opsz,wght].ttf"
    if [[ ! -f "$font_file" && -f "${font_file%.ttf}.woff2" ]]; then
      font_file="${font_file%.ttf}.woff2"
    fi
    ;;
  *)
    echo "Unknown font set: $font_set (expected 'google_symbols' or 'luminous_symbols')" >&2
    exit 1
    ;;
esac

pascal_name=""
IFS='_-' read -ra parts <<< "$icon_name"
for part in "${parts[@]}"; do
  [[ -n "$part" ]] || continue
  pascal_name+="${part^}"
done

if [[ -z "$pascal_name" ]]; then
  echo "Invalid icon name: $icon_name" >&2
  exit 1
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$script_dir"

icon_dir="lib/src/icons/$font_set"
main_path="$icon_dir/$icon_name.dart"
generated_path="$icon_dir/$icon_name.g.dart"
mkdir -p "$icon_dir"

glyf \
  "$font_file" \
  "$icon_name" \
  --output "$generated_path" \
  --widget-name "\$${pascal_name}IconPaint" \
  --painter-name "\$${pascal_name}IconPainter" \
  --path-name "\$${pascal_name}IconPath" \
  --verify 1000 \
  "$@"

python3 - "$generated_path" "$icon_name.dart" <<'PY'
import re
import sys

generated_path, part_of_file = sys.argv[1], sys.argv[2]
with open(generated_path, "r", encoding="utf-8") as f:
    content = f.read()

import_re = re.compile(r"(?m)^import\s+['\"][^'\"]+['\"][^;]*;\s*")
matches = list(import_re.finditer(content))
part_of_stmt = f"part of '{part_of_file}';"

if matches:
    prefix = content[: matches[0].start()].rstrip("\n")
    suffix = content[matches[-1].end() :].strip("\n")
    parts = [p for p in (prefix, part_of_stmt, suffix) if p]
    updated = "\n\n".join(parts) + "\n"
else:
    body = content.strip("\n")
    updated = f"{part_of_stmt}\n\n{body}\n" if body else f"{part_of_stmt}\n"

with open(generated_path, "w", encoding="utf-8") as f:
    f.write(updated)
PY

if [[ ! -e "$main_path" ]]; then
  cat > "$main_path" <<EOF
import 'package:app/flutter.dart';

part '$icon_name.g.dart';
EOF
fi
