#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source_root="$PWD"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
uv export --locked --no-emit-project --format requirements-txt --output-file "$scratch/requirements.txt" >/dev/null
uv venv --python 3.13 "$scratch/venv"
python="$scratch/venv/bin/python"
uv pip sync --python "$python" --only-binary :all: --require-hashes "$scratch/requirements.txt"
uv build --offline --no-build-isolation --python "$python" "$source_root" --out-dir "$scratch/dist"
uv pip install --offline --python "$python" --no-deps --no-build "$scratch"/dist/*.whl
cp -R "$source_root/tests" "$scratch/tests"
(cd "$scratch" && PYTHONDONTWRITEBYTECODE=1 "$python" -I -m pytest -q -o asyncio_mode=auto tests)
python3 - "$scratch" <<'PY'
import pathlib,sys,tarfile
root=pathlib.Path(sys.argv[1])
with tarfile.open(next((root/'dist').glob('*.tar.gz'))) as t:t.extractall(root/'rebuilt',filter='data')
PY
uv build --offline --no-build-isolation --python "$python" --wheel "$scratch"/rebuilt/* --out-dir "$scratch/wheels"
uv pip install --offline --python "$python" --no-deps --no-build --reinstall "$scratch"/wheels/*.whl
(cd "$scratch" && PYTHONDONTWRITEBYTECODE=1 "$python" -I -m pytest -q -o asyncio_mode=auto tests)
