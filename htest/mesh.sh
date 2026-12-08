#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
O=$(realpath -m "$1")
rm -rf "$O"
mkdir -p "$O"
bsc -sim -u -bdir "$O" -simdir "$O" -p "${BSVPATH:-../noc/hwsrc:+}" -g mkMeshSocTb htest/MeshSocTb.bsv
bsc -sim -e mkMeshSocTb -o "$O/mesh.sim" -bdir "$O" -simdir "$O"
"$O/mesh.sim" | tee "$O/mesh.log"
grep -q '^PASS soc-noc:' "$O/mesh.log"
