#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOCAL_PROPERTIES="$ROOT_DIR/ohos/local.properties"

if [[ -z "${FLUTTER_BIN:-}" ]]; then
  FLUTTER_SDK="$(sed -n 's/^flutter\.sdk=//p' "$LOCAL_PROPERTIES" | head -n 1)"
  FLUTTER_BIN="$FLUTTER_SDK/bin/flutter"
fi

if [[ ! -x "$FLUTTER_BIN" ]]; then
  echo "Flutter executable not found: $FLUTTER_BIN" >&2
  echo "Set FLUTTER_BIN=/path/to/flutter or update ohos/local.properties." >&2
  exit 1
fi

cd "$ROOT_DIR"

"$FLUTTER_BIN" build hap --release --target-platform ohos-arm64
"$FLUTTER_BIN" build app --release --target-platform ohos-arm64

du -h build/ohos/hap/entry-default-signed.hap
du -h build/ohos/app/ohos-default-signed.app
