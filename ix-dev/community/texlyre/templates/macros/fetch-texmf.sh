{% macro fetch_texmf(values) -%}
#!/bin/sh
set -eu
set -o pipefail

TARGET={{ values.consts.texmf_path }}
MARKER="$TARGET/{{ values.consts.texmf_marker }}"

if [ -f "$MARKER" ]; then
  echo "[texmf] [$TARGET] is already populated, nothing to do"
  exit 0
fi

clear_target() {
  rm -rf "${TARGET:?}"/* "${TARGET:?}"/.[!.]* 2> /dev/null || true
}

if [ -n "$(ls -A "$TARGET" 2> /dev/null)" ]; then
  echo "[texmf] [$TARGET] holds an incomplete tree from an earlier attempt, clearing it"
  clear_target
fi

on_exit() {
  status=$?
  if [ "$status" -ne 0 ]; then
    echo "[texmf] failed with status $status, clearing [$TARGET]" >&2
    clear_target
  fi
}
trap on_exit EXIT

echo "[texmf] Installing download tools"
apk add --no-cache curl tar zstd > /dev/null

echo "[texmf] Downloading [$TEXMF_URL] into [$TARGET]"
echo "[texmf] The TeX Live 2026 tree is several GB, this takes a while on first start"
mkdir -p "$TARGET"
curl -fsSL "$TEXMF_URL" | zstd -d | tar -x --no-same-owner --strip-components=1 -C "$TARGET"

if [ ! -d "$TARGET/tex" ]; then
  echo "[texmf] No [tex] directory after extraction" >&2
  exit 1
fi

touch "$MARKER"
echo "[texmf] Populated [$TARGET]"
{%- endmacro %}
