#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
out=$(mktemp -d "$HOME/PromiliaJP-build.XXXXXX")
echo "输出目录 $out"
/usr/bin/python3 test_locales.py
bash build.sh "$out"
app="$out/Azur Promilia JP.app"
bin="$app/Contents/MacOS/JPDeployment"
"$bin" --gpu-test
/usr/bin/python3 test_pair.py "$bin"
open "$app"
